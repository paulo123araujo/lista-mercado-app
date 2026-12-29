# Montar a lista pelo catálogo — design

Data: 2026-12-29
Fonte do visual: canvas "Telas do app Lista de Mercado" (claude.ai/artifact/GyRN7A6k5rApXX5BMmk6e5), quadros "Nova lista: categorias", "Produtos da categoria", "Revisão da lista", "Nome e data" e "Editar lista"; dados e desenhos no script do quadro "Início" (`DADOS` e as funções de desenho).
Anteriores: `2026-12-29-tema-componentes-base-design.md`, `2026-12-29-tela-inicial-listas-design.md`.

## Intenção

Uma lista passa a ser montada **só com produtos de um catálogo fixo**, com quantidade, como no design. É o primeiro de quatro projetos para chegar ao protótipo completo: **montar a lista** (este) → detalhes → no mercado/concluída → comprar novamente. Ao final deste, o app monta, edita e mostra listas pelo catálogo.

## Objetivos

- Catálogo do design no app: 12 categorias e seus produtos (≈46), cada um com nome, cor e ilustração.
- Fluxo de montagem: Categorias → Produtos → Revisão → Nome e data, com busca e quantidades.
- "Editar lista" pelo mesmo fluxo, partindo dos itens da lista.
- Item = produto do catálogo + quantidade (o texto livre deixa de existir).
- Tela inicial com miniaturas de categoria e total somando quantidades.

## Fora do escopo (não-objetivos)

- Tela de detalhes, "Ir às compras"/no mercado, concluída, comprar novamente (próximos projetos).
- Itens fora do catálogo; editar o catálogo (decisão do usuário: só catálogo).
- Guardar o rascunho entre aberturas do app.
- Migrar dados: o banco é recriado de novo (v3); os itens atuais são texto livre de teste.

## O que faria isto falhar mesmo funcionando

- Nome, cor ou desenho de um produto desencontrados entre catálogo e ilustração.
- Regras (quantidade mínima, busca, total, agrupamento) fora das entidades.
- Ilustração ou dado do catálogo baixado da internet; build dependendo de Node.
- Ilustração anunciada pelo leitor de tela (são decorativas; o nome já está escrito).

## Restrições

- Regras de `docs/arquitetura.md` (camadas, logs 5Ws sem texto do usuário, LGPD, componentes, testes no nível da regra).
- Visual só via `lib/ui/tema/` e `lib/ui/components/`; componentes recebem cor e caminho da ilustração por parâmetro.
- Pacote novo só `flutter_svg` (checklist em `docs/arquitetura.md`; resultado já levantado: publisher `flutter.dev`, 2.6.0 de 2026-12-11, OSV `{}`, 150/160 — conferir de novo no commit).

## Caminhos considerados (ilustrações)

| Caminho | Troca | Decisão |
|---|---|---|
| **A. Arquivos SVG gerados + `flutter_svg`** | Formato do design vai direto ao app; arquivos visíveis e trocáveis; pacote do time do Flutter. Custo: um pacote e leitura do arquivo ao abrir (com cache) | **Escolhido pelo usuário** |
| B. Código Dart gerado com `Path` pronto, pintor próprio | Sem pacote; mas arquivo gerado enorme e conversão de arcos própria, que erra em silêncio | Não |
| C. PNG por densidade | ~174 arquivos, app maior, borra fora dos tamanhos gerados | Não |

Também combinado: catálogo e montagem num projeto só (o catálogo sozinho não aparece em lugar nenhum).

## Decisões

### Gerador do catálogo (`tool/catalogo/`)

- `tool/catalogo/prototipo.js`: cópia literal, do script do protótipo, das funções de desenho (`P`, `S`, `E`, `C`, `R`, sombras, formas como `garrafa`, `lata`…) e de `DADOS`. É a **fonte** do catálogo.
- `tool/catalogo/gerar.mjs` (Node, sem dependências) lê `prototipo.js` e grava:
  - `assets/ilustracoes/<id>.svg` — um por produto e um por categoria (`categoria-<id>.svg`, o desenho que a categoria usa no protótipo). `viewBox="0 0 64 64"`, cada traço com `fill`, `stroke`, `stroke-width`, `stroke-linecap/linejoin="round"` como no protótipo.
  - `lib/features/lista/domain/catalogo_gerado.dart` — dados do catálogo (ids, nomes, ordem) em Dart puro.
  - `lib/features/lista/view/aparencia_catalogo_gerado.dart` — cor de fundo por categoria (`Color`) e caminho da ilustração por produto/categoria.
- Tudo o que é gerado vai para o git (o build não usa Node). Arquivos gerados começam com o comentário "Gerado por tool/catalogo/gerar.mjs — não editar".
- `make catalogo` roda o gerador.
- **Ids estáveis**: slug sem acentos do nome — categoria `hortifruti`, produto `hortifruti-maca`. Ids são gravados no banco; mudar um nome no catálogo muda o id (registrar no `todo.md`).

### Domínio (`lib/features/lista/domain/`)

