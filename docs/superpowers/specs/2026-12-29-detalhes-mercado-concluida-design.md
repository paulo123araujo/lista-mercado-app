# Detalhes, no mercado e lista concluída — design

Data: 2026-12-29
Fonte do visual: canvas "Telas do app Lista de Mercado" (claude.ai/artifact/GyRN7A6k5rApXX5BMmk6e5), quadros "Detalhes da lista", "No mercado", "Tudo marcado", "Lista concluída" e "Detalhes de lista concluída"; o cartão concluído do quadro "Início".
Anteriores: `2026-12-29-tema-componentes-base-design.md`, `2026-12-29-tela-inicial-listas-design.md`, `2026-12-29-montar-lista-catalogo-design.md`.

## Intenção

Fechar o ciclo de uma compra como no protótipo: a lista ganha sua página de **detalhes**, a pessoa vai **às compras** marcando os itens, **conclui** a lista e ela aparece concluída no início. A tela provisória de itens deixa de existir. É também a **primeira migração que preserva dados**, e ela estabelece como o banco muda daqui em diante.

## Objetivos

- Tela de detalhes (só leitura, agrupada por categoria) como página da lista.
- Tela "No mercado": marcar itens, progresso, "Concluir lista" quando tudo está marcado.
- Tela "Lista concluída!" e volta automática ao início.
- Estado "concluída" na lista: cartão cinza com ✓ no início, abertas antes das concluídas.
- Banco v4 com migração que preserva os dados, feita com a ferramenta de migração do drift, que passa a ser o padrão.

## Fora do escopo (não-objetivos)

- "Comprar novamente" (último projeto). Lista concluída fica sem botões nos detalhes até lá.
- Concluir com itens não marcados (decisão do usuário: só com tudo marcado, como no design).
- Reabrir, editar ou marcar uma lista concluída.
- Data/hora da conclusão.

## O que faria isto falhar mesmo funcionando

- Perder ou corromper as listas que já existem no aparelho ao atualizar o app.
- Concluir uma lista com algum item desmarcado (por toque rápido, estado desatualizado etc.).
- Regras (pode concluir, progresso, ordem do início, situação) fora da entidade `Lista`.
- Animação que ignora "reduzir movimento" do sistema.

## Restrições

- Regras de `docs/arquitetura.md` (camadas, logs 5Ws sem texto do usuário, LGPD, componentes, testes no nível da regra).
- Sem pacote novo: `drift_dev` já está no projeto.

## Caminhos considerados (migração)

| Caminho | Troca | Decisão |
|---|---|---|
| A. `onUpgrade` à mão + teste com SQL do banco antigo copiado | Rápido; mas o SQL do teste pode divergir do banco real e cada migração repete o trabalho; não é uma estratégia | Não |
| **B. `drift_dev make-migrations`**: fotos do esquema por versão, passos tipados e testes gerados | Bancos antigos dos testes saem da foto real; cada mudança futura segue o mesmo roteiro. Custo: configuração inicial e tirar a foto da v3 antes de mexer | **Escolhido pelo usuário** |

Também combinado: detalhes + no mercado + concluída num projeto só (a tela provisória some de vez).

## Decisões

### Migração (padrão daqui em diante)

- `build.yaml` com a seção `drift_dev` → `databases: app_database: lib/features/lista/data/app_database.dart`, `schema_dir: drift_schemas/`, `test_dir: test/drift/`.
- `make migracoes` = `dart run drift_dev make-migrations`.
- Ordem obrigatória: **1)** rodar `make migracoes` com o esquema atual (v3) para gravar a foto `drift_schemas/app_database/drift_schema_v3.json`; **2)** mudar a tabela e subir `schemaVersion` para 4; **3)** rodar de novo — gera a foto v4, `app_database.steps.dart` e os testes de migração; **4)** escrever o passo `from3To4` (acrescentar a coluna `concluida`).
- `onUpgrade`: vindo de versão **< 3** continua recriando do zero (dados de teste, sem foto dessas versões); a partir da 3, `stepByStep(...)`.
- Tudo o que a ferramenta gera vai para o git (fotos, `.steps.dart`, testes gerados).
- Teste de migração 3 → 4 **com dados**: listas e itens da v3 continuam iguais e todas as listas ficam `concluida = false`.
- `docs/arquitetura.md` ganha a seção "Banco e migrações" com o roteiro acima; o item de estratégia de migração sai do `todo.md`.

### Domínio (`Lista`)

- `concluida` (bool, padrão `false`).
- `int get marcados`; `double get progresso` (marcados ÷ produtos; 0 sem itens); `bool get tudoNoCarrinho` (tem itens e todos comprados).
- `bool get podeConcluir` = não concluída **e** `tudoNoCarrinho`.
- `Lista concluir()` — cópia concluída; lança `ListaNaoPodeSerConcluida` se `!podeConcluir`.
- `situacao` ganha `Concluida()`, que vem **antes** das outras (concluída vence "no carrinho" e data).
- `List<Lista> ordenarParaInicio(List<Lista>)` (função do domínio): abertas primeiro, depois concluídas; dentro de cada grupo, a ordem recebida (mais recente primeiro).
- Itens de lista concluída continuam marcados (registro da compra).

### Dados e repositório

