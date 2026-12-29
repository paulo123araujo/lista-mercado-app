# Tela inicial com as listas — plano de implementação

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Várias listas: tela "Minhas listas", criar lista com nome e data, e a tela de itens passando a ser de uma lista.

**Architecture:** `Lista` (domínio) contém seus `Item`s e decide `totalItens`/`situacao`; o repositório drift persiste listas e itens (schema v2, recriado do zero); `MinhasListasViewModel` e `ListaViewModel` (por lista) orquestram; as views só montam componentes.

**Tech Stack:** Flutter 3.50.4, Riverpod 3, drift, `flutter_localizations` (SDK), flutter_test, integration_test.

**Spec:** `docs/superpowers/specs/2026-12-29-tela-inicial-listas-design.md` (medidas, textos e regras estão lá; o plano não repete).

## Global Constraints

- Regras de `docs/arquitetura.md`: camadas, domínio Dart puro + `meta`, logs 5Ws sem texto do usuário (nunca nome de lista ou item), cada regra testada só onde mora.
- Visual só via `lib/ui/tema/` e `lib/ui/components/`; componentes sem cor literal (teste de arquitetura já existe).
- Sem pacote novo; `flutter_localizations` vem do SDK (`sdk: flutter`).
- Construtores `const new(...)`/`factory(...)` como os vizinhos; imports de widgets via `package:material_ui/material_ui.dart`.
- Textos exatos: "Minhas listas", "Nova lista", "Dê um nome para a lista", "Nome da lista", "Ex.: Compras da semana", "Data de previsão", "Sem data", "Salvar", "Nenhuma lista ainda. Crie a primeira.", "1 item"/"n itens", "m de n no carrinho".
- Antes de cada commit: `make format analyze test`. Commits terminam com `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

## Review Focus

1. **Data sem fuso:** escolher 31/12 e reabrir → continua 31/12 (nem 30, nem 01/01), mesmo com `DateTime` local com hora. Teste na Task 3.
2. **Banco antigo (v1) no aparelho** → app abre com banco vazio, sem exceção. Teste na Task 3.
3. **Nome de lista longo / fonte ampliada** no cartão → quebra de linha, total continua visível, sem overflow. Teste na Task 2.
4. **Isolamento entre listas:** item adicionado na lista A não aparece na B. Teste na Task 3.
5. **Toque duplo em "Salvar"** → cria uma lista só. Teste na Task 4 (`MinhasListasViewModel.criar` ignora chamada enquanto outra está em andamento).

---

## Mapa de arquivos

| Arquivo | Responsabilidade |
|---|---|
| `lib/features/lista/domain/nome_lista.dart` | `NomeLista`, `NomeListaInvalido` |
| `lib/features/lista/domain/lista.dart` | `Lista`, `SituacaoLista` (+ `NoCarrinho`, `ComData`, `SemData`) |
| `lib/features/lista/domain/lista_repository.dart` | interface nova |
| `lib/core/formato/data_curta.dart` | `dataCurta(DateTime)` |
| `lib/ui/components/cartao_lista.dart`, `campo_data.dart` | componentes |
| `lib/features/lista/data/app_database.dart`, `drift_lista_repository.dart` | tabelas v2, repositório |
| `lib/features/lista/viewmodel/minhas_listas_view_model.dart` | início + criar |
| `lib/features/lista/viewmodel/lista_view_model.dart` | itens de uma lista |
| `lib/features/lista/view/inicio_page.dart`, `nova_lista_page.dart`, `lista_page.dart` | telas |
| `lib/features/lista/view/textos_lista.dart` | `textoTotal(int)`, `textoSituacao(SituacaoLista)` (View) |

---

### Task 1: Domínio — NomeLista, Lista e situação; formato de data

**Files:**
- Create: `lib/features/lista/domain/nome_lista.dart`, `lib/features/lista/domain/lista.dart`, `lib/core/formato/data_curta.dart`
- Test: `test/features/lista/domain/nome_lista_test.dart`, `test/features/lista/domain/lista_test.dart`, `test/core/formato/data_curta_test.dart`

**Interfaces:**
- Produces: `NomeLista(String)` (factory; apara; vazio → `NomeListaInvalido`), `.valor`, igualdade por valor — espelho de `NomeItem`.
- Produces: `Lista({required int id, required NomeLista nome, DateTime? dataPrevista, List<Item> itens = const []})` imutável, igualdade por valor (listas comparadas elemento a elemento); `int get totalItens`; `SituacaoLista get situacao`; `Lista removerItem(int itemId)` (cópia sem o item).
- Produces: `sealed class SituacaoLista`; `NoCarrinho(int marcados, int total)`, `ComData(DateTime data)`, `SemData()` — com igualdade por valor.
- Produces: `String dataCurta(DateTime data)`.

- [ ] **Step 1: Testes que falham.**
  - `nome_lista_test.dart`: apara (`'  Feira '` → `'Feira'`); vazio e só espaços lançam `NomeListaInvalido`; igualdade por valor.
  - `lista_test.dart` (helper `item(id, {comprado})`):
    - `totalItens` = 0 sem itens, 3 com três.
    - `situacao`: um comprado de três + data → `NoCarrinho(1, 3)` (comprado vence data); nenhum comprado + data 2026-12-30 → `ComData(DateTime(2026, 12, 30))`; nenhum comprado e sem data → `SemData()`; lista vazia sem data → `SemData()`.
    - `removerItem(2)` → itens sem o id 2; original inalterada.
  - `data_curta_test.dart`: `DateTime(2026, 12, 30)` → `'qua., 30 de dezembro'`; `DateTime(2027, 1, 3)` → `'dom., 3 de janeiro'`; `DateTime(2026, 3, 7, 23, 59)` → `'sáb., 7 de março'` (hora ignorada).

- [ ] **Step 2: Rodar** `flutter test test/features/lista/domain test/core/formato` → FALHA (não existem).

- [ ] **Step 3: Implementar.** `dataPrevista` guardada só como data (`DateTime(a, m, d)`, sem hora). `dataCurta`: tabelas `['dom.', 'seg.', 'ter.', 'qua.', 'qui.', 'sex.', 'sáb.']` (índice `weekday % 7`) e meses por extenso minúsculos.

- [ ] **Step 4: Rodar** → PASSA. `make format analyze test`.

- [ ] **Step 5: Commit** `feat: domínio Lista com situação e formato de data curta`.

---

### Task 2: Componentes CartaoLista e CampoData

**Files:**
- Create: `lib/ui/components/cartao_lista.dart`, `lib/ui/components/campo_data.dart`
- Test: `test/ui/components/cartao_lista_test.dart`, `test/ui/components/campo_data_test.dart`

**Interfaces:**
- Produces: `CartaoLista({required String titulo, required String total, required String situacao, required VoidCallback aoTocar})`.
- Produces: `CampoData({required String rotulo, required String dica, required VoidCallback aoTocar, String? texto})`.

Montagem dos testes como nos vizinhos (`MaterialApp(theme: temaApp())`, `MediaQuery` com `textScaler` quando preciso). Semântica com `ensureSemantics` + `isSemantics` (não `containsSemantics`, obsoleto).

- [ ] **Step 1: Testes que falham.**
  - CartaoLista: mostra `titulo`, `total`, `situacao`; toque chama `aoTocar`; `isSemantics(isButton: true, hasTapAction: true)` no nó achado por `find.bySemanticsLabel(RegExp('Compras da semana'))`; **Review Focus 3:** título de 80 caracteres em 320 px e escala 2 → `takeException()` nulo e `find.text('22 itens')` visível.
  - CampoData: sem `texto` mostra a `dica`; com `texto: 'qua., 30 de dezembro'` mostra o texto e não a dica; mostra o `rotulo`; toque chama `aoTocar`; `isSemantics(isButton: true, hasTapAction: true)` no nó de `find.bySemanticsLabel(RegExp('Data de previsão'))`.

- [ ] **Step 2: Rodar** → FALHA.

- [ ] **Step 3: Implementar** com as medidas do spec. Cartão: `Material` + `InkWell` com `Semantics(button: true)` (como `BotaoPrincipal`), borda via `RoundedRectangleBorder(side: BorderSide(color: CoresApp.texto, width: 2))`, título em `Expanded` (quebra), total sem quebra. CampoData: rótulo `apoio` acima (fora da semântica, como `CampoRotulado`), caixa `minHeight` 56, borda 2 px `bordaCampo` raio 16, texto `corpo` (dica em `textoApoio`), `Semantics(button: true, label: rotulo)`.

- [ ] **Step 4: Rodar** → PASSA. `make format analyze test`.

- [ ] **Step 5: Commit** `feat: componentes CartaoLista e CampoData`.

---

### Task 3: Banco v2, repositório, ViewModels e telas de início e itens

**Files:**
- Modify: `lib/features/lista/domain/lista_repository.dart`, `lib/features/lista/data/app_database.dart` (+ `make gen`), `lib/features/lista/data/drift_lista_repository.dart`, `lib/features/lista/viewmodel/lista_view_model.dart`, `lib/features/lista/view/lista_page.dart`, `lib/app/app.dart`, `test/support/fake_lista_repository.dart`, `test/features/lista/data/drift_lista_repository_test.dart`, `test/features/lista/viewmodel/lista_view_model_test.dart`
- Create: `lib/features/lista/viewmodel/minhas_listas_view_model.dart`, `lib/features/lista/view/inicio_page.dart`, `lib/features/lista/view/textos_lista.dart`, `test/features/lista/viewmodel/minhas_listas_view_model_test.dart`, `test/features/lista/view/textos_lista_test.dart`

**Interfaces:**
- Consumes: `Lista`, `NomeLista`, `SituacaoLista`, `dataCurta` (Task 1); `CartaoLista` (Task 2); `Cabecalho`, `BotaoIcone` (prontos).
- Produces (`ListaRepository`): `Stream<List<Lista>> observarListas()` (mais recente primeiro), `Stream<Lista?> observarLista(int id)`, `Future<Lista> criar(NomeLista nome, DateTime? dataPrevista)`, `Future<Item> adicionarItem(int listaId, NomeItem nome)`, `Future<void> atualizarItem(Item item)`, `Future<void> removerItem(int id)`.
- Produces: `minhasListasViewModelProvider` (`StreamNotifierProvider<MinhasListasViewModel, List<Lista>>`).
- Produces: `listaViewModelProvider` como **family por `int listaId`**, estado `Lista?` (sintaxe de family do Riverpod 3: argumento pelo construtor do notifier). Métodos `adicionar(String)`, `alternarComprado(Item)`, `remover(Item)` com as mesmas regras de hoje; remoção otimista usa `Lista.removerItem`.
- Produces: `InicioPage()`, `ListaPage({required int listaId})`; `textoTotal(int)` e `textoSituacao(SituacaoLista)`.
- Produces (`FakeListaRepository`): listas e itens em memória com os mesmos ganchos de hoje (`falha`, `bloqueioRemocao`), mais `Completer<void>? bloqueioCriacao`.

- [ ] **Step 1: Testes de data que falham** (`drift_lista_repository_test.dart`, reescrito):
  - `criar` devolve lista com id, nome e data; `observarListas` emite a mais recente primeiro (criar A, B → `[B, A]`).
  - **Review Focus 4:** item adicionado na lista A não aparece em `observarLista(b.id)`; `observarListas` traz cada lista com seus itens.
  - `atualizarItem` e `removerItem` persistem (adaptar os testes atuais).
  - `observarLista(id inexistente)` emite `null`.
  - **Review Focus 1:** `criar(nome, DateTime(2026, 12, 31, 23, 30))` → `observarLista` devolve `dataPrevista == DateTime(2026, 12, 31)`.
  - **Review Focus 2:** banco em memória com o schema v1 (`NativeDatabase.memory(setup: (raw) { raw.execute('CREATE TABLE itens (id INTEGER PRIMARY KEY AUTOINCREMENT, nome TEXT NOT NULL, comprado INTEGER NOT NULL DEFAULT 0)'); raw.execute("INSERT INTO itens (nome) VALUES ('velho')"); raw.execute('PRAGMA user_version = 1'); })`) aberto pelo `AppDatabase` → `observarListas().first` é `[]` e `criar` funciona.

- [ ] **Step 2: Rodar** `flutter test test/features/lista/data` → FALHA (compilação).

- [ ] **Step 3: Implementar data.** Tabelas `Listas` (id, nome, `dataPrevista` texto `AAAA-MM-DD` nulo — *ou outro formato sem fuso*) e `Itens` (+ `listaId` referenciando `Listas`). `schemaVersion => 2`; `migration: MigrationStrategy(onUpgrade: (m, de, para) async { for (final t in allTables) { await m.deleteTable(t.actualTableName); } await m.createAll(); })` (apaga também a tabela `itens` antiga). `make gen`. `observarListas`: lê listas por id decrescente e os itens, montando `Lista`s (uma consulta de listas + uma de itens, combinadas; detalhe do construtor). Rodar → PASSA.

- [ ] **Step 4: Testes de ViewModel e textos que falham.**
  - `lista_view_model_test.dart`: adaptar os testes atuais para `listaViewModelProvider(listaId)` com uma lista criada no fake; o estado é a `Lista`; acrescentar `'itens vão para a lista certa'` (duas listas, adicionar na 1 → fake tem o item com `listaId` 1).
  - `minhas_listas_view_model_test.dart`: estado inicial = listas do fake na ordem dele.
  - `textos_lista_test.dart`: `textoTotal(0) == '0 itens'`, `(1) == '1 item'`, `(22) == '22 itens'`; `textoSituacao(NoCarrinho(3, 22)) == '3 de 22 no carrinho'`, `(ComData(DateTime(2026,12,30))) == 'qua., 30 de dezembro'`, `(SemData()) == 'Sem data'`.

- [ ] **Step 5: Rodar** → FALHA.

- [ ] **Step 6: Implementar** `FakeListaRepository`, os dois ViewModels (logs como hoje; `onde` com o nome novo da classe), `textos_lista.dart`, `InicioPage` (cabeçalho, `ListView.builder` de `CartaoLista`, vazio, carregando/erro; toque → `Navigator.push(ListaPage(listaId: l.id))`; ainda sem o botão "Nova lista"), `ListaPage(listaId)` (`Cabecalho(titulo: lista.nome.valor, aoVoltar: pop)`; `null` → `Navigator.pop` após o frame) e `app.dart` (`home: const InicioPage()`; `ListaPage` não recebe mais `titulo`).

- [ ] **Step 7: Rodar** `make format analyze test` → passa (o E2E é ajustado na Task 4).

- [ ] **Step 8: Commit** `feat: várias listas com tela inicial e itens por lista (banco v2)`.

---

### Task 4: Nova lista, E2E e documentação

**Files:**
- Create: `lib/features/lista/view/nova_lista_page.dart`
- Modify: `lib/features/lista/viewmodel/minhas_listas_view_model.dart`, `lib/features/lista/view/inicio_page.dart`, `lib/app/app.dart`, `pubspec.yaml`, `integration_test/lista_e2e_test.dart`, `docs/arquitetura.md`, `docs/todo.md`
- Test: `test/features/lista/viewmodel/minhas_listas_view_model_test.dart`

**Interfaces:**
- Consumes: `CampoRotulado`, `CampoData`, `BotaoPrincipal`, `BotaoFlutuante`, `Cabecalho`, `dataCurta`.
- Produces: `MinhasListasViewModel.criar(String nome, DateTime? dataPrevista) → Future<bool>`; `NovaListaPage()`.

- [ ] **Step 1: Testes que falham** (`minhas_listas_view_model_test.dart`):
  - `'criar com nome válido salva e retorna true'`: `criar('Feira', DateTime(2026, 12, 30))` → `true`; fake tem a lista com nome e data; log `info` `lista_criada`.
  - `'criar com nome vazio retorna false, não salva e não loga o texto'`: `'   '` → `false`; log `debug` `nome_lista_recusado`; nenhum registro contém o texto.
  - `'falha do repositório retorna false e loga erro'`: `repo.falha = StateError('x')` → `false`; log `erro` `falha_ao_criar_lista`.
  - **Review Focus 5:** `'toque duplo cria uma lista só'`: com `repo.bloqueioCriacao` pendente, `criar('Feira', null)` duas vezes sem `await`; completar o bloqueio; segunda chamada retorna `false`; fake tem 1 lista.

- [ ] **Step 2: Rodar** → FALHA.

- [ ] **Step 3: Implementar** `criar` (flag de "criando" no ViewModel; logs como `ListaViewModel.adicionar`).

- [ ] **Step 4: Rodar** → PASSA.

- [ ] **Step 5: Telas.** `NovaListaPage` (stateful só para o texto e a data escolhidos; `Salvar` habilitado quando `texto.trim()` não vazio; `CampoData` abre `showDatePicker(firstDate: hoje, lastDate: hoje + 365 dias)`; sucesso → `Navigator.pop`). `InicioPage` ganha `BotaoFlutuante` → `push(NovaListaPage())`. `pubspec.yaml`: `flutter_localizations: sdk: flutter`; `app.dart`: `locale: Locale('pt', 'BR')`, `supportedLocales: [Locale('pt', 'BR')]`, `localizationsDelegates: GlobalMaterialLocalizations.delegates`.

- [ ] **Step 6: E2E** (`lista_e2e_test.dart`, reescrito; nome `'cria lista, adiciona, marca e remove item'`): início mostra "Minhas listas" → tocar "Nova lista" → digitar "Lista E2E" → "Salvar" → cartão "Lista E2E" com "0 itens" e "Sem data" → abrir → adicionar "Leite E2E", marcar, arrastar para remover (como hoje) → voltar → "0 itens". Nomes únicos por execução não são necessários (o teste verifica pelo texto, que pode repetir entre execuções: usar `find.text(...).first` para o cartão).

- [ ] **Step 7: Docs.** `docs/arquitetura.md` (LGPD, linha de Listas). `docs/todo.md`: migração do drift → "próxima mudança de schema (hoje: versão 2; a v2 recriou o banco do zero)"; próximas etapas da tela inicial (concluída, miniaturas de categoria, quantidade, carregar mais, editar/apagar lista, limpar data, mensagem de falha ao salvar).

- [ ] **Step 8: Verificação final:** `make format analyze test` limpo; `make e2e` com o celular conectado → passa; abrir o app no aparelho e conferir início vazio → criar lista com data → cartão com a data em português.

- [ ] **Step 9: Commit** `feat: criar lista com nome e data, E2E do fluxo de listas`.