- **`Categoria`** (id, nome, produtos) e **`Produto`** (id, nome, categoriaId) — imutáveis.
- **`Catalogo`** — categorias na ordem do design; `Produto? produto(String id)`; `Categoria? categoria(String id)`.
  - Busca: `List<Categoria> categoriasQueCombinam(String texto)` e `List<Produto> produtosQueCombinam(String categoriaId, String texto)`. Regra: compara sem acentos e sem maiúsculas, "contém"; texto vazio (ou só espaços) devolve tudo.
  - `catalogoPadrao` — instância com os dados de `catalogo_gerado.dart`.
- **`Quantidade`** — value object inteiro ≥ 1 (`QuantidadeInvalida` abaixo disso).
- **`Item`** — `id`, `produtoId`, `quantidade` (`Quantidade`), `comprado`; `alternarComprado()` como hoje. `NomeItem` sai.
- **`Rascunho`** — itens em montagem (`produtoId → quantidade`), imutável:
  - `aumentar(produtoId)` (+1, começa em 1), `diminuir(produtoId)` (−1; em 0 o produto sai), `quantidadeDe(produtoId)` (0 se ausente);
  - `totalItens` (soma das quantidades), `totalNaCategoria(categoriaId)` (soma, para o selo);
  - `vazio`; `grupos(Catalogo)` → categorias com seus itens, ambos na ordem do catálogo.
  - `Rascunho.daLista(Lista)` para editar.
- **`Lista`** muda:
  - `totalItens` = **soma das quantidades** ("22 itens");
  - `situacao` continua; `NoCarrinho(marcados, total)` conta **produtos** (como o protótipo: "3 de 22 no carrinho" conta linhas);
  - `categoriasDosItens(Catalogo)` → ids distintos na ordem do catálogo (a tela usa as 3 primeiras).
- **`ListaRepository`**:
  - `criar(NomeLista, DateTime?, Rascunho)`;
  - `editar(int id, NomeLista, DateTime?, Rascunho)` — troca os itens; um produto que continua na lista **mantém o "comprado"**;
  - `atualizarItem(Item)` (marcar); `observarListas`, `observarLista` como hoje; `adicionarItem` e `removerItem` saem.

### Dados

- `Itens`: id, `listaId`, `produtoId` (texto), `quantidade` (inteiro), `comprado`; único por (`listaId`, `produtoId`).
- `schemaVersion` 3, recriando do zero como na v2. `todo.md`: migração continua pendente para a próxima mudança.
- Produto que não existe mais no catálogo (id antigo): o item é ignorado ao montar a `Lista`. O repositório não loga (não tem logger); o caso fica coberto por teste e anotado no `todo.md` junto com "ids derivados do nome".

### ViewModels

- **`MontagemViewModel`** (mantido vivo; não `autoDispose`): estado = `Rascunho` + `busca` + modo (`nova` ou `editar(listaId)`).
  - `iniciarNova()` — usa o rascunho guardado da última "Nova lista" abandonada (memória; fechar o app descarta);
  - `iniciarEdicao(Lista)` — rascunho da lista; não toca no guardado;
  - `aumentar`, `diminuir`, `buscar(texto)`, `limparBusca()`;
  - `sairSemSalvar()` — no modo `nova`, guarda o rascunho; no `editar`, descarta;
  - `salvar(String nome, DateTime? data)` → `Future<bool>`: cria ou edita; sucesso limpa o rascunho (e o guardado, no modo nova); trava de toque duplo como `MinhasListasViewModel.criar` (que sai daqui).
  - Logs: `lista_criada`, `lista_editada`, `nome_lista_recusado`, `falha_ao_salvar_lista`; aumentar/diminuir não logam.
- `MinhasListasViewModel` fica só com a observação.
- `ListaViewModel` fica com `alternarComprado`; `adicionar` e `remover` saem.

### Componentes novos (`lib/ui/components/`)

Todos recebem textos, cores e caminhos por parâmetro.

- **`Ilustracao`** — `caminho` (asset), `tamanho`; `SvgPicture.asset`, excluída da semântica.
- **`QuadroCategoria`** — `nome`, `fundo`, `ilustracao`, `contador` (`String?`), `aoTocar`. Quadro 104 px, raio 22, ilustração 78; nome `legenda` abaixo (7 de espaço); `SeloContador` no canto (−5 topo, −4 direita) quando há contador. Botão; rótulo "nome" + contador.
- **`CartaoProduto`** — `nome`, `fundo`, `ilustracao`, `quantidade` (int), `aoAumentar`, `aoDiminuir`, rótulos acessíveis. Cartão raio 20 com anel interno (3 px `acao` com quantidade, 2 px `divisorClaro` sem), 3 de espaço; quadro 88 raio 17, ilustração 68; nome `legenda`; embaixo "Adicionar" (`legenda`, `textoApoio`, 44 de altura) ou `ControleQuantidade` com o número em `botao` (18 bold). Tocar no quadro também aumenta.
- **`LinhaItem`** — `fundo`, `ilustracao`, `nome`, `final` (widget à direita). Quadro 44 raio 13, ilustração 35; nome `corpo`; altura mínima 56; 12 de espaço.
- **`BarraTotal`** — `total` ("7"), `rotulo` ("itens na lista"), `rotuloAcao` (acessível), `aoAvancar` (`null` = desabilitado, opacidade 0,45). Fundo `texto`, texto branco; total `titulo` (28), rótulo `apoio`; botão 72×52 raio 26 fundo `cabecalho` com `IconesApp.avancar`; espaçamento 14/16/28/20, respeitando a área do sistema.
- **`MiniaturaCategoria`** — `fundo`, `ilustracao`: 38 px raio 12, ilustração 30.
- **`CartaoLista`** ganha `miniaturas` (`List<Widget>`, opcional), à direita da situação, 6 de espaço.
- **`Cabecalho`**: sem mudança (o campo de busca entra pelo `rodape`).

