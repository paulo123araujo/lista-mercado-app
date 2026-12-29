# Tela inicial com as listas — design

Data: 2026-12-29
Fonte do visual: canvas "Telas do app Lista de Mercado" (claude.ai/artifact/GyRN7A6k5rApXX5BMmk6e5), quadros "Início" e "Nome e data".
Base visual: `docs/superpowers/specs/2026-12-29-tema-componentes-base-design.md` (tema e componentes já prontos).

## Intenção

O app passa de **uma lista solta de itens** para **várias listas**, com a tela inicial "Minhas listas" como porta de entrada. Esta etapa entrega um app usável: ver as listas, criar uma lista com nome e data, abrir e mexer nos itens dela. As telas de categorias, produtos, revisão e "No mercado" vêm depois, uma por vez.

## Objetivos

- Tela inicial com um cartão por lista e botão "Nova lista".
- Tela "Dê um nome para a lista" (nome obrigatório, data de previsão opcional) que cria a lista vazia.
- Tocar no cartão abre a tela de itens atual, agora daquela lista (detalhes provisório).
- Domínio com `Lista` contendo seus itens e as regras de resumo.

## Fora do escopo (não-objetivos)

- Estado "Concluída" e o cartão cinza com ✓ — entram com a tela "No mercado", que é quem conclui.
- Miniaturas de categoria no cartão — entram com o catálogo de produtos e as ilustrações.
- Quantidade por item — entra com a tela de produtos. Até lá, "itens" = número de itens.
- Carregar mais ao rolar — o banco é local; uma lista que desenha só o visível basta.
- Editar, renomear ou apagar lista; limpar a data depois de escolhida.
- Migrar os dados atuais: são de teste, o banco é recriado do zero (decisão do usuário).

## O que faria isto falhar mesmo funcionando

- Regras de resumo (total, "no carrinho", data) espalhadas entre banco, ViewModel e View em vez de morar em `Lista`.
- Nome da lista ou de item aparecendo em log.
- Itens de uma lista aparecendo em outra.
- O app quebrar ao abrir num aparelho que já tem o banco antigo.

## Restrições

- Regras de `docs/arquitetura.md` (camadas, logs 5Ws, LGPD, componentes, testes no nível da regra).
- Visual só via `lib/ui/tema/` e componentes de `lib/ui/components/`.
- Sem pacote novo. `flutter_localizations` (SDK) para o seletor de data em português.

## Caminhos considerados

| Caminho | Troca | Decisão |
|---|---|---|
| A. `Lista` só com nome/data; resumo (total, marcados) calculado em SQL pelo repositório | Leve; mas a regra fica dividida entre consulta e formatação, fora da entidade | Não |
| **B. `Lista` contém seus itens; resumo é método da entidade** | Regra num só lugar, testada na entidade; concluída e quantidade cabem no mesmo objeto. A tela inicial lê os itens de todas as listas — irrelevante num banco local | **Escolhido pelo usuário** |
| C. Duas features (`listas` e `itens`) com domínios próprios | Pastas menores; mas as mesmas tabelas e o conceito "lista" em dois lugares | Não |

## Decisões

### Domínio (`lib/features/lista/domain/`)

- **`NomeLista`** — value object como `NomeItem`: apara espaços; vazio lança `NomeListaInvalido`; igualdade por valor.
- **`Item`** — continua como está (id, nome, comprado).
- **`Lista`** — entidade imutável: `id` (int), `nome` (`NomeLista`), `dataPrevista` (data sem hora, opcional), `itens` (`List<Item>`, não modificável).
  - `int get totalItens` — número de itens.
  - `SituacaoLista get situacao` — regra, nesta ordem:
    1. algum item comprado → `NoCarrinho(marcados, total)`;
    2. senão, com `dataPrevista` → `ComData(data)`;
    3. senão → `SemData()`.
  - `SituacaoLista` é `sealed` com as três variantes; a View transforma em texto.
- **`ListaRepository`** (substitui a interface atual):
  - `Stream<List<Lista>> observarListas()` — da mais recente para a mais antiga (ordem de criação). A ordem é contrato do repositório e testada na camada data.
  - `Stream<Lista?> observarLista(int id)` — `null` se não existir.
  - `Future<Lista> criar(NomeLista nome, DateTime? dataPrevista)`.
  - `Future<Item> adicionarItem(int listaId, NomeItem nome)`, `Future<void> atualizarItem(Item item)`, `Future<void> removerItem(int id)`.

### Dados (`lib/features/lista/data/`)

- Tabelas `Listas` (id autoincremento, nome, data prevista opcional) e `Itens` (id, `listaId` referenciando `Listas`, nome, comprado).
- Data prevista guardada **só como data** (sem hora nem fuso), para não mudar de dia ao converter. *Formato: chamada do construtor.*
- **Recriar do zero:** `schemaVersion` 2, com `onUpgrade` que apaga as tabelas antigas e cria as novas. Um aparelho com o banco da versão 1 abre normal, com o banco vazio.
- `docs/todo.md`: o item "Estratégia de migração do drift" continua, agora para a próxima mudança de schema (versão hoje: 2).

### ViewModels (`lib/features/lista/viewmodel/`)

- **`MinhasListasViewModel`** (`StreamNotifier<List<Lista>>`, observa `observarListas`).
  - `Future<bool> criar(String nome, DateTime? dataPrevista)` — `false` se o nome não forma `NomeLista` ou se o repositório falha; loga como os vizinhos.
