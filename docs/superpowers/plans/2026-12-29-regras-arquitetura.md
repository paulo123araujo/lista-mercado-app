# Regras de desenvolvimento e arquitetura MVVM — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Registrar as regras do projeto (`CLAUDE.md` + `docs/arquitetura.md`) e adaptar o código existente a MVVM com regras nas entidades, logger 5Ws, componentes atômicos e e2e no pre-push.

**Architecture:** `features/lista/{domain,data,viewmodel,view}` + `core/log` + `ui/components`. View → ViewModel → Domain ← Data. Regras de negócio em `NomeItem`/`Item`.

**Tech Stack:** Flutter 3.50.4, Riverpod 3, drift, `integration_test` (SDK), `dart:developer`.

**Spec:** `docs/superpowers/specs/2026-12-29-regras-arquitetura-design.md`

## Global Constraints

- Nenhum pacote novo além de `integration_test` (vem do SDK).
- Domain não importa `package:flutter`, `material_ui`, `drift` nem `riverpod`.
- View não importa nada de `data/`.
- Log: uma linha `quando=<ISO8601 UTC> quem=<ator> o_que=<evento> onde=<Classe.metodo> por_que=<motivo> como=<canal>`; nenhum dado pessoal nem texto digitado pelo usuário nos campos.
- Cada regra testada em um só lugar (sem testes duplicados).
- Commits terminam com `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

## Review Focus

1. Nome do item com espaços/vazio vindo da UI → ViewModel recusa sem chamar o repositório e sem logar o texto digitado (teste na Task 4).
2. Swipe-to-delete → item sai do estado imediatamente (remoção otimista) antes do banco confirmar (teste na Task 4).
3. Valor com `=` ou espaço num campo de log → linha continua parseável (valores com espaço/`=` entre aspas) (teste na Task 3).
4. `git push` sem celular conectado → hook falha com mensagem clara, não trava (verificação na Task 6).
5. Item salvo antes da mudança de schema → leitura continua funcionando (schema do drift não muda; só o mapeamento — conferido na Task 2).

---

### Task 1: Documentos de regras

**Files:**
- Create: `CLAUDE.md`, `docs/arquitetura.md`
- Modify: `README.md` (seção "Estrutura" aponta para `docs/arquitetura.md`)

- [ ] **Step 1:** `CLAUDE.md` curto (≤ 40 linhas), escrito na positiva: princípios (coesão, KISS, YAGNI, seguir a arquitetura), regras de camada em uma linha, onde ficam regras de negócio, regra de testes, e2e no pre-push, log 5Ws (uma linha + ponteiro), regra de pacotes (4 passos), LGPD (4 itens), componentes atômicos, comandos `make`. Ponteiro: "Antes de criar arquivo, camada, log, pacote ou dado do usuário → leia `docs/arquitetura.md`".
- [ ] **Step 2:** `docs/arquitetura.md`: árvore de pastas e papel de cada camada; tabela de dependências permitidas; exemplos curtos de entidade/VO, ViewModel e View; formato de log com tabela dos 5Ws (campo, significado, exemplo), níveis, o que nunca vai no log; checklist de pacotes (SDK → `curl -s https://api.osv.dev/v1/query -d '{"package":{"name":"<pkg>","ecosystem":"Pub"}}'` → pub.dev "Published"/pontuação → pacote interno em `packages/`); LGPD; componentes atômicos (átomos em `ui/components/`, parametrizáveis, sem dependência de feature).
- [ ] **Step 3: Verificar** — todo comando citado existe no Makefile (após Task 6) — reconferir no fim do plano.
- [ ] **Step 4: Commit** — `docs: regras de desenvolvimento e arquitetura`.

### Task 2: Domain — `NomeItem` e `Item`

**Files:**
- Create: `lib/features/lista/domain/nome_item.dart`, `test/features/lista/domain/nome_item_test.dart`, `test/features/lista/domain/item_test.dart`
- Modify: `lib/features/lista/domain/item.dart`, `lib/features/lista/domain/lista_repository.dart`, `lib/features/lista/data/drift_lista_repository.dart`, `test/features/lista/data/drift_lista_repository_test.dart`

