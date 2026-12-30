# Detalhes, no mercado e lista concluída — plano de implementação

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Página de detalhes da lista, tela "No mercado" com marcação e conclusão, tela "Lista concluída!" e cartão concluído no início, com a primeira migração de banco que preserva dados.

**Architecture:** A `Lista` decide concluída/progresso/ordem; o banco v4 ganha `concluida` por um passo gerado pelo `drift_dev make-migrations` (fotos do esquema versionadas); telas novas montam componentes existentes e a nova `LinhaCarrinho`.

**Tech Stack:** Flutter 3.50.4, Riverpod 3, drift + drift_dev (make-migrations), flutter_svg.

**Spec:** `docs/superpowers/specs/2026-12-29-detalhes-mercado-concluida-design.md`

## Global Constraints

- Regras de `docs/arquitetura.md`; domínio Dart puro + `meta`; logs 5Ws sem texto do usuário; cada regra testada onde mora.
- Visual só via `lib/ui/tema/` e `lib/ui/components/`; componentes sem cor literal.
- Sem pacote novo.
- Textos exatos: "Previsão: <data> · n itens", "Sem data · n itens", "Concluída · n itens", "Editar", "Ir às compras", "m de n produtos no carrinho", "Tudo no carrinho", "Concluir lista", "Lista concluída!", "Concluída", "qtd: n".
- **A foto do esquema v3 é tirada antes de qualquer mudança em `app_database.dart`.**
- Antes de cada commit: `make format analyze test` **e só então** `git commit` (no mesmo comando, com `&&`). Commits terminam com `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

## Review Focus

1. **Atualizar o app com listas existentes (v3 → v4)** → listas, itens e marcações iguais; todas abertas. Teste na Task 2.
2. **Concluir com item desmarcado** (estado desatualizado, toque rápido) → recusado, nada gravado. Teste na Task 1 (entidade) e Task 3 (ViewModel lê a lista atual).
3. **Toque duplo em "Concluir lista"** → uma conclusão só, uma navegação. Teste na Task 3.
4. **Reduzir movimento ligado** → "Concluir lista" aparece sem animação. Teste na Task 4.
5. **Lista sem itens** → progresso 0, sem "Concluir lista", sem divisão por zero. Teste na Task 1.

---

### Task 1: Regras de conclusão na `Lista`

**Files:**
- Modify: `lib/features/lista/domain/lista.dart`
- Test: `test/features/lista/domain/lista_test.dart`

**Interfaces:**
- Produces: `Lista(..., bool concluida = false)`; `int get marcados`; `double get progresso`; `bool get tudoNoCarrinho`; `bool get podeConcluir`; `Lista concluir()`; `class ListaNaoPodeSerConcluida implements Exception`; `final class Concluida extends SituacaoLista`; `List<Lista> ordenarParaInicio(List<Lista>)`.

- [ ] **Step 1: Testes que falham** (`lista_test.dart`):
  - `marcados` e `progresso`: 1 de 4 comprados → 1 e 0,25; **Review Focus 5:** sem itens → 0 e 0,0, `tudoNoCarrinho` falso, `podeConcluir` falso.
  - `tudoNoCarrinho` só com todos comprados; `podeConcluir` falso se já concluída.
  - **Review Focus 2:** `concluir()` com um item desmarcado lança `ListaNaoPodeSerConcluida`; com tudo marcado devolve cópia `concluida == true`, itens iguais, original intacta.
  - `situacao` de concluída é `Concluida()` mesmo com data e itens comprados.
  - `ordenarParaInicio([c1, a1, c2, a2])` (c = concluída, a = aberta, nessa ordem de entrada) → `[a1, a2, c1, c2]`.
  - igualdade considera `concluida`.
- [ ] **Step 2: Rodar** `flutter test test/features/lista/domain/lista_test.dart` → FALHA. **Implementar.** Rodar → PASSA.
- [ ] **Step 3:** `make format analyze test && git commit` `feat: regras de conclusão da lista`.

---

### Task 2: Migração v3 → v4 com a ferramenta do drift

**Files:**
- Create: `build.yaml`, `drift_schemas/` (gerado), `lib/features/lista/data/app_database.steps.dart` (gerado), `test/drift/` (gerado + teste com dados)
- Modify: `Makefile` (`migracoes: dart run drift_dev make-migrations`, no `.PHONY`), `app_database.dart`, `lista_repository.dart`, `drift_lista_repository.dart`, `test/support/fake_lista_repository.dart`, `test/features/lista/data/drift_lista_repository_test.dart`, `docs/arquitetura.md`, `docs/todo.md`

**Interfaces:**
- Consumes: `Lista.concluida` (Task 1).
- Produces: `ListaRepository.concluir(int id) → Future<void>`; `FakeListaRepository.concluir` (com `falha` e um `Completer<void>? bloqueioConclusao`).

- [ ] **Step 1: Foto da v3, antes de mudar a tabela.** Criar `build.yaml`:
  ```yaml
  targets:
    $default:
      builders:
        drift_dev:
          options:
            databases:
              app_database: lib/features/lista/data/app_database.dart
            schema_dir: drift_schemas/
            test_dir: test/drift/
  ```
  Acrescentar `make migracoes`; rodar. Conferir `drift_schemas/app_database/drift_schema_v3.json` criado. (Se a ferramenta pedir opções diferentes nesta versão, seguir a mensagem dela e registrar.)
- [ ] **Step 2: Mudar a tabela.** `Listas.concluida` = `boolean().withDefault(const Constant(false))()`; `schemaVersion => 4`. Rodar `make gen` e `make migracoes` → foto v4, `app_database.steps.dart` e testes em `test/drift/`.
- [ ] **Step 3: Migração.** `onUpgrade`: `de < 3` → recriar do zero (como hoje); senão `stepByStep(from3To4: (m, schema) async => m.addColumn(schema.listas, schema.listas.concluida))`.
- [ ] **Step 4: Teste com dados que falha/passa** (no teste gerado de migração, ou ao lado dele em `test/drift/`): banco v3 da foto com uma lista ("Feira", data `2026-12-30`) e dois itens (um comprado) → migrar para v4 → mesma lista, mesmos itens e marcação, `concluida = false`. **Review Focus 1.** Rodar os testes de `test/drift/` → PASSAM. Manter o teste "banco da versão 2 abre vazio" em `drift_lista_repository_test.dart`.
- [ ] **Step 5: Repositório.** Teste que falha em `drift_lista_repository_test.dart`: `concluir(id)` → `observarLista` com `concluida == true`; `observarListas` traz o campo. Implementar `concluir` (drift e fake) e a leitura da coluna. Rodar → PASSA.
- [ ] **Step 6: Docs.** `docs/arquitetura.md`: seção "Banco e migrações" (roteiro: `make migracoes` com o esquema atual → mudar tabela e versão → `make gen` e `make migracoes` → escrever o passo → teste com dados; tudo gerado vai para o git; versões < 3 recriam do zero) e LGPD ("Listas (nome, data prevista, concluída)"). `docs/todo.md`: tirar o item "Estratégia de migração do drift".
- [ ] **Step 7:** `make format analyze test && git commit` `feat: banco v4 com migração que preserva dados (drift make-migrations)`.

---

### Task 3: ViewModels e componentes

**Files:**
- Modify: `lib/features/lista/viewmodel/lista_view_model.dart`, `minhas_listas_view_model.dart`, `lib/ui/tema/cores_app.dart`, `lib/ui/components/cartao_lista.dart`
- Create: `lib/ui/components/linha_carrinho.dart`
- Test: `test/features/lista/viewmodel/lista_view_model_test.dart`, `minhas_listas_view_model_test.dart`, `test/ui/components/linha_carrinho_test.dart`, `cartao_lista_test.dart`

**Interfaces:**
- Consumes: Task 1 e `ListaRepository.concluir` (Task 2).
- Produces: `ListaViewModel.concluir() → Future<bool>`; `CoresApp.concluidaFundo` (`#ECECEC`); `LinhaCarrinho({required String nome, required String quantidade, required bool marcado, required VoidCallback aoAlternar})`; `CartaoLista(..., bool esmaecido = false)`.

