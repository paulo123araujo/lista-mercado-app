# lista-mercado-app
App de lista de mercado

App Flutter para Android. Os dados ficam no aparelho (SQLite via drift), e a camada de dados já está separada para receber sincronização no futuro.

## Pré-requisitos

Configurado e testado no Manjaro Linux.

1. **Flutter e JDK 17 via [asdf](https://asdf-vm.com)**: as versões ficam fixadas em `.tool-versions`.
   ```sh
   sudo pacman -S --needed jq unzip
   asdf plugin add flutter
   asdf plugin add java
   asdf install            # na raiz do repositório
   flutter config --jdk-dir "$(asdf where java)"
   ```
   O Gradle não funciona com Java muito novo (ex.: 26), por isso o projeto usa o 17.
   Para o `JAVA_HOME` seguir o asdf no shell, adicione ao `~/.zshrc`:
   `. ~/.asdf/plugins/java/set-java-home.zsh`

2. **Android SDK** (sem Android Studio):
   - Baixe as *command line tools* em <https://developer.android.com/studio#command-tools> e extraia em `~/Android/Sdk/cmdline-tools/latest/`.
   - Instale os pacotes e aceite as licenças:
     ```sh
     ~/Android/Sdk/cmdline-tools/latest/bin/sdkmanager "platform-tools" "platforms;android-36" "build-tools;37.0.0"
     flutter config --android-sdk ~/Android/Sdk
     flutter doctor --android-licenses
     ```
   - No `~/.zshrc`:
     ```sh
     export ANDROID_HOME="$HOME/Android/Sdk"
     export PATH="$ANDROID_HOME/platform-tools:$PATH"
     ```

3. **Celular físico**:
   ```sh
   sudo pacman -S --needed android-udev
   sudo usermod -aG adbusers $USER   # depois, saia e entre na sessão de novo
   ```
   No celular, ative *Opções do desenvolvedor → Depuração USB*. Ao plugar, aceite a chave RSA.
   `adb devices` deve listar o aparelho como `device`. Se aparecer `unauthorized`, desbloqueie a tela e aceite o aviso no celular.

4. Ative o hook de pre-push (roda os testes e2e no celular a cada `git push` que envia commits novos):
   ```sh
   make setup
   ```
   Com mais de um aparelho conectado, escolha um: `ANDROID_SERIAL=<serial> git push`.

5. Confira tudo com `flutter doctor`. A linha *Android toolchain* deve aparecer com ✓.

## Editor: Neovim

O editor usa o servidor de linguagem do próprio SDK (`dart language-server`), que vem com o Flutter do asdf. Confira que `dart` está no PATH: `command -v dart` deve apontar para `~/.asdf/shims/dart`.

- **LazyVim:** rode `:LazyExtras`, ative `lang.dart` e reinicie. Ele liga o `dartls` (via nvim-lspconfig), o Treesitter de Dart e o `dart format` ao salvar.
- **Neovim 0.11+ sem LazyVim**, com o plugin [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig) instalado:
  ```lua
  vim.lsp.enable('dartls')
  ```

Abra o Neovim na raiz do repositório (onde está o `pubspec.yaml`) e confira com `:checkhealth vim.lsp` que o `dartls` está anexado ao abrir um `.dart`. Rode `make gen` antes: sem os `*.g.dart`, o analisador acusa erros no drift.

## Comandos

Sempre rode com flavor. Um `flutter run` sem `--flavor` falha no Gradle.

| Comando         | O que faz                                                   |
|-----------------|-------------------------------------------------------------|
| `make gen`      | Gera o código do drift (`*.g.dart`). Rode após clonar e ao mudar tabelas |
| `make run-dev`  | Roda o flavor dev no celular conectado                       |
| `make run-prod` | Roda o flavor prod                                           |
| `make setup`    | Ativa o hook de pre-push (uma vez, após clonar)              |
| `make test`     | Testes unitários e de widget                                 |
| `make e2e`      | Testes e2e no celular conectado (rodam também no pre-push). Mantém o app dev instalado; com vários aparelhos: `make e2e DISPOSITIVO=<serial>` |
| `make analyze`  | Análise estática (`very_good_analysis`)                      |
| `make format`   | Formata o código                                             |
| `make icone`    | Gera o ícone do app (PNGs em `android/app/src/main/res/`) a partir de `tool/icone/*.svg`; precisa de `rsvg-convert` |
| `make apk-dev` / `make apk-prod` | Gera o APK em `build/app/outputs/flutter-apk/` |

## Flavors

| Flavor | applicationId                       | Nome no celular    | Entrypoint          |
|--------|-------------------------------------|--------------------|---------------------|
| dev    | `com.pauloaraujo.listamercado.dev`  | Lista (dev)        | `lib/main_dev.dart` |
| prod   | `com.pauloaraujo.listamercado`      | Lista de Mercado   | `lib/main_prod.dart`|

Os dois podem ficar instalados no mesmo aparelho ao mesmo tempo.

## Arquitetura e regras

MVVM com regras de negócio nas entidades. Camadas, padrão de log (5Ws), checagem de pacotes e LGPD estão em [`docs/arquitetura.md`](docs/arquitetura.md).

## CI

O GitHub Actions (`.github/workflows/ci.yml`) roda geração de código, formatação, análise, testes e build do APK dev a cada PR e a cada push na `main`. O APK fica disponível como artefato da execução.