- `Listas.concluida`: booleano, padrão `false`.
- `ListaRepository.concluir(int id)` grava `concluida = true`. Quem decide se pode é a entidade.

### ViewModels

- `ListaViewModel` ganha `Future<bool> concluir()`: lê a lista atual, chama `lista.concluir()` (recusa com log `debug` `conclusao_recusada` se não pode), grava; logs `lista_concluida` / `falha_ao_concluir_lista`; trava de toque duplo.
- `MinhasListasViewModel` aplica `ordenarParaInicio` ao que o repositório emite.

### Componentes

- **`LinhaCarrinho`** (novo) — `nome`, `quantidade` (texto "qtd: n"), `marcado`, `aoAlternar`. Caixa de marcar 28 px na cor `sucesso`, 14 de espaço, nome `corpo`, quantidade `apoio`; marcado → ambos em `textoApoio` e nome riscado; linha inteira tocável, altura mínima 56. Leitor de tela: um nó com estado marcado/desmarcado e rótulo "nome, qtd: n".
- **`CartaoLista`** ganha `esmaecido` (bool): fundo e borda `CoresApp.concluidaFundo` (`#ECECEC`, token novo), opacidade 0,65.
- **`BotaoFlutuante`** sem mudança; a animação de entrada do "Concluir lista" fica na tela.
- Remover **`ItemMarcavel`** e **`CampoComAcao`** (sem uso após este projeto) e seus testes.

### Telas

- **`DetalhesPage(listaId)`** (substitui `ListaPage`; rota `/lista`):
  - `Cabecalho(titulo: nome, subtitulo: textoSubtitulo(lista), aoVoltar)` — "Previsão: <dataCurta> · n itens" / "Sem data · n itens" / "Concluída · n itens";
  - grupos por categoria (`TituloSecao` + `LinhaItem` com "qtd: n" em `apoio` no fim), espaço no fim para os botões;
  - aberta: "Editar" (escuro, esquerda; abre a montagem como hoje) e "Ir às compras" (`IconesApp.compras`, vermelho, direita) → `NoMercadoPage`; concluída: sem botões;
  - lista inexistente → volta ao início (como hoje).
- **`NoMercadoPage(listaId)`** (rota `/mercado`):
  - `Cabecalho(titulo: nome, fundo: CoresApp.acao, corTexto: CoresApp.textoSobreAcao, aoVoltar, rodape: [BarraProgresso(valor: progresso), 12, texto])` — texto "m de n produtos no carrinho" ou "Tudo no carrinho";
  - grupos por categoria com `LinhaCarrinho`;
  - com `tudoNoCarrinho`: `BotaoFlutuante(IconesApp.concluir, 'Concluir lista', fundo: CoresApp.sucesso)` à direita, entrando de baixo em 0,35 s (sem animação com "reduzir movimento");
  - concluir com sucesso → substitui a pilha por `ConcluidaPage`.
- **`ConcluidaPage(nome)`**: ilustração da sacola (108 px, `assets/imagens/lista-concluida.svg`, copiada literalmente do protótipo; fora de `assets/ilustracoes/`, que o gerador apaga), "Lista concluída!" (`tituloGrande`), nome em `apoio`/`textoApoio`, centralizados; anunciada ao leitor de tela (região viva); após 1,9 s volta ao início; voltar antes disso também vai ao início.
- **`InicioPage`**: cartão de lista concluída com `esmaecido: true`, situação "Concluída" e, no lugar das miniaturas, o ícone `IconesApp.concluir` em `sucesso`.
- `MontagemViewModel.salvar` (edição) volta para `/lista` como hoje.

### LGPD

`docs/arquitetura.md`, "Dados tratados hoje": listas passam a ter também "concluída".

### Testes

- Domínio: `Lista` (`progresso`, `tudoNoCarrinho`, `podeConcluir` — vazia não pode, já concluída não pode —, `concluir` e a exceção, `situacao` com `Concluida` vencendo, `ordenarParaInicio`).
- Migração: testes gerados + teste 3 → 4 com dados preservados; banco v2 continua recriando.
- Data: `concluir` grava; `observarListas` traz `concluida`.
- ViewModels: `concluir` (sucesso, recusa com item desmarcado, falha, toque duplo); ordem do início.
- Componentes: `LinhaCarrinho` (marcado/desmarcado, toque, semântica com estado); `CartaoLista` esmaecido.
- Textos: subtítulo dos detalhes, texto do progresso.
- E2E: montar e salvar → abrir (detalhes com "qtd") → Editar e salvar (volta aos detalhes) → Ir às compras → marcar tudo → "Concluir lista" → "Lista concluída!" → início com cartão "Concluída".

### Documentação

`docs/arquitetura.md` (Banco e migrações; LGPD); `docs/todo.md` (tira migração e "linha do carrinho"; tira `CampoComAcao`; "Comprar novamente" como último projeto).

## Deixado para o construtor

- Detalhes da configuração gerada pelo `make-migrations` (nomes de arquivos gerados), desde que o roteiro e os testes descritos valham.
- Como posicionar os dois botões flutuantes dos detalhes (um `Row` no `floatingActionButton` ou um `Stack`).
- Detalhes internos dos widgets, desde que medidas, textos e parâmetros valham.
