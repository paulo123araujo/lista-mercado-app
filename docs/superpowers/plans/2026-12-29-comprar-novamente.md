# Comprar novamente — plano de implementação

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A partir de uma lista concluída, confirmar nome e data e criar uma lista nova (aberta, desmarcada) com os mesmos produtos e quantidades.

**Architecture:** Terceiro modo (`repetir`) no `MontagemViewModel`, com um `ModoMontagem` no lugar do `editandoListaId`; a tela de nome e data e o `ListaRepository.criar` são reaproveitados.

**Tech Stack:** Flutter 3.50.4, Riverpod 3.

**Spec:** `docs/superpowers/specs/2026-12-29-comprar-novamente-design.md`

## Global Constraints

- Regras de `docs/arquitetura.md`; logs 5Ws sem texto do usuário.
- Textos exatos: "Comprar novamente", "Confirme o nome e a data".
- Sem mudança no banco; sem pacote novo.
- Commit só depois de `make format analyze test` passar (`make format analyze test && git commit ...`). Commits terminam com `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

## Review Focus

1. **Recomprar não apaga o rascunho guardado** de uma "Nova lista" abandonada. Teste na Task 1.
2. **Recomprar não altera a lista concluída** (continua concluída, itens marcados). Teste na Task 1.
3. **Lista nova sai desmarcada e aberta**, mesmo vindo de uma lista toda marcada. Teste na Task 1.
4. **Voltar da tela de nome sem salvar** → detalhes da concluída, nada criado, guardado intacto. Teste na Task 1 (VM) e E2E (Task 2).
5. **Toque duplo em "Salvar"** na recompra → uma lista só (trava existente). Coberto pelo teste atual de toque duplo; conferir que vale no modo `repetir`.

---

### Task 1: Modo `repetir` no MontagemViewModel

**Files:**
- Modify: `lib/features/lista/viewmodel/montagem_view_model.dart`, `lib/features/lista/view/nova_lista_page.dart`, `lib/features/lista/view/categorias_page.dart`
- Test: `test/features/lista/viewmodel/montagem_view_model_test.dart`

**Interfaces:**
- Produces: `sealed class ModoMontagem` com `ModoNova()`, `ModoEditar(int listaId)`, `ModoRepetir()` (igualdade por valor); `EstadoMontagem.modo` (substitui `editandoListaId`); `MontagemViewModel.iniciarRepeticao(Lista)`.

- [ ] **Step 1: Testes que falham:**
  - adaptar os dois usos de `editandoListaId` para `modo` (`ModoNova()` / `ModoEditar(lista.id)`).
  - `'iniciarRepeticao parte dos itens e do nome, sem data'`: lista concluída `{maçã: 6, pão: 12}` com data → `modo == ModoRepetir()`, rascunho igual, `nome == 'Feira'`, `data == null`.
  - **Review Focus 1, 2, 3:** com um rascunho guardado `{maçã: 1}` (iniciarNova + aumentar + sairSemSalvar), lista concluída toda marcada → `iniciarRepeticao` → `salvar('Feira', null)` → `true`; o repositório tem 2 listas; a nova está aberta, itens `{maçã: 6, pão: 12}` todos desmarcados; a concluída continua concluída e marcada; `iniciarNova` traz `{maçã: 1}`; log `lista_recomprada`.
  - **Review Focus 4:** `iniciarRepeticao` + `sairSemSalvar` → nenhuma lista criada; `iniciarNova` traz o guardado.
  - **Review Focus 5:** toque duplo no modo `repetir` → uma lista criada.
- [ ] **Step 2: Rodar** → FALHA. **Implementar** (`salvar`: `ModoEditar` → `editar`; `ModoNova` e `ModoRepetir` → `criar`; só `ModoNova` limpa o guardado; `sairSemSalvar`: só `ModoNova` guarda). Ajustar `nova_lista_page.dart` e `categorias_page.dart` para usar `modo` (título "Editar lista" só em `ModoEditar`; "Confirme o nome e a data" em `ModoEditar` e `ModoRepetir`; salvar em `ModoEditar` volta a `/lista`, nos outros ao início). Rodar → PASSA.
- [ ] **Step 3:** `make format analyze test && git commit` `feat: modo repetir na montagem (comprar novamente)`.

---

### Task 2: Botão nos detalhes, E2E e docs

**Files:**
- Modify: `lib/features/lista/view/detalhes_page.dart`, `integration_test/lista_e2e_test.dart`, `docs/todo.md`

**Interfaces:**
- Consumes: `iniciarRepeticao` (Task 1).

- [ ] **Step 1: Detalhes.** Lista concluída: `BotaoFlutuante(icone: IconesApp.comprarNovamente, rotulo: 'Comprar novamente')` à direita → `iniciarRepeticao(lista)` + push de `NovaListaPage` com rota `Rotas.nome`. (Lista aberta: como hoje.)
- [ ] **Step 2: E2E.** Ao fim do teste atual (início com o cartão "Concluída"): abrir a lista concluída → "Comprar novamente" → conferir "Confirme o nome e a data" e o nome preenchido → **voltar** → de volta aos detalhes (título da lista) → "Comprar novamente" de novo → Salvar → início com dois cartões de `Lista E2E`: um com "Sem data" (aberta, novo, no topo) e um com "Concluída".
- [ ] **Step 3: Docs.** `docs/todo.md`: tirar "Último projeto até o protótipo completo: comprar novamente".
- [ ] **Step 4: Verificação final:** `make format analyze test`; `make e2e` com o celular → passa; no aparelho, conferir o botão nos detalhes da concluída.
- [ ] **Step 5:** `make format analyze test && git commit` `feat: comprar novamente a partir de uma lista concluída`.
