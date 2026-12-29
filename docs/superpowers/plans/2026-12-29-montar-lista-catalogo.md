# Montar a lista pelo catálogo — plano de implementação

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Listas montadas só com produtos de um catálogo fixo (com quantidade): Categorias → Produtos → Revisão → Nome e data, também para editar.

**Architecture:** Um gerador Node em `tool/catalogo/` transforma a cópia do script do protótipo em SVGs + dados Dart (versionados). O domínio ganha `Catalogo`, `Quantidade` e `Rascunho`; `Item` vira produto + quantidade. `MontagemViewModel` (vivo) guarda o rascunho; as telas só montam componentes.

**Tech Stack:** Flutter 3.50.4, Riverpod 3, drift, `flutter_svg` (novo), Node (só no gerador).

**Spec:** `docs/superpowers/specs/2026-12-29-montar-lista-catalogo-design.md` (medidas, textos e regras estão lá).

## Global Constraints

- Regras de `docs/arquitetura.md`; domínio Dart puro + `meta`; logs 5Ws sem texto do usuário; cada regra testada onde mora.
- Visual só via `lib/ui/tema/` e `lib/ui/components/`; componentes sem cor literal (teste existente) e recebendo cor/caminho de ilustração por parâmetro.
- Pacote novo só `flutter_svg`; checklist na mensagem do commit.
- Arquivos gerados: nome **sem** `.g.dart` (esse padrão é ignorado pelo git), começam com `// Gerado por tool/catalogo/gerar.mjs — não editar.` e vão para o git.
- Ids: slug minúsculo sem acentos, palavras unidas por `-`; produto = `<categoria>-<produto>` (ex.: `hortifruti-maca`, `frios-e-laticinios-queijo`).
- Textos exatos: "Nova lista", "Editar lista", "Buscar categoria", "Buscar produto", "1 item na lista"/"n itens na lista", "Revisar a lista", "Adicionar", "Revisar lista", "qtd: n", "Diminuir <produto>"/"Aumentar <produto>", "Confirmar", "Nada encontrado. Tente buscar por outro nome.", "A lista ficou vazia. Volte e escolha os produtos.", "Dê um nome para a lista", "Confirme o nome e a data", "Editar".
- Antes de cada commit: `make format analyze test`. Commits terminam com `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

## Review Focus

1. **Busca com acento/maiúscula/espaços** (`'  MAÇÃ '`, `'maca'`) → acha "Maçã"; texto que não casa → lista vazia. Teste na Task 1.
2. **Cor com transparência no SVG** (sombras `rgba(...)` do protótipo) → sai como `fill`/`stroke` + `*-opacity`, nenhum `rgba(` nos arquivos. Teste na Task 1.
3. **Rascunho guardado vs. edição:** sair sem salvar de "Nova lista" e voltar → itens continuam; abrir "Editar" e sair → não mexe no guardado nem na lista. Teste na Task 4.
4. **Editar mantém "comprado"** de quem continua, tira quem saiu, adiciona quem entrou. Teste na Task 4.
5. **Produto que saiu do catálogo** gravado no banco → lista abre sem ele, sem exceção. Teste na Task 4.

---

## Mapa de arquivos

| Arquivo | Responsabilidade |
|---|---|
| `tool/catalogo/prototipo.js` | cópia literal das linhas de desenho + `DADOS` do protótipo, + `export { DADOS }` |
| `tool/catalogo/gerar.mjs` | gera SVGs e os dois `.dart` |
| `assets/ilustracoes/*.svg` | gerados |
| `lib/features/lista/domain/catalogo.dart` | `Categoria`, `Produto`, `Catalogo`, `normalizarBusca` |
| `lib/features/lista/domain/catalogo_gerado.dart` | gerado: `catalogoPadrao` |
| `lib/features/lista/view/aparencia_catalogo_gerado.dart` | gerado: cores e caminhos |
| `lib/features/lista/domain/quantidade.dart`, `rascunho.dart` | value object e rascunho |
| `lib/ui/components/ilustracao.dart`, `miniatura_categoria.dart`, `linha_item.dart`, `barra_total.dart`, `quadro_categoria.dart`, `cartao_produto.dart` | componentes |
| `lib/features/lista/viewmodel/montagem_view_model.dart` | montagem |
| `lib/features/lista/view/categorias_page.dart`, `produtos_page.dart`, `revisao_page.dart` | telas |

---

### Task 1: Catálogo — domínio, gerador e arquivos gerados

**Files:**
- Create: `lib/features/lista/domain/catalogo.dart`, `tool/catalogo/prototipo.js`, `tool/catalogo/gerar.mjs`, gerados (`catalogo_gerado.dart`, `aparencia_catalogo_gerado.dart`, `assets/ilustracoes/`)
- Modify: `pubspec.yaml` (`assets: - assets/ilustracoes/`), `Makefile` (`catalogo: node tool/catalogo/gerar.mjs`, no `.PHONY`)
- Test: `test/features/lista/domain/catalogo_test.dart`, `test/features/lista/view/aparencia_catalogo_test.dart`

**Interfaces:**
- Produces: `Produto({required String id, required String nome, required String categoriaId})`, `Categoria({required String id, required String nome, required List<Produto> produtos})` — `const`, imutáveis.
- Produces: `Catalogo(List<Categoria> categorias)` com `categorias`, `Produto? produto(String id)`, `Categoria? categoria(String id)`, `List<Categoria> categoriasQueCombinam(String texto)`, `List<Produto> produtosQueCombinam(String categoriaId, String texto)`; `String normalizarBusca(String)` (minúsculas, sem acentos — tabela própria para á à â ã ä é ê è í ó ô õ ö ú ü ç — e aparado).
- Produces (gerado): `const Catalogo catalogoPadrao` (ou `final`); `Color corDaCategoria(String categoriaId)`, `String ilustracaoDoProduto(String produtoId)` (`assets/ilustracoes/<id>.svg`), `String ilustracaoDaCategoria(String categoriaId)` (`assets/ilustracoes/categoria-<id>.svg`).

- [ ] **Step 1: Testes do domínio que falham** (`catalogo_test.dart`, com um catálogo pequeno montado no teste: categorias "Hortifruti" [Maçã, Banana] e "Padaria" [Pão francês]):
  - `normalizarBusca('  MAÇÃ ') == 'maca'`; `normalizarBusca('Pão') == 'pao'`.
  - **Review Focus 1:** `produtosQueCombinam('hortifruti', 'maca')` → [Maçã]; `('hortifruti', '  MAÇÃ ')` → [Maçã]; `('hortifruti', '')` e `('hortifruti', '   ')` → todos; `('hortifruti', 'xyz')` → vazio; categoria inexistente → vazio.
  - `categoriasQueCombinam('pad')` → [Padaria]; `('')` → todas na ordem.
  - `produto('hortifruti-banana')` acha; id inexistente → `null`.

- [ ] **Step 2: Rodar** `flutter test test/features/lista/domain/catalogo_test.dart` → FALHA. **Implementar** `catalogo.dart`. Rodar → PASSA.

- [ ] **Step 3: `prototipo.js`.** Copiar do script do quadro "Início" do canvas (artifact `8159beed-278a-4332-9253-452356cde492`, `project/Main.dc.html`, bloco `<script type="text/x-dc">`) as declarações de `const P` até o fim de `const DADOS = [...]` (inclui `SH`, `LZ`, `T` e as formas), sem alterar, e acrescentar `export { DADOS };`. Estrutura de `DADOS`: `[nomeCategoria, corHex, desenhoCategoria, [[nomeProduto, desenho], ...]]`; desenho = lista de `{d, f, s, w}`.

- [ ] **Step 4: `gerar.mjs`** (Node ESM, só módulos `node:`): importa `DADOS`; para cada desenho escreve SVG `viewBox="0 0 64 64"` com um `<path>` por traço (`d`; `fill` = `f` ou `none`; `stroke`/`stroke-width` quando `w > 0`; `stroke-linecap="round" stroke-linejoin="round"`); **cores `rgba(r,g,b,a)` viram `#rrggbb` + `fill-opacity`/`stroke-opacity`; `transparent` vira `none`**. Escreve os dois `.dart` (ordem do protótipo; nomes com acento como estão). Apaga SVGs antigos antes de gerar. Rodar `make catalogo`; conferir ≈58 SVGs e abrir 2 ou 3 num navegador.

- [ ] **Step 5: Testes de consistência que falham/passam** (`aparencia_catalogo_test.dart`):
  - todo produto e toda categoria de `catalogoPadrao` têm o arquivo do caminho devolvido (`File(...).existsSync()`);
  - `corDaCategoria` responde para toda categoria;
  - ids únicos em todo o catálogo; 12 categorias;
  - **Review Focus 2:** nenhum `.svg` em `assets/ilustracoes/` contém `rgba(` nem `transparent`.
  Rodar → PASSA (se falhar, o gerador está errado: corrigir e regerar).

- [ ] **Step 6:** `make format analyze test`. **Commit** `feat: catálogo de produtos e ilustrações geradas do protótipo`.

---

### Task 2: flutter_svg e componentes do catálogo

**Files:**
- Modify: `pubspec.yaml` (`flutter_svg`), `lib/ui/components/cartao_lista.dart`
- Create: `lib/ui/components/ilustracao.dart`, `miniatura_categoria.dart`, `linha_item.dart`, `barra_total.dart`, `quadro_categoria.dart`, `cartao_produto.dart`
- Test: um `test/ui/components/<nome>_test.dart` para cada, e `cartao_lista_test.dart`

**Interfaces:**
- Produces: `Ilustracao({required String caminho, required double tamanho})`.
- Produces: `MiniaturaCategoria({required Color fundo, required String ilustracao})`.
- Produces: `LinhaItem({required Color fundo, required String ilustracao, required String nome, Widget? fim})`.
- Produces: `BarraTotal({required String total, required String rotulo, required String rotuloAcao, required VoidCallback? aoAvancar})`.
- Produces: `QuadroCategoria({required String nome, required Color fundo, required String ilustracao, required VoidCallback aoTocar, String? contador})`.
- Produces: `CartaoProduto({required String nome, required Color fundo, required String ilustracao, required int quantidade, required VoidCallback aoAumentar, required VoidCallback aoDiminuir, required String rotuloAumentar, required String rotuloDiminuir})`.
- Produces: `CartaoLista(..., List<Widget> miniaturas = const [])`.

Nos testes, use um SVG real de `assets/ilustracoes/` (ex.: `assets/ilustracoes/hortifruti-maca.svg`); `pumpAndSettle` depois do `pumpWidget` para o SVG carregar.

- [ ] **Step 1: Checklist** do `flutter_svg` (`docs/arquitetura.md` › Pacotes) e `flutter pub add flutter_svg`. Guardar o resultado para o commit.

- [ ] **Step 2: Testes que falham:**
  - Ilustracao: renderiza `SvgPicture` com o tamanho dado; não aparece na árvore de semântica (`find.bySemanticsLabel(RegExp('.'))` dentro dela não acha nada / `ExcludeSemantics` presente).
  - MiniaturaCategoria: tamanho 38×38.
  - LinhaItem: mostra nome e `fim`; altura ≥ 56.
  - BarraTotal: mostra total e rótulo; toque chama `aoAvancar`; com `null` não chama e tem opacidade 0,45; `isSemantics(isButton: true, hasEnabledState: true, isEnabled: false)` no nó do rótulo de ação quando desabilitado.
  - QuadroCategoria: mostra nome; com `contador: '3'` mostra `SeloContador` com "3", sem contador não mostra; toque chama; semântica de botão com o nome.
  - CartaoProduto: `quantidade: 0` mostra "Adicionar" e não o controle; tocar "Adicionar" chama `aoAumentar`; `quantidade: 2` mostra "2" e o `ControleQuantidade` (rótulos "Diminuir Maçã"/"Aumentar Maçã" chamam os callbacks); tocar no quadro chama `aoAumentar`.
  - CartaoLista: com duas miniaturas, ambas aparecem; sem miniaturas, como hoje.

- [ ] **Step 3: Rodar** → FALHA. **Implementar** com as medidas do spec. Rodar → PASSA. `make format analyze test`.

- [ ] **Step 4: Commit** `feat: componentes do catálogo com flutter_svg` com o checklist do pacote na mensagem.

---

### Task 3: Quantidade e Rascunho

**Files:**
- Create: `lib/features/lista/domain/quantidade.dart`, `lib/features/lista/domain/rascunho.dart`
- Test: `test/features/lista/domain/quantidade_test.dart`, `test/features/lista/domain/rascunho_test.dart`

**Interfaces:**
- Consumes: `Catalogo`, `Categoria`, `Produto` (Task 1).
- Produces: `Quantidade(int)` (factory; < 1 → `QuantidadeInvalida`), `.valor`, igualdade por valor.
- Produces: `Rascunho([Map<String, int> itens = const {}])` imutável, igualdade por valor; `Map<String, int> get itens` (não modificável); `Rascunho aumentar(String produtoId)`; `Rascunho diminuir(String produtoId)`; `int quantidadeDe(String produtoId)`; `int get totalItens`; `int totalNaCategoria(Catalogo, String categoriaId)`; `bool get vazio`; `List<({Categoria categoria, List<({Produto produto, int quantidade})> itens})> grupos(Catalogo)` (ordem do catálogo; ids fora do catálogo ficam de fora).

- [ ] **Step 1: Testes que falham:**
  - Quantidade: 1 e 12 válidos; 0 e −1 lançam.
  - Rascunho: `aumentar` começa em 1 e soma; `diminuir` de 1 tira o produto; `diminuir` de ausente não muda; `totalItens` soma; `totalNaCategoria` soma só a categoria; `vazio`; `grupos` na ordem do catálogo mesmo com inserção fora de ordem; original não muda após `aumentar`.

- [ ] **Step 2: Rodar** → FALHA. **Implementar.** Rodar → PASSA. `make format analyze test`.

- [ ] **Step 3: Commit** `feat: domínio Quantidade e Rascunho da montagem`.

---

### Task 4: Item com produto e quantidade, banco v3, MontagemViewModel

**Files:**
- Modify: `item.dart`, `lista.dart`, `lista_repository.dart`, `app_database.dart` (+ `make gen`), `drift_lista_repository.dart`, `lista_view_model.dart`, `minhas_listas_view_model.dart`, `nova_lista_page.dart`, `lista_page.dart`, `inicio_page.dart`, `test/support/fake_lista_repository.dart` e os testes existentes de domínio/data/viewmodel/view
- Create: `lib/features/lista/viewmodel/montagem_view_model.dart`, `test/features/lista/viewmodel/montagem_view_model_test.dart`
- Delete: `lib/features/lista/domain/nome_item.dart`, `test/features/lista/domain/nome_item_test.dart`

**Interfaces:**
- Consumes: `Quantidade`, `Rascunho` (Task 3); `catalogoPadrao` (Task 1).
- Produces: `Item({required int id, required String produtoId, required Quantidade quantidade, required bool comprado})`.
- Produces: `Rascunho.daLista(Lista)` (factory em `rascunho.dart`, acrescentada aqui porque depende do novo `Item`; teste em `rascunho_test.dart`).
- Produces: `Lista` — `totalItens` soma quantidades; `situacao` com `NoCarrinho(marcados, itens.length)`; `List<String> categoriasDosItens(Catalogo)`.
- Produces (`ListaRepository`): `observarListas()`, `observarLista(int)`, `criar(NomeLista, DateTime?, Rascunho) → Future<Lista>`, `editar(int id, NomeLista, DateTime?, Rascunho) → Future<void>`, `atualizarItem(Item)`.
- Produces: `catalogoProvider` (`Provider<Catalogo>`, padrão `catalogoPadrao`) em `lib/app/providers.dart`; o repositório drift recebe o `Catalogo` para ignorar ids desconhecidos.
- Produces: `montagemViewModelProvider` (`NotifierProvider<MontagemViewModel, EstadoMontagem>`, não autoDispose); `EstadoMontagem` (`Rascunho rascunho`, `String busca`, `int? editandoListaId`, `String nome`, `DateTime? data` — nome/data só para pré-preencher a edição); métodos `iniciarNova()`, `iniciarEdicao(Lista)`, `aumentar(String)`, `diminuir(String)`, `buscar(String)`, `sairSemSalvar()`, `Future<bool> salvar(String nome, DateTime? data)`.

- [ ] **Step 1: Testes de domínio que falham:** `lista_test.dart` adaptado: total `2+6 = 8`; `NoCarrinho(1, 2)` com 1 de 2 produtos comprado; `categoriasDosItens` distintas na ordem do catálogo. `item_test.dart` adaptado ao novo construtor.

- [ ] **Step 2: Testes de data que falham** (`drift_lista_repository_test.dart` reescrito):
  - criar com rascunho `{hortifruti-maca: 6, padaria-pao-frances: 12}` → lista com 2 itens e quantidades;
  - **Review Focus 4:** marcar maçã; `editar` com `{hortifruti-maca: 3, bebidas-agua: 1}` → maçã com quantidade 3 **e comprada**, pão some, água entra não comprada; nome e data trocados;
  - **Review Focus 5:** inserir direto no banco um item com `produtoId: 'sumiu-do-catalogo'` → `observarLista` devolve a lista sem ele;
  - banco v2 (schema v2 em `NativeDatabase.memory(setup:)` com `PRAGMA user_version = 2`) abre vazio;
  - ordem, isolamento, data sem fuso e `null` para id inexistente, como hoje.
  (Ids de produto nos testes: usar os de `catalogoPadrao`; conferir no arquivo gerado.)

- [ ] **Step 3: Testes de ViewModel que falham** (`montagem_view_model_test.dart`, repositório falso):
  - `iniciarNova` vazio; `aumentar`/`diminuir` mudam o rascunho;
  - **Review Focus 3:** `iniciarNova` + `aumentar(maçã)` + `sairSemSalvar` + `iniciarNova` → maçã continua; `iniciarEdicao(lista)` → rascunho da lista; `sairSemSalvar` → `iniciarNova` traz o guardado de antes (não o da lista);
  - `salvar` no modo nova cria com o rascunho, limpa rascunho e guardado, loga `lista_criada`; no modo editar chama `editar`, loga `lista_editada`;
  - nome vazio → `false` e `nome_lista_recusado`; falha → `false` e `falha_ao_salvar_lista`; toque duplo → uma criação só (mover os testes de `MinhasListasViewModel.criar` para cá).

- [ ] **Step 4: Rodar** → FALHA. **Implementar** domínio, `Itens` v3 (`produtoId` texto, `quantidade` inteiro, único `listaId`+`produtoId`), `onUpgrade` recriando, repositório (`editar` numa transação: atualiza nome/data, apaga quem saiu, atualiza quantidade de quem fica, insere quem entrou), fake, `catalogoProvider`, `MontagemViewModel`; `MinhasListasViewModel` sem `criar`; `ListaViewModel` só com `alternarComprado`.

- [ ] **Step 5: Telas mínimas para compilar (o fluxo completo vem na Task 5):** `NovaListaPage` chama `MontagemViewModel.salvar` e usa o título "Confirme o nome e a data" com nome/data pré-preenchidos quando `editandoListaId != null`; `ListaPage` sem campo de texto e sem arrastar, itens "Maçã · qtd: 6" (nome via `catalogoProvider`); "Nova lista" no início chama `iniciarNova` e abre `NovaListaPage` (provisório até a Task 5).

- [ ] **Step 6: Rodar** `make format analyze test` → passa (o E2E é reescrito na Task 5).

- [ ] **Step 7: Commit** `feat: itens do catálogo com quantidade, banco v3 e MontagemViewModel`.

---

### Task 5: Telas da montagem, edição, início e E2E

**Files:**
- Create: `lib/features/lista/view/categorias_page.dart`, `produtos_page.dart`, `revisao_page.dart`
- Modify: `inicio_page.dart`, `lista_page.dart`, `nova_lista_page.dart`, `textos_lista.dart` (+ teste), `integration_test/lista_e2e_test.dart`, `docs/arquitetura.md`, `docs/todo.md`

**Interfaces:**
- Consumes: componentes (Task 2), `montagemViewModelProvider`, `catalogoProvider`, aparência gerada (Task 1).
- Produces: `CategoriasPage()`, `ProdutosPage({required String categoriaId})`, `RevisaoPage()`; `textoTotalNaLista(int)` → "1 item na lista"/"n itens na lista".

- [ ] **Step 1: Teste que falha:** `textos_lista_test.dart` ganha `textoTotalNaLista(1) == '1 item na lista'`, `(7) == '7 itens na lista'`. Rodar → FALHA; implementar → PASSA.

- [ ] **Step 2: Telas** conforme o spec:
  - Rotas com nome: `/categorias`, `/produtos`, `/revisao`, `/nome`. `CategoriasPage` voltar → `sairSemSalvar()` + pop.
  - `ProdutosPage` limpa a busca ao entrar e ao sair (`buscar('')`).
  - Seta da `BarraTotal` → `RevisaoPage` (desabilitada com rascunho vazio). `RevisaoPage` "Confirmar" → `NovaListaPage`.
  - `NovaListaPage` salvar com sucesso: modo nova → `popUntil` a primeira rota; modo editar → `popUntil` a rota da lista (`/lista`).
  - `InicioPage`: "Nova lista" → `iniciarNova()` + `CategoriasPage`; cartões com até 3 `MiniaturaCategoria` de `lista.categoriasDosItens(catalogo)`.
  - `ListaPage` (rota `/lista`): `BotaoFlutuante(IconesApp.editar, 'Editar', fundo: CoresApp.texto)` em baixo à esquerda (16/30) → `iniciarEdicao(lista)` + `CategoriasPage`.

- [ ] **Step 3: E2E** reescrito (`'monta, salva e edita uma lista pelo catálogo'`): Nova lista → tocar "Hortifruti" → tocar "Adicionar" da Maçã → "Aumentar Maçã" → voltar → selo "2" em Hortifruti → seta → revisão mostra "qtd: 2" → Confirmar → digitar "Lista E2E" → Salvar → cartão com "2 itens" → abrir → marcar Maçã → "Editar" → Hortifruti → "Diminuir Maçã" → voltar → seta → Confirmar → Salvar → de volta na lista com "Maçã · qtd: 1" marcada → voltar → cartão "1 item" e "1 de 1 no carrinho".

- [ ] **Step 4: Docs.** `docs/arquitetura.md`: LGPD (itens = produto do catálogo, quantidade, comprado) e uma linha "Catálogo e ilustrações: gerados por `make catalogo` a partir de `tool/catalogo/prototipo.js`; não editar os gerados." `docs/todo.md`: ids derivados do nome (renomear quebra itens gravados); rascunho só em memória; migração do drift (hoje v3); próximos projetos (detalhes, no mercado/concluída, comprar novamente).

- [ ] **Step 5: Verificação final:** `make format analyze test` limpo; `make e2e` com o celular → passa; no aparelho, conferir a grade de categorias, a de produtos com ilustrações nítidas e o cartão com miniaturas.

- [ ] **Step 6: Commit** `feat: telas de montagem pelo catálogo e edição da lista`.
