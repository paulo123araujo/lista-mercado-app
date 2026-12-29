# Setup de desenvolvimento Flutter — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Máquina Manjaro e repositório prontos para desenvolver o app Android de lista de mercado em Flutter, rodando no celular físico.

**Architecture:** Toolchain fixado por `.tool-versions` (asdf). Projeto Flutter Android com flavors dev/prod, Riverpod para injeção/estado, e uma interface `ListaRepository` com implementação local em drift — a UI só conhece a interface, para trocar por sync depois.

**Tech Stack:** Flutter stable (asdf), JDK 17 temurin (asdf), Android cmdline-tools, Riverpod (`flutter_riverpod`), drift + `drift_flutter`, `very_good_analysis`, GitHub Actions.

**Spec:** `docs/superpowers/specs/2026-12-29-flutter-setup-design.md`

## Global Constraints

- Package base: `com.pauloaraujo.listamercado`; project name `lista_mercado`; somente plataforma `android`.
- Flavor dev: applicationId `com.pauloaraujo.listamercado.dev`, label `Lista (dev)`. Flavor prod: `com.pauloaraujo.listamercado`, label `Lista de Mercado`.
- JDK 17 para Gradle (nunca o Java 26 do sistema). `ANDROID_HOME=$HOME/Android/Sdk`.
- Sem emulador. Não alterar config do Neovim.
- Comandos com `sudo` são executados pelo usuário (pedir via `! comando`).
- Commits terminam com `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

## Review Focus

1. Gradle pegando o Java 26 do sistema → build falha com "Unsupported class file major version"; esperado: JAVA_HOME aponta para o JDK 17 do asdf (Task 1 verifica `flutter doctor -v` mostrando Java 17).
2. `flutter run` sem `--flavor` → erro confuso do Gradle; esperado: Makefile e README sempre passam flavor + target (Task 3).
3. Arquivos gerados do drift (`*.g.dart`) ausentes no CI → analyze/test quebram; esperado: CI roda `make gen` antes (Task 6), e `.g.dart` fica no `.gitignore`.
4. Adicionar item com nome vazio/só espaços → esperado: rejeitado com `ArgumentError`, nada salvo (teste na Task 4).
5. Licenças do SDK não aceitas / celular "unauthorized" → esperado: `flutter doctor --android-licenses` no passo a passo e `adb devices` mostrando `device` (Task 2 + README).

---

### Task 1: Flutter e JDK 17 via asdf

**Files:**
- Create: `.tool-versions`

- [ ] **Step 1:** `asdf plugin add flutter` e `asdf plugin add java` (pular se já existirem). Dependências do plugin flutter: `jq`, `unzip`, `curl` (checar com `command -v`; se faltar, pedir ao usuário `sudo pacman -S --needed jq unzip`).
- [ ] **Step 2:** Instalar a última versão stable do Flutter (`asdf list all flutter | grep stable | tail -1`) e o último `temurin-17.*` (`asdf list all java | grep '^temurin-17' | tail -1`).
- [ ] **Step 3:** No repo, `asdf set flutter <versão>` e `asdf set java <versão>` (ou `asdf local` se for asdf antigo) → gera `.tool-versions`.
- [ ] **Step 4:** Garantir JAVA_HOME pelo asdf: se `~/.zshrc` não tiver, sugerir ao usuário adicionar `. ~/.asdf/plugins/java/set-java-home.zsh`. Além disso, rodar `flutter config --jdk-dir "$(asdf where java)"` (independe do shell).
- [ ] **Step 5: Verificar** — no repo: `flutter --version` mostra a versão fixada no canal stable; `java -version` mostra 17; `dart language-server --help` sai com 0.
- [ ] **Step 6: Commit** `.tool-versions` — `chore: fixa flutter e jdk 17 via asdf`.

### Task 2: Android SDK e celular físico

**Files:** nenhum no repo (máquina).

- [ ] **Step 1:** Baixar o zip de commandlinetools Linux (link atual em developer.android.com/studio#command-tools) para `/tmp/claude-1000/...scratchpad`, extrair em `~/Android/Sdk/cmdline-tools/latest/`.
- [ ] **Step 2:** `sdkmanager "platform-tools" "platforms;android-<API atual>" "build-tools;<atual>"` (usar as versões que o `flutter doctor` pedir).
- [ ] **Step 3:** `flutter config --android-sdk ~/Android/Sdk`; sugerir ao usuário exportar `ANDROID_HOME` e `$ANDROID_HOME/platform-tools` no PATH no `~/.zshrc`.
- [ ] **Step 4:** `yes | flutter doctor --android-licenses`.
- [ ] **Step 5:** Pedir ao usuário: `! sudo pacman -S --needed android-udev` e `! sudo usermod -aG adbusers $USER` (precisa logout/login), e ativar Depuração USB no celular.
- [ ] **Step 6: Verificar** — `flutter doctor -v`: seção Android toolchain sem `✗`, Java 17 listado. Com o celular plugado: `adb devices` lista o aparelho como `device` (não `unauthorized`).

### Task 3: Projeto Flutter, lints e Makefile

**Files:**
- Create: projeto via `flutter create`, `Makefile`
- Modify: `analysis_options.yaml`, `pubspec.yaml`, `.gitignore`

- [ ] **Step 1:** Na raiz do repo: `flutter create --org com.pauloaraujo --project-name lista_mercado --platforms android .` (README/LICENSE/.gitignore existentes: conferir que o README original não foi sobrescrito de forma destrutiva — manter conteúdo).
- [ ] **Step 2:** `flutter pub add flutter_riverpod drift drift_flutter path_provider` e `flutter pub add -d very_good_analysis drift_dev build_runner`. Remover `flutter_lints`. `analysis_options.yaml`: `include: package:very_good_analysis/analysis_options.yaml`, excluir `**/*.g.dart`; desligar `public_member_api_docs`.
- [ ] **Step 3:** `.gitignore`: adicionar `*.g.dart`.
- [ ] **Step 4:** `Makefile` com alvos (todos `.PHONY`): `gen` = `dart run build_runner build --delete-conflicting-outputs`; `run-dev` = `flutter run --flavor dev -t lib/main_dev.dart`; `run-prod` = `flutter run --flavor prod -t lib/main_prod.dart`; `test` = `flutter test`; `analyze` = `flutter analyze`; `format` = `dart format .`; `apk-dev` / `apk-prod` = `flutter build apk --flavor <f> -t lib/main_<f>.dart`. (Os targets `main_*` nascem na Task 4; até lá, `run-*` não é verificado.)
- [ ] **Step 5: Verificar** — `make format analyze test` verdes (corrigir lints do contador gerado).
- [ ] **Step 6: Commit** — `chore: cria projeto flutter android com lints e makefile`.

### Task 4: Repositório da lista (domínio + drift)

**Files:**
- Create: `lib/features/lista/domain/item.dart`, `lib/features/lista/domain/lista_repository.dart`, `lib/features/lista/data/app_database.dart`, `lib/features/lista/data/drift_lista_repository.dart`
- Test: `test/features/lista/data/drift_lista_repository_test.dart`

**Interfaces:**
- Produces:
  - `class Item { final int id; final String nome; final bool comprado; }` (imutável, `==`/`hashCode` por campos)
  - `abstract interface class ListaRepository { Stream<List<Item>> observarItens(); Future<Item> adicionar(String nome); Future<void> alternarComprado(int id); Future<void> remover(int id); }`
  - `class AppDatabase extends _$AppDatabase` com tabela `Itens` (id autoincrement, nome text, comprado bool default false); construtores `AppDatabase()` (usa `driftDatabase(name: 'lista_mercado')`) e `AppDatabase.forTesting(QueryExecutor e)`.
  - `class DriftListaRepository implements ListaRepository { DriftListaRepository(AppDatabase db); }`

- [ ] **Step 1: Testes que falham** (com `AppDatabase.forTesting(NativeDatabase.memory())`, fechar no `tearDown`):
  - `adicionar retorna item com nome aparado e comprado=false`: `adicionar('  Leite ')` → `nome == 'Leite'`, `comprado == false`.
  - `observarItens emite itens em ordem de inserção`: adiciona `Leite`, `Pão` → `observarItens().first` tem nomes `['Leite', 'Pão']`.
  - `alternarComprado inverte o estado`: após uma chamada `comprado == true`, após duas `false`.
  - `remover tira o item`: lista fica vazia.
  - `adicionar rejeita nome vazio`: `adicionar('   ')` lança `ArgumentError`; lista continua vazia.
- [ ] **Step 2:** `flutter test test/features/lista` → FAIL (símbolos inexistentes).
- [ ] **Step 3:** Implementar os arquivos das Interfaces; `make gen`.
- [ ] **Step 4:** `make test analyze` → PASS.
- [ ] **Step 5: Commit** — `feat: repositório local da lista com drift`.

### Task 5: Flavors, providers e tela de exemplo

**Files:**
- Create: `lib/app/flavor.dart`, `lib/app/app.dart`, `lib/app/providers.dart`, `lib/main_dev.dart`, `lib/main_prod.dart`, `lib/features/lista/presentation/lista_page.dart`
- Delete: `lib/main.dart`, `test/widget_test.dart`
- Modify: `android/app/build.gradle.kts`, `android/app/src/main/AndroidManifest.xml`
- Test: `test/features/lista/presentation/lista_page_test.dart`

**Interfaces:**
- Consumes: `ListaRepository`, `DriftListaRepository`, `AppDatabase`, `Item` (Task 4).
- Produces:
  - `enum Flavor { dev, prod }` com getter `String get titulo` → dev `'Lista (dev)'`, prod `'Lista de Mercado'`.
  - `final flavorProvider = Provider<Flavor>((_) => throw UnimplementedError());`
  - `final listaRepositoryProvider = Provider<ListaRepository>(...)` (cria `AppDatabase`, `ref.onDispose(db.close)`).
  - `final itensProvider = StreamProvider<List<Item>>` via `observarItens()`.
  - `void bootstrap(Flavor f)` em `app.dart`: `runApp(ProviderScope(overrides: [flavorProvider.overrideWithValue(f)], child: const ListaMercadoApp()))`; `main_dev.dart`/`main_prod.dart` só chamam `bootstrap`.
  - `ListaPage`: AppBar com `flavor.titulo`; `TextField` + botão (key `Key('adicionar')`) que chama `adicionar`; lista de `CheckboxListTile` (toggle) com swipe para remover.

- [ ] **Step 1: Teste que falha** — com `ProviderScope` sobrescrevendo `flavorProvider` com `Flavor.dev` e `listaRepositoryProvider` com um fake em memória:
  - `mostra título do flavor`: `find.text('Lista (dev)')` encontra um.
  - `adicionar item aparece na lista`: digita `Arroz`, toca `Key('adicionar')`, `pumpAndSettle` → `find.text('Arroz')` encontra um.
  - `tocar no item marca como comprado`: checkbox fica `value == true`.
- [ ] **Step 2:** `flutter test test/features/lista/presentation` → FAIL.
- [ ] **Step 3:** Implementar providers, app, página e mains; apagar `main.dart`/`widget_test.dart`.
- [ ] **Step 4:** Gradle: `flavorDimensions += "env"`; `productFlavors { create("dev") { dimension = "env"; applicationIdSuffix = ".dev"; resValue("string", "app_name", "Lista (dev)") }; create("prod") { dimension = "env"; resValue("string", "app_name", "Lista de Mercado") } }`; `applicationId = "com.pauloaraujo.listamercado"`. Manifest: `android:label="@string/app_name"`.
- [ ] **Step 5: Verificar** — `make test analyze` PASS; `make apk-dev` e `make apk-prod` geram APKs; `aapt2 dump badging` (build-tools) no APK dev mostra `package: name='com.pauloaraujo.listamercado.dev'` e label `Lista (dev)`.
- [ ] **Step 6: Verificar no aparelho** — pedir ao usuário plugar o celular; `make run-dev` instala e abre "Lista (dev)"; adicionar um item funciona. Se o celular não estiver disponível, reportar como pendente.
- [ ] **Step 7: Commit** — `feat: flavors dev/prod, riverpod e tela de exemplo`.

### Task 6: CI e README

**Files:**
- Create: `.github/workflows/ci.yml`
- Modify: `README.md`

- [ ] **Step 1:** Workflow em `push` e `pull_request`: `actions/checkout`, `actions/setup-java` (temurin 17), `subosito/flutter-action` com `flutter-version-file: .tool-versions`... (se a action não ler `.tool-versions`, extrair a versão com `awk '/flutter/{print $2}'` num step anterior e passar em `flutter-version`, removendo sufixo `-stable`), `flutter pub get`, `make gen`, `dart format --set-exit-if-changed .`, `make analyze`, `make test`, `make apk-dev`, `actions/upload-artifact` do APK em `build/app/outputs/flutter-apk/app-dev-release.apk`.
- [ ] **Step 2:** Validar YAML localmente (`python -c 'import yaml,sys; yaml.safe_load(open(sys.argv[1]))' .github/workflows/ci.yml`).
- [ ] **Step 3:** README: manter descrição; seções "Pré-requisitos" (asdf plugins, `asdf install`, cmdline-tools, licenças, udev/adbusers, depuração USB), "Comandos" (tabela dos alvos do Makefile), "Estrutura" (features/lista data/domain/presentation e o papel do `ListaRepository`), "Flavors".
- [ ] **Step 4: Commit** — `ci: workflow de analyze/test/apk e README de setup`.
- [ ] **Step 5:** Push só com autorização do usuário; depois, `gh run watch` até CI verde.