**Interfaces:**
- Produces:
  - `class NomeItemInvalido implements Exception`
  - `class NomeItem { NomeItem(String valor); final String valor; }` — apara espaços; lança `NomeItemInvalido` se vazio; `==`/`hashCode` por `valor`.
  - `class Item { Item({required int id, required NomeItem nome, required bool comprado}); Item alternarComprado(); }` — `alternarComprado` retorna cópia com `comprado` invertido.
  - `ListaRepository { Stream<List<Item>> observarItens(); Future<Item> adicionar(NomeItem nome); Future<void> atualizar(Item item); Future<void> remover(int id); }`

- [ ] **Step 1: Testes que falham**
  - `nome_item_test`: `NomeItem('  Leite ').valor == 'Leite'`; `NomeItem('   ')` e `NomeItem('')` lançam `NomeItemInvalido`; `NomeItem('Leite') == NomeItem(' Leite')`.
  - `item_test`: `alternarComprado` de um item com `comprado: false` retorna `comprado: true` com mesmo `id`/`nome`, e o original não muda.
  - `drift_lista_repository_test`: remover o teste `adicionar rejeita nome vazio` e o de "nome aparado" (regras agora do VO); adaptar os demais para `NomeItem`; trocar `alternarComprado` por `atualizar(item.alternarComprado())` → persistido.
- [ ] **Step 2:** `flutter test test/features/lista` → FAIL (símbolos inexistentes).
- [ ] **Step 3:** Implementar; schema drift inalterado (`schemaVersion` continua 1).
- [ ] **Step 4:** `make test analyze` → PASS (a View/página ainda usa a API antiga: ajustar só o mínimo para compilar; a reescrita é Task 5).
- [ ] **Step 5: Commit** — `refactor: regras do item no domínio (NomeItem, Item)`.

### Task 3: Logger 5Ws

**Files:**
- Create: `lib/core/log/log_5ws.dart`, `test/core/log/log_5ws_test.dart`

**Interfaces:**
- Produces:
  - `enum NivelLog { debug, info, erro }`
  - `class Evento5Ws { Evento5Ws({required String quem, required String oQue, required String onde, required String porQue, required String como, DateTime? quando}); String formatar(); }` — `quando` default `DateTime.now().toUtc()`; `formatar()` gera a linha na ordem `quando quem o_que onde por_que como`; valor com espaço, `=` ou `"` vai entre aspas com `"` escapado.
  - `abstract interface class Logger5Ws { void registrar(NivelLog nivel, Evento5Ws evento, {Object? erro, StackTrace? stack}); }`
  - `class DeveloperLogger5Ws implements Logger5Ws` — usa `dart:developer` `log(evento.formatar(), name: 'lista_mercado', level: 500|800|1000, error:, stackTrace:)`.
  - `final logger5WsProvider = Provider<Logger5Ws>((_) => DeveloperLogger5Ws());` em `lib/app/providers.dart`.

- [ ] **Step 1: Testes que falham** — `formatar` com `quando: DateTime.utc(2026,12,29,21)` → `quando=2026-12-29T21:00:00.000Z quem=usuario o_que=item_adicionado onde=ListaViewModel.adicionar por_que=acao_usuario como=ui`; valor `'nome invalido'` sai `por_que="nome invalido"`; valor `a=b` sai `"a=b"`.
- [ ] **Step 2:** FAIL. **Step 3:** implementar. **Step 4:** `make test analyze` PASS.
- [ ] **Step 5: Commit** — `feat: logger 5Ws interno`.

### Task 4: `ListaViewModel`

**Files:**
- Create: `lib/features/lista/viewmodel/lista_view_model.dart`, `test/features/lista/viewmodel/lista_view_model_test.dart`, `test/support/fake_lista_repository.dart`, `test/support/logger_em_memoria.dart`
- Modify: `lib/app/providers.dart` (remove `itensProvider`)

**Interfaces:**
- Consumes: Tasks 2 e 3.
- Produces:
  - `class ListaViewModel extends StreamNotifier<List<Item>>` — `build()` observa o repositório; `Future<bool> adicionar(String texto)` (false se `NomeItemInvalido`, sem chamar repositório; loga `info o_que=item_adicionado` ou `debug o_que=nome_item_recusado por_que=nome_vazio`); `Future<void> alternarComprado(Item item)`; `Future<void> remover(Item item)` — remove do `state` antes de chamar o repositório.
  - `final listaViewModelProvider = StreamNotifierProvider<ListaViewModel, List<Item>>(ListaViewModel.new);`
  - `FakeListaRepository implements ListaRepository` (em memória, broadcast) e `LoggerEmMemoria implements Logger5Ws { final List<(NivelLog, Evento5Ws)> registros; }` para testes.