### Telas (`lib/features/lista/view/`)

- **`CategoriasPage`**: `Cabecalho(titulo: 'Nova lista' | 'Editar lista', aoVoltar, rodape: CampoBusca('Buscar categoria'))`; grade de 3 colunas (16 vertical, 10 horizontal) de `QuadroCategoria` com o total da categoria no selo; `BarraTotal` embaixo ("1 item na lista" / "n itens na lista"; ação "Revisar a lista"); busca sem resultado → "Nada encontrado. Tente buscar por outro nome."; voltar → `sairSemSalvar` + pop.
- **`ProdutosPage(categoriaId)`**: `Cabecalho(titulo: nome da categoria, aoVoltar, rodape: CampoBusca('Buscar produto'))`; grade 3 colunas de `CartaoProduto`; mesma `BarraTotal`; a busca é limpa ao entrar e ao voltar.
- **`RevisaoPage`**: `Cabecalho(titulo: 'Revisar lista', aoVoltar)`; grupos por categoria com `TituloSecao` e `LinhaItem` + `ControleQuantidade` ("qtd: n"; rótulos "Diminuir Maçã"/"Aumentar Maçã"); vazio → "A lista ficou vazia. Volte e escolha os produtos."; `BotaoPrincipal('Confirmar')` desabilitado se vazio.
- **`NovaListaPage`** vira a tela "Nome e data" do fluxo: título "Dê um nome para a lista" (nova) ou "Confirme o nome e a data" (editar, com nome e data preenchidos); "Salvar" chama `MontagemViewModel.salvar`; sucesso volta para o início (nova) ou para a lista (editar). Mantém a correção do teclado após o seletor.
- **`InicioPage`**: "Nova lista" → `iniciarNova()` + `CategoriasPage`; cartões com até 3 `MiniaturaCategoria`.
- **`ListaPage`** (provisória até o projeto de detalhes): sem campo de texto e sem arrastar para remover; cada item "Maçã · qtd: 6" com marcar (`ItemMarcavel`); `BotaoFlutuante(IconesApp.editar, 'Editar', fundo: CoresApp.texto)` → `iniciarEdicao(lista)` + `CategoriasPage`.
- Navegação com `Navigator`; rotas com `RouteSettings(name:)` para voltar ao ponto certo (`popUntil`).

### LGPD

`docs/arquitetura.md`, "Dados tratados hoje": itens passam a ser "produto do catálogo, quantidade, comprado".

### Testes

- Domínio: `Quantidade`; `Catalogo` (ordem; busca sem acento/maiúscula, "maca" acha "Maçã"; vazio devolve tudo; ids únicos); `Rascunho` (aumentar/diminuir até sair; totais; grupos na ordem do catálogo; `daLista`); `Lista` (total somando quantidades; situação contando produtos; categorias distintas na ordem do catálogo).
- Catálogo × ilustrações: todo produto e categoria do `catalogoPadrao` tem o `.svg` em `assets/ilustracoes/` e cor em `aparencia_catalogo_gerado.dart` (teste que lê o sistema de arquivos).
- Data (memória): criar com itens e quantidades; editar mantém "comprado" de quem continua e tira quem saiu; produto fora do catálogo ignorado; v2 abre vazio.
- ViewModels: `MontagemViewModel` (guardado ao sair sem salvar no modo nova; descartado no editar; salvar cria/edita; toque duplo; nome vazio; falha do repositório).
- Componentes novos, cada um isolado (textos, toques, desabilitado, semântica, ilustração fora da semântica).
- E2E: Nova lista → Hortifruti → adicionar Maçã duas vezes → voltar → selo "2" → avançar → revisão → Confirmar → nome → Salvar → cartão "2 itens" → abrir → marcar → "Editar" → diminuir → salvar → cartão atualizado.

### Documentação

`docs/arquitetura.md` (LGPD; nota de que `tool/catalogo/` gera catálogo e ilustrações); `docs/todo.md` (ids derivados do nome; rascunho só em memória; peças dos próximos projetos).

## Deixado para o construtor

- Detalhes do gerador Node (estrutura do script), desde que saída e ids sejam os descritos.
- Forma de expor `catalogoPadrao` aos ViewModels (provider ou constante).
- Detalhes internos dos widgets, desde que medidas, textos e parâmetros valham.