- [ ] **Step 1: Testes de ViewModel que falham:**
  - `concluir` com tudo marcado → `true`, fake com `concluida`, log `info` `lista_concluida`.
  - **Review Focus 2:** com um item desmarcado → `false`, nada gravado, log `debug` `conclusao_recusada`.
  - falha do repositório → `false`, log `erro` `falha_ao_concluir_lista`.
  - **Review Focus 3:** com `bloqueioConclusao`, duas chamadas sem `await` → a segunda `false`; uma gravação.
  - `MinhasListasViewModel`: fake com `[aberta antiga, concluída, aberta nova]` → estado com abertas primeiro.
- [ ] **Step 2: Testes de componente que falham:**
  - `LinhaCarrinho`: mostra nome e quantidade; toque em qualquer ponto chama `aoAlternar`; marcado → nome com `TextDecoration.lineThrough` e cor `textoApoio`; `isSemantics(hasCheckedState: true, isChecked: marcado)` no nó achado por `find.bySemanticsLabel(RegExp('Maçã'))`.
  - `CartaoLista(esmaecido: true)`: existe `Opacity` com 0,65.
- [ ] **Step 3: Rodar** → FALHA. **Implementar.** Rodar → PASSA.
- [ ] **Step 4:** `make format analyze test && git commit` `feat: concluir lista no ViewModel, LinhaCarrinho e cartão esmaecido`.