- [ ] **Step 1: Testes que falham** (via `ProviderContainer` com overrides):
  - `adicionar com texto válido salva e retorna true` → fake tem 1 item `Leite`.
  - `adicionar com texto vazio retorna false e não salva` → fake vazio; um registro `o_que == 'nome_item_recusado'`; nenhum campo do evento contém o texto digitado.
  - `remover tira o item do estado antes do repositório confirmar` → com fake cujo `remover` aguarda um `Completer`, `state.value` já não tem o item.
  - `alternarComprado persiste o item invertido`.
  - `adicionar registra item_adicionado com quem=usuario e como=ui`.
- [ ] **Step 2:** FAIL. **Step 3:** implementar. **Step 4:** `make test analyze` PASS.
- [ ] **Step 5: Commit** — `feat: ListaViewModel com log 5Ws e remoção otimista`.

### Task 5: Componentes atômicos e View

**Files:**
- Create: `lib/ui/components/campo_com_acao.dart`, `lib/ui/components/item_marcavel.dart`, `lib/features/lista/view/lista_page.dart`, `test/ui/components/campo_com_acao_test.dart`, `test/ui/components/item_marcavel_test.dart`
- Delete: `lib/features/lista/presentation/lista_page.dart`, `test/features/lista/presentation/lista_page_test.dart`
- Modify: `lib/app/app.dart`

**Interfaces:**
- Produces:
  - `CampoComAcao({required String rotulo, required IconData icone, required Future<bool> Function(String) aoConfirmar, Key? chaveAcao})` — limpa o campo só quando `aoConfirmar` retorna true; confirma por botão ou teclado.
  - `ItemMarcavel({required String titulo, required bool marcado, required VoidCallback aoAlternar, VoidCallback? aoRemover})` — `aoRemover` não nulo habilita swipe.
  - `ListaPage` (ConsumerWidget) só compõe `CampoComAcao` + `ItemMarcavel` ligados ao `listaViewModelProvider`; não importa `data/` nem `domain/lista_repository.dart`.

- [ ] **Step 1: Testes que falham** (componentes isolados, sem Riverpod):
  - `CampoComAcao limpa o campo quando aoConfirmar retorna true` / `mantém o texto quando retorna false`.
  - `ItemMarcavel chama aoAlternar ao tocar` / `chama aoRemover ao arrastar` / `sem aoRemover não há Dismissible`.
- [ ] **Step 2:** FAIL. **Step 3:** implementar componentes e reescrever a página; apagar `presentation/`.
- [ ] **Step 4:** `make test analyze` PASS; `grep -r "features/lista/data" lib/features/lista/view` vazio.
- [ ] **Step 5: Commit** — `refactor: view MVVM com componentes atômicos`.

### Task 6: E2E no pre-push

**Files:**
- Create: `integration_test/lista_e2e_test.dart`, `.githooks/pre-push`
- Modify: `pubspec.yaml` (dev: `integration_test: sdk: flutter`), `Makefile` (`setup`, `e2e`), `README.md`

- [ ] **Step 1:** `lista_e2e_test.dart`: app real (`bootstrap` equivalente com `Flavor.dev` e banco real) → adicionar `Leite E2E`, marcar, arrastar para remover → item some. Limpa o que criou.
- [ ] **Step 2:** Makefile: `setup` = `git config core.hooksPath .githooks`; `e2e` = `flutter test integration_test --flavor dev`.
- [ ] **Step 3:** `.githooks/pre-push` (bash, executável): se `adb devices` não listar `device` → mensagem "Conecte o celular (adb devices) ou use git push --no-verify" e `exit 1`; senão `make e2e`.
- [ ] **Step 4: Verificar** — com celular: `make e2e` PASS; sem device simulado (`ANDROID_SERIAL=inexistente` não serve — testar a função de detecção com `adb` fora do PATH) → mensagem e exit 1.
- [ ] **Step 5:** README: `make setup` no passo a passo; tabela de comandos com `setup` e `e2e`.
- [ ] **Step 6: Commit** — `test: e2e com integration_test no pre-push`.
