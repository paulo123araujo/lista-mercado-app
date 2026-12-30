# Comprar novamente — design (curto)

Data: 2026-12-29
Fonte do visual: canvas "Telas do app Lista de Mercado", quadros "Detalhes de lista concluída" e "Confirmar nome e data".
Anteriores: `2026-12-29-montar-lista-catalogo-design.md`, `2026-12-29-detalhes-mercado-concluida-design.md`.

## Intenção

Repetir uma compra (ex.: a da semana) sem montar tudo de novo: a partir de uma lista concluída, confirmar nome e data e criar uma lista nova com os mesmos produtos e quantidades. Último pedaço do protótipo.

## Objetivos e regras

- Detalhes de lista concluída: botão "Comprar novamente" (`IconesApp.comprarNovamente`, vermelho, à direita).
- Abre direto a tela de nome e data: título "Confirme o nome e a data", nome da lista original preenchido, data vazia.
- Salvar cria lista **nova, aberta**, com os mesmos produtos e quantidades, **todos desmarcados**; volta ao início (lista nova no topo). A concluída não muda.
- Voltar sem salvar: volta aos detalhes da concluída; nada é criado.
- Não mexe no rascunho guardado de uma "Nova lista" abandonada.

## Fora do escopo

- Ajustar itens antes de recomprar (pode-se "Editar" a lista nova depois).
- Mudança no banco.

## Caminhos considerados

| Caminho | Troca | Decisão |
|---|---|---|
| Reaproveitar o modo "nova" | Salvar apagaria o rascunho guardado de uma "Nova lista" abandonada | Não |
| Reaproveitar o modo "editar" | Alteraria a lista concluída | Não |
| Tela separada | Duplicaria a tela de nome e data | Não |
| **Terceiro modo na montagem ("repetir")** | Um enum no lugar do `editandoListaId` solto; o resto reaproveita | **Aprovado pelo usuário** |

## Decisões

- `EstadoMontagem.modo`: `ModoMontagem` = `nova` | `editar(listaId)` | `repetir` (substitui `editandoListaId`).
- `MontagemViewModel.iniciarRepeticao(Lista)`: rascunho = `Rascunho.daLista(lista)`, nome = nome da lista, data = `null`, modo `repetir`.
- `salvar` em `repetir`: `criar(...)`; não limpa o guardado; log `lista_recomprada`.
- `sairSemSalvar` em `repetir`: descarta (como em `editar`).
- `NovaListaPage`: título "Confirme o nome e a data" em `editar` e `repetir`; salvar em `repetir` volta ao início (`popUntil(isFirst)`); voltar volta aos detalhes (pop normal).
- `DetalhesPage` de lista concluída: o botão acima → `iniciarRepeticao(lista)` + `NovaListaPage` (rota `/nome`).

## Testes

- ViewModel: `iniciarRepeticao` (itens, nome, sem data, modo); salvar cria lista nova aberta com itens desmarcados, sem mexer na concluída nem no guardado; sair descarta e mantém o guardado.
- E2E: após concluir, abrir a concluída → "Comprar novamente" → Salvar → início com a nova aberta ("2 itens", sem data) e a concluída.

## Documentação

`docs/todo.md`: tirar o item "comprar novamente".