---

### Task 4: Telas, remoções, E2E

**Files:**
- Create: `lib/features/lista/view/detalhes_page.dart`, `no_mercado_page.dart`, `concluida_page.dart`, `assets/imagens/lista-concluida.svg`
- Modify: `inicio_page.dart`, `rotas.dart` (`mercado`), `textos_lista.dart` (+ teste), `nova_lista_page.dart` se preciso, `pubspec.yaml` (`- assets/imagens/`), `integration_test/lista_e2e_test.dart`, `docs/todo.md`
- Delete: `lib/features/lista/view/lista_page.dart`, `lib/ui/components/item_marcavel.dart`, `lib/ui/components/campo_com_acao.dart` e seus testes
- Test: `test/features/lista/view/textos_lista_test.dart`, `test/features/lista/view/no_mercado_page_test.dart`

**Interfaces:**
- Consumes: tudo acima.
- Produces: `DetalhesPage({required int listaId})`, `NoMercadoPage({required int listaId})`, `ConcluidaPage({required String nome})`; `textoSubtitulo(Lista) → String`; `textoProgresso(Lista) → String`.

- [ ] **Step 1: Testes de texto que falham:** `textoSubtitulo` → `'Previsão: qua., 30 de dezembro · 8 itens'`, `'Sem data · 1 item'`, `'Concluída · 8 itens'`; `textoProgresso` → `'3 de 8 produtos no carrinho'` e `'Tudo no carrinho'`. `textoSituacao(Concluida())` → `'Concluída'`. Rodar → FALHA; implementar → PASSA.
- [ ] **Step 2: Teste de tela que falha** (`no_mercado_page_test.dart`, `ProviderScope` com fake, tamanho de celular como em `montagem_paginas_test.dart`): lista com 2 itens, 1 marcado → sem "Concluir lista"; marcar o outro → "Concluir lista" aparece; **Review Focus 4:** com `MediaQueryData(disableAnimations: true)` o botão aparece já na posição final, sem `SlideTransition`/animação em andamento (`tester.hasRunningAnimations` falso logo após o `pump`).
- [ ] **Step 3: Telas** conforme o spec. `DetalhesPage` substitui `ListaPage` (rota `/lista`; dois botões flutuantes num `Row` com `spaceBetween` e 16 de margem). `NoMercadoPage` (rota `/mercado`): ao concluir com sucesso, `pushAndRemoveUntil(ConcluidaPage, (r) => r.isFirst)`. `ConcluidaPage`: `Semantics(liveRegion: true)`, `Timer` de 1,9 s cancelado no `dispose`, ao fim `popUntil(isFirst)`. Copiar a sacola do protótipo (o `<svg>` do quadro "Lista concluída", `viewBox 0 0 64 64`) para `assets/imagens/lista-concluida.svg`. `InicioPage`: concluída → `esmaecido: true`, miniaturas = `[Icon(IconesApp.concluir, color: CoresApp.sucesso)]`.
- [ ] **Step 4: Remover** `ListaPage`, `ItemMarcavel`, `CampoComAcao` e testes; `docs/todo.md`: tirar "Linha do carrinho", "CampoComAcao sem uso" e o "estado Concluída" das próximas etapas da tela inicial; deixar "Comprar novamente" como último projeto.
- [ ] **Step 5: E2E** (`'monta, compra e conclui uma lista'`): Nova lista → Hortifruti → Adicionar Maçã e Banana → voltar → seta → Confirmar → nome → Salvar → abrir o cartão → detalhes com "Previsão"/"Sem data" e "qtd: 1" → Editar → Hortifruti → Aumentar Maçã → voltar → seta → Confirmar → Salvar → de volta nos detalhes com "qtd: 2" → Ir às compras → marcar Maçã e Banana → "Tudo no carrinho" → Concluir lista → "Lista concluída!" → (esperar) início com "Concluída".
- [ ] **Step 6: Verificação final:** `make format analyze test` limpo; `make e2e` com o celular → passa; no aparelho: detalhes, no mercado (cabeçalho vermelho e progresso), concluída e cartão cinza. **Atualizar o app por cima da versão anterior (sem desinstalar)** e conferir que as listas que já existiam continuam lá.
- [ ] **Step 7:** `make format analyze test && git commit` `feat: detalhes, no mercado e lista concluída`.
