# Dívidas técnicas e melhorias futuras

Ao deixar algo para depois, anote aqui. Ao resolver, remova o item (o histórico fica no git).

## Dívidas técnicas

### Código
- [ ] **Rascunho da montagem só em memória:** fechar o app descarta a "Nova lista" em andamento.
- [ ] **Tela inicial — ajustes pequenos da revisão:**
  - o SQLite não liga `PRAGMA foreign_keys` (resolver junto com "apagar lista");
- [ ] **Tela sem retorno ao usuário em caso de falha.** Ao falhar salvar, marcar ou concluir, o ViewModel registra o erro no log, mas a View não mostra nenhuma mensagem. Para mostrar, o ViewModel precisa distinguir falha de toque duplo (hoje os dois retornam `false`). O estado de erro do carregamento usa um texto genérico.

### Testes e hook
- [ ] **O e2e deixa listas de teste no app dev**: `make e2e` mantém o app instalado (`--no-uninstall`) e cada execução cria duas listas "Lista E2E <instante>". Apagar ao final quando existir "apagar lista".

### CI e build
- [ ] **O build de release é assinado com a chave de debug** (`android/app/build.gradle.kts`). Precisa de uma chave própria antes de publicar.

## Melhorias futuras

- [ ] **Ilustrações pendentes do catálogo**: produtos sem desenho próprio usam o da categoria. A lista está em `docs/ilustracoes-pendentes.md`, gerada por `make catalogo`; o processo, em `docs/ilustracoes.md`.
- [ ] **Próximas etapas da tela inicial** (design em `docs/superpowers/specs/2026-12-29-tela-inicial-listas-design.md`):
  - carregar mais ao rolar, se o número de listas crescer;
  - apagar lista; limpar a data depois de escolhida;
  - mensagem ao usuário quando salvar a lista falha.
- [ ] **Sincronização e lista compartilhada** (ex.: com a família): nova implementação de `ListaRepository` trocada em `listaRepositoryProvider`. Pela LGPD, exige consentimento explícito, exportação e exclusão dos dados do usuário (ver `docs/arquitetura.md`).
- [ ] **Identificador anônimo de instalação no campo `quem` do log**, quando vierem sync e contas.
- [ ] **Publicação na Play Store**: assinatura própria, nome, ícone de 512 px da loja e política de privacidade.
- [ ] **E2E no CI com emulador**, se rodar só no pre-push local deixar de ser suficiente.