- **`ListaViewModel`** passa a ser por lista (`family` com `listaId`, observa `observarLista`). `adicionar`, `alternarComprado` e `remover` seguem iguais, agora com `listaId`; a remoção otimista continua.
- Logs 5Ws: `lista_criada`, `nome_lista_recusado`, `falha_ao_criar_lista`, e os de item como hoje. Nunca o nome da lista ou do item.

### Formato de data e textos

- `lib/core/formato/data_curta.dart`: `String dataCurta(DateTime data)` → `"qua., 30 de dezembro"`. Tabelas próprias de dias (`dom., seg., ter., qua., qui., sex., sáb.`) e meses (minúsculos, por extenso). Sem pacote.
- Textos do cartão, feitos na View:
  - total: `"1 item"`, `"n itens"` (`"0 itens"` para lista vazia);
  - `NoCarrinho` → `"m de n no carrinho"`; `ComData` → `dataCurta(data)`; `SemData` → `"Sem data"`.

### Componentes novos (`lib/ui/components/`)

- **`CartaoLista`** — `titulo`, `total`, `situacao` (textos prontos), `aoTocar`. Do design: fundo `fundo`, borda 2 px `texto`, raio 20, espaçamento 14/16, 10 entre linhas; título `subtitulo` à esquerda e total `legenda` à direita na 1ª linha; situação `apoio` na 2ª. Um só botão para o leitor de tela, com o conteúdo como rótulo.
- **`CampoData`** — `rotulo`, `texto` (data já formatada, ou `null`), `dica` (mostrada quando `texto` é `null`), `aoTocar`. Mesmo visual do `CampoRotulado` (rótulo acima, caixa 56 px, borda do tema), somente leitura; o toque abre o seletor (quem abre é a View). Anunciado como botão com rótulo + valor.

### Telas (`lib/features/lista/view/`)

- **`InicioPage`** (nova home do app):
  - `Cabecalho(titulo: 'Minhas listas', grande: true)`;
  - lista rolável (`ListView.builder`) de `CartaoLista`, espaçamento 16 nas laterais, 12 entre cartões, espaço no fim para o botão não cobrir o último cartão;
  - `BotaoFlutuante(IconesApp.adicionar, 'Nova lista')` em baixo à direita (16 da borda, 30 do fundo, acima da área do sistema);
  - vazio: texto `apoio` centralizado "Nenhuma lista ainda. Crie a primeira." (o botão continua visível);
  - carregando / erro: como a tela atual.
  - Tocar no cartão → `ListaPage(listaId)`. "Nova lista" → `NovaListaPage`.
- **`NovaListaPage`**:
  - `Cabecalho(titulo: 'Dê um nome para a lista', grande: true, aoVoltar: pop)` (sem a ilustração do design: fica com as ilustrações);
  - `CampoRotulado('Nome da lista', dica: 'Ex.: Compras da semana')` e `CampoData('Data de previsão', dica: 'Sem data')` com 22 entre eles, 28/16 de margem;
  - `BotaoPrincipal('Salvar')` no fim da tela, desabilitado enquanto o nome aparado estiver vazio;
  - salvar com sucesso → volta para o início; falha → fica na tela (sem mensagem nesta etapa, como a tela atual; já está no `todo.md`).
  - Seletor: `showDatePicker` a partir de hoje, até 1 ano à frente, em português.
- **`ListaPage`** (tela atual): recebe `listaId`; troca o `AppBar` por `Cabecalho(titulo: nome da lista, aoVoltar: pop)`; o resto igual. Lista inexistente (`null`) → volta para o início.
- **App:** `home: InicioPage()`; `MaterialApp.title` continua o do flavor; `localizationsDelegates`/`supportedLocales` com `pt_BR`.

Navegação com `Navigator` (push/pop), sem pacote de rotas.

### LGPD

`docs/arquitetura.md`, tabela "Dados tratados hoje": acrescentar "Listas (nome, data prevista) — SQLite local — organizar as compras".

### Testes

- Unitários: `NomeLista`; `Lista` (`totalItens`; `situacao` nos três casos e a precedência "comprado vence data"); `dataCurta` (dia da semana e mês corretos, incluindo um domingo e dezembro).
- Data (banco em memória): criar e observar em ordem de criação inversa; itens só da própria lista; data prevista volta igual (sem mudar de dia); abrir banco v1 recria vazio.
- ViewModels com repositório falso: `criar` válido/inválido/falha; `ListaViewModel` por lista.
- Componentes: `CartaoLista` (textos, toque, semântica de botão) e `CampoData` (mostra dica sem valor, texto com valor, toque, semântica).
- E2E (`integration_test/`): criar lista "E2E" → cartão aparece no início → abrir → adicionar, marcar e remover item (o teste atual adaptado) → voltar e ver "0 itens" / "Sem data".

### Documentação

- `docs/arquitetura.md`: LGPD (acima).
- `docs/todo.md`: concluída, miniaturas de categoria, quantidade, carregar mais, editar/apagar lista, limpar data — como próximas etapas; migração do drift atualizada para a versão 2.

## Deixado para o construtor

- Formato de armazenamento da data prevista (desde que sem fuso).
- Nomes dos arquivos de tela/ViewModel além dos citados.
- Detalhes internos dos widgets, desde que medidas, textos e parâmetros acima valham.
