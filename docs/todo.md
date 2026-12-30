# Dívidas técnicas e melhorias futuras

Ao deixar algo para depois, anote aqui. Ao resolver, remova o item (o histórico fica no git).

## Dívidas técnicas

### Código
- [ ] **Montagem pelo catálogo — ajustes pequenos da revisão:**
  - `ProdutosPage` limpa a busca de produto num `microtask`: no primeiro quadro, a grade ainda usa a busca da categoria anterior (limpar antes do `push`);
  - o construtor público de `Rascunho` aceita quantidade 0 ou negativa (hoje só `aumentar`/`diminuir`/`daLista` criam rascunhos);
  - `ListaPage` mostraria "null · qtd" para produto fora do catálogo (o repositório já filtra);
  - `categoriasVisiveisProvider`/`produtosVisiveisProvider` recalculam a cada toque de quantidade (usar `select` na busca);
  - o teste "12 categorias e ids únicos" está no arquivo de testes da view, mas testa o domínio.
- [ ] **Ids dos produtos vêm do nome** (`tool/catalogo/gerar.mjs`): renomear um produto no `prototipo.mjs` muda o id, e itens já gravados com o id antigo deixam de aparecer nas listas. Antes de renomear, fixar os ids (ex.: tabela de ids no gerador).
- [ ] **Rascunho da montagem só em memória:** fechar o app descarta a "Nova lista" em andamento.
- [ ] **`CampoComAcao` sem uso** desde que o item passou a vir do catálogo: remover se nenhuma tela voltar a usá-lo.
- [ ] **Tela inicial — ajustes pequenos da revisão:**
  - `ListaPage` pode agendar mais de um `maybePop` quando a lista não existe (inofensivo hoje; usar um `ref.listen` que volte uma vez só);
  - o teste de nome longo do `CartaoLista` não confere que o total fica dentro do cartão;
  - o SQLite não liga `PRAGMA foreign_keys` (resolver junto com "apagar lista");
  - no cabeçalho de "Dê um nome para a lista", o "voltar" fica ao lado do título grande (no design, fica numa linha acima);
  - o texto do `CampoData` fica ~4 dp à esquerda do texto do `CampoRotulado`.
- [ ] **Componentes base — ajustes pequenos da revisão** (`lib/ui/components/`, `lib/ui/tema/`):
  - `temaApp()` usa `size: 24` em vez de `IconesApp.tamanho`;
  - `Cabecalho` tem o texto fixo `'Voltar'` (componentes deveriam receber textos por parâmetro);
  - o `ColorScheme` mantém as cores padrão do Material em `secondary` (verde-água), que aparecem se algum widget do Material usar essa cor;
  - o título do `Cabecalho` não tem limite de linhas, e com fonte ampliada um título longo pode ocupar a tela;
  - o `SeloContador` deixa de ser pílula quando a fonte cresce (raio fixo de 14; usar `StadiumBorder`);
  - a `BarraProgresso` não informa nada ao leitor de tela (falta um rótulo ou valor opcional);
  - o teste do `TituloSecao` confere dois `Expanded` em vez da marcação de cabeçalho.
- [ ] **Corrida rara no swipe-to-delete** (`lib/features/lista/viewmodel/lista_view_model.dart`, `remover`). Se o drift emitir uma lista antiga logo após o swipe (ex.: marcar e arrastar em poucos ms), o item volta com a mesma chave e o debug acusa "dismissed Dismissible still in tree". Em release, a linha aparece por um instante com altura zero.
- [ ] **Quebra de linha em valor de log** (`lib/core/log/log_5ws.dart`, `_valor`). `\n`/`\r` são postos entre aspas, mas não escapados, e a linha se divide em duas. Hoje todos os valores são constantes do código.
- [ ] **`ItemMarcavel` usa o título como chave do `Dismissible`** quando `key` é nula (`lib/ui/components/item_marcavel.dart`). Dois itens com o mesmo título e sem chave dariam erro de chave duplicada. Exigir `key` quando houver `aoRemover`.
- [ ] **Alternar "comprado" não é atômico no banco.** Grava o valor calculado a partir do item exibido, e dois toques muito rápidos gravam o mesmo valor. Antes era `comprado.not()` em SQL.
- [ ] **Tela sem retorno ao usuário em caso de falha.** O ViewModel registra o erro no log e desfaz a remoção, mas a View não mostra nenhuma mensagem. O estado de erro do carregamento usa um texto genérico.

### Testes e hook
- [ ] **O e2e desinstala o app dev do celular** ao terminar (comportamento do `flutter test`), o que apaga os dados do flavor dev a cada push. Investigar como manter o app instalado.
- [ ] **O hook de pre-push roda o e2e em todo push**, inclusive na exclusão de branch ou quando não há nada novo, porque ignora o stdin do hook.
- [ ] **A mensagem do hook engana quando o `adb` não está instalado**: diz "nenhum celular conectado".
- [ ] **Vários aparelhos conectados**: `make e2e` não escolhe um aparelho (`-d`), e o `flutter test` pode recusar a execução.

### CI e build
- [ ] **O CI roda duas vezes em cada PR** (`push` e `pull_request` em `.github/workflows/ci.yml`). Limitar o `push` à `main`.
- [ ] **O build de release é assinado com a chave de debug** (`android/app/build.gradle.kts`). Precisa de uma chave própria antes de publicar.
- [ ] **O namespace Kotlin `com.pauloaraujo.lista_mercado` difere do applicationId `com.pauloaraujo.listamercado`.** A diferença é só cosmética.
- [ ] **O `.gitignore` da raiz veio de um modelo do repositório do Flutter SDK** e tem regras sem sentido aqui (ex.: `/packages/flutter/coverage/`, `version`). Limpar.

### Documentação
- [ ] **O README não explica como configurar o Neovim** para usar o `dart language-server`.
- [ ] **O documento de design das regras** (`docs/superpowers/specs/2026-12-29-regras-arquitetura-design.md`) diz que `quem` é `instalacao:<id>`, mas o código e o `docs/arquitetura.md` usam `usuario`/`sistema`. Alinhar o documento de design.

## Melhorias futuras

- [ ] **Próximos projetos até o protótipo completo:** detalhes da lista (agrupada por categoria, "Editar" e "Ir às compras"), no mercado/concluída (progresso, "Concluir lista", cartão cinza com ✓) e comprar novamente.
- [ ] **Próximas etapas da tela inicial** (design em `docs/superpowers/specs/2026-12-29-tela-inicial-listas-design.md`):
  - estado "Concluída" (cartão cinza com ✓), junto com a tela "No mercado";
  - carregar mais ao rolar, se o número de listas crescer;
  - apagar lista; limpar a data depois de escolhida;
  - mensagem ao usuário quando salvar a lista falha.
- [ ] **Linha do carrinho** (tela "No mercado"): criar junto com essa tela.
- [ ] **Sincronização e lista compartilhada** (ex.: com a família): nova implementação de `ListaRepository` trocada em `listaRepositoryProvider`. Pela LGPD, exige consentimento explícito, exportação e exclusão dos dados do usuário (ver `docs/arquitetura.md`).
- [ ] **Identificador anônimo de instalação no campo `quem` do log**, quando vierem sync e contas.
- [ ] **Estratégia de migração do drift** antes da próxima mudança de schema (hoje: versão 3; v2 e v3 recriaram o banco do zero porque só havia dados de teste).
- [ ] **Publicação na Play Store**: assinatura própria, ícone, nome e política de privacidade.
- [ ] **E2E no CI com emulador**, se rodar só no pre-push local deixar de ser suficiente.
