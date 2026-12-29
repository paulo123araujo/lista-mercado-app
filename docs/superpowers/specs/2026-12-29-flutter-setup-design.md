# Setup de desenvolvimento Flutter — lista-mercado-app

## Intenção
Preparar a máquina (Manjaro) e o repositório para desenvolver o app de lista de mercado em Flutter, rodando em celular Android físico, com base pronta para dados locais agora e sincronização no futuro.

## Objetivos
- Toolchain reprodutível por projeto (`.tool-versions`).
- Projeto Flutter Android com Riverpod, drift, lints rígidos, flavors dev/prod, Makefile e CI.
- `flutter doctor` limpo para Android; app de exemplo rodando no celular via `make run-dev`.

## Não-objetivos
- Telas reais da lista, sincronização, publicação/assinatura na Play Store, iOS/Web/Desktop, emulador.

## Restrições
- Linux Manjaro, zsh, asdf já em uso. Java do sistema é 26 (incompatível com Gradle/AGP) → usar JDK 17 no projeto.
- Passos com `sudo` (udev/grupo adbusers) executados pelo usuário.
- Editor: Neovim — não alterar config do nvim; apenas garantir `dart language-server`.

## Abordagens consideradas
- Gerência do Flutter: **asdf** (escolhido — já usado pelo usuário), FVM, AUR/global.
- Android SDK: **cmdline-tools oficial em `~/Android/Sdk`** (escolhido — previsível com `flutter doctor`), pacotes AUR, Android Studio.
- Estado: **Riverpod** (escolhido), Bloc, nenhum.
- Banco local: **drift/SQLite** (escolhido — relacional, migrations, bom para sync futuro), isar, shared_preferences.
- Flavors: **productFlavors Gradle + `main_dev.dart`/`main_prod.dart`** (escolhido), apenas `--dart-define`.

## Decisões
- Flutter stable mais recente e JDK 17 (temurin) via asdf, fixados em `.tool-versions`.
- Android SDK: `platform-tools`, `build-tools` e plataforma atual; `ANDROID_HOME=~/Android/Sdk`.
- Celular físico: `android-udev` + grupo `adbusers`.
- `flutter create --org com.pauloaraujo --project-name lista_mercado --platforms android`.
- Estrutura `lib/features/lista/{data,domain,presentation}`; telas dependem de `ListaRepository` (interface), implementação local com drift.
- Lints: `very_good_analysis`.
- Flavors: dev → `com.pauloaraujo.listamercado.dev`, nome "Lista (dev)"; prod → `com.pauloaraujo.listamercado`, nome "Lista de Mercado".
- Makefile: `run-dev`, `run-prod`, `test`, `analyze`, `format`, `gen`, `apk-dev`, `apk-prod`.
- GitHub Actions: format check, analyze, test, build APK dev (artifact) em push/PR.
- README com passo a passo do setup.

## Critério de pronto
`flutter doctor` OK (Android), `make test` e `make analyze` verdes, `make run-dev` abre no celular, CI verde.

## Deixado para o construtor
Versões exatas de pacotes, conteúdo do app de exemplo (mínimo, usando o repository), detalhes do workflow de CI.
