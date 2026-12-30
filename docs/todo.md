# Dívidas técnicas e melhorias futuras

Ao deixar algo para depois, anote aqui. Ao resolver, remova o item (o histórico fica no git).

## Dívidas técnicas

### Código
- [ ] **Rascunho da montagem só em memória:** fechar o app descarta a "Nova lista" em andamento.
- [ ] **Tela inicial — ajustes pequenos da revisão:**
  - o SQLite não liga `PRAGMA foreign_keys` (resolver junto com "apagar lista");
- [ ] **Tela sem retorno ao usuário em caso de falha.** O ViewModel registra o erro no log e desfaz a remoção, mas a View não mostra nenhuma mensagem. O estado de erro do carregamento usa um texto genérico.

### Testes e hook
- [ ] **O e2e deixa listas de teste no app dev**: `make e2e` mantém o app instalado (`--no-uninstall`) e cada execução cria duas listas "Lista E2E <instante>". Apagar ao final quando existir "apagar lista".

### CI e build
- [ ] **O CI roda duas vezes em cada PR** (`push` e `pull_request` em `.github/workflows/ci.yml`). Limitar o `push` à `main`.
- [ ] **O build de release é assinado com a chave de debug** (`android/app/build.gradle.kts`). Precisa de uma chave própria antes de publicar.
- [ ] **O namespace Kotlin `com.pauloaraujo.lista_mercado` difere do applicationId `com.pauloaraujo.listamercado`.** A diferença é só cosmética.
- [ ] **O `.gitignore` da raiz veio de um modelo do repositório do Flutter SDK** e tem regras sem sentido aqui (ex.: `/packages/flutter/coverage/`, `version`). Limpar.

### Documentação
- [ ] **O README não explica como configurar o Neovim** para usar o `dart language-server`.
- [ ] **O documento de design das regras** (`docs/superpowers/specs/2026-12-29-regras-arquitetura-design.md`) diz que `quem` é `instalacao:<id>`, mas o código e o `docs/arquitetura.md` usam `usuario`/`sistema`. Alinhar o documento de design.

## Melhorias futuras

- [ ] **Ilustrações pendentes do catálogo**: produtos sem desenho próprio usam o da categoria. A lista está em `docs/ilustracoes-pendentes.md`, gerada por `make catalogo`.
- [ ] **Próximas etapas da tela inicial** (design em `docs/superpowers/specs/2026-12-29-tela-inicial-listas-design.md`):
  - carregar mais ao rolar, se o número de listas crescer;
  - apagar lista; limpar a data depois de escolhida;
  - mensagem ao usuário quando salvar a lista falha.
- [ ] **Sincronização e lista compartilhada** (ex.: com a família): nova implementação de `ListaRepository` trocada em `listaRepositoryProvider`. Pela LGPD, exige consentimento explícito, exportação e exclusão dos dados do usuário (ver `docs/arquitetura.md`).
- [ ] **Identificador anônimo de instalação no campo `quem` do log**, quando vierem sync e contas.
- [ ] **Publicação na Play Store**: assinatura própria, ícone, nome e política de privacidade.
- [ ] **E2E no CI com emulador**, se rodar só no pre-push local deixar de ser suficiente.
