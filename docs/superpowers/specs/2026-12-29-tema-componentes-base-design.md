# Tema, fontes, ícones e componentes base — design

Data: 2026-12-29
Fonte do visual: canvas "Telas do app Lista de Mercado" (claude.ai/artifact/GyRN7A6k5rApXX5BMmk6e5), página "Fontes e ícones" › quadro "Padrão do app", e as telas da página "Telas".

## Intenção

Preparar a base visual do app antes de construir as telas novas: as telas futuras passam a ser montagem de peças prontas, e o visual (cores, textos, ícones) fica definido num lugar só, com os mesmos nomes do design.

## Objetivos

- Fontes Gabarito (títulos) e Figtree (resto) embutidas no app.
- Ícones Lucide, 24px, traço 2,5, acessados por nomes do app.
- Valores visuais em `lib/ui/tema/` com os nomes do design.
- `ThemeData` do app montado a partir desses valores, substituindo o tema verde atual: a tela atual ganha o visual novo sem mudar o que faz.
- Componentes genéricos em `lib/ui/components/`, cada um com teste de widget.

## Fora do escopo (não-objetivos)

- Peças específicas de uma tela: cartão de lista, quadradinho de categoria, cartão de produto, linha do carrinho, rodapé com total, campo de data. Entram junto com a tela que as usa.
- Ilustrações de produtos e categorias (maçã, pão…): são desenhos próprios, não ícones Lucide.
- Modo escuro.
- Mudar o comportamento ou o layout da tela atual (`ListaPage`).

## O que faria isto falhar mesmo funcionando

- Fontes baixadas da internet em tempo de execução (rede + terceiro; LGPD).
- Cores, tamanhos ou ícones escritos soltos nos componentes ou views, em vez de vir de `lib/ui/tema/`.
- O pacote de ícones importado fora de `lib/ui/tema/`.
- Componentes que conhecem features ou leem providers.

## Restrições

- Regras de `docs/arquitetura.md`: componentes recebem tudo por parâmetro, um por arquivo, teste isolado; checklist de pacotes antes de `flutter pub add`.
- Flutter 3.50.4; imports de widgets via `package:material_ui/material_ui.dart`, como os vizinhos.
- Acessibilidade do design: alvos de toque ≥ 44px, botão só de ícone com rótulo acessível.

## Caminhos considerados

| Caminho | Troca | Decisão |
|---|---|---|
| A. Tema do Material como fonte (`ColorScheme`, `TextTheme`, componentes leem `Theme.of`) | Idiomático e herdado pelos widgets do Material; mas os nomes (`primary`, `titleLarge`) não batem com o design e amarelo/verde não têm vaga óbvia | Não |
| **B. Valores próprios com os nomes do design; `ThemeData` montado a partir deles** | Nomes iguais ao canvas, simples; modo escuro exigiria refazer (não pedido) | **Escolhido pelo usuário** |
| C. Só estilizar o Material, mínimo de componentes próprios | Menos código; mas cabeçalho, botão flutuante, título de seção e controle de quantidade não existem no Material — fica metade em cada estilo | Não |

## Decisões

### Fontes

- Arquivos TTF **estáticos**, um por peso, em `assets/fonts/gabarito/` e `assets/fonts/figtree/`, com o `OFL.txt` de cada família junto. Declarados em `pubspec.yaml` (`flutter: fonts:`) com `weight`.
- Pesos: Gabarito 700 e 800; Figtree 400, 500, 600 e 700.
- Sem pacote (`google_fonts` descartado: busca no Google em tempo de execução).
- Origem: download oficial do Google Fonts (pasta `static/` do zip) ou repositório `google/fonts`. *Chamada do construtor:* se só houver o arquivo variável, gerar os estáticos ou usar o variável com `FontVariation('wght', …)` — desde que o peso apareça correto.

### Ícones

- Pacote `lucide_icons_flutter` (4.0.5, publicado em 2026-11-27, OSV `{}` em 2026-12-29). Antes de adicionar, completar o checklist (publisher, pontuação) e registrar na mensagem do commit.
- Espessura **500** (classe `LucideIcons500`), que deve equivaler ao traço 2,5. **Confirmar** na implementação comparando com o SVG do design; se não bater, usar a espessura que bate.
- Chamar `LucideIcons.forceCompileTimeTreeShaking()` no início, conforme o README do pacote (em `bootstrap`, `lib/app/app.dart`).
- Só `lib/ui/tema/icones_app.dart` importa o pacote. Um teste em `test/arquitetura/camadas_test.dart` garante isso.

### Valores do tema (`lib/ui/tema/`)

`cores_app.dart` — `abstract final class CoresApp`:

| Nome | Valor | Uso no design |
|---|---|---|
| `cabecalho` | `#FFD23F` | fundo do cabeçalho, preenchimento da barra de progresso |
| `acao` | `#C92A17` | botões principais, +/−, selo, cabeçalho do carrinho |
| `acaoEscura` | `#8F1A0B` | trilho da barra de progresso |
| `texto` | `#231A16` | texto, botão flutuante escuro |
| `textoApoio` | `#6B5F58` | textos de apoio e avisos |
| `sucesso` | `#1C7C3C` | checkbox marcado, concluir lista |
| `bordaCampo` | `#8A7D75` | borda dos campos |
| `divisor` | `#E6DFD8` | linhas do título de seção |
| `divisorClaro` | `#EFE9E3` | linhas entre áreas |
| `fundo` | `#FFFFFF` | fundo das telas e da busca |
| `sombra` | `#231A16` a 32% | sombra do botão flutuante |

`textos_app.dart` — `abstract final class TextosApp`, um `TextStyle` por estilo do quadro "Padrão do app" (sem cor; a cor vem do contexto):

| Nome | Fonte | Peso | Tamanho | Altura de linha |
|---|---|---|---|---|
| `tituloGrande` | Gabarito | 800 | 36 | 1,05 |
| `titulo` | Gabarito | 800 | 28 | 1,1 |
| `subtitulo` | Gabarito | 700 | 20 | 1,15 |
| `corpo` | Figtree | 500 | 18 | 1,35 |
| `botao` | Figtree | 700 | 18 | 1 |
| `apoio` | Figtree | 500 | 16 | 1,35 |
| `legenda` | Figtree | 600 | 14 | 1,2 |

`icones_app.dart` — `abstract final class IconesApp`, `IconData` com nome do uso, e `tamanho = 24`:

| Nome | Lucide |
|---|---|
| `adicionar` | plus |
| `diminuir` | minus |
| `editar` | pencil |
| `compras` | shopping-cart |
| `buscar` | search |
| `avancar` | arrow-right |
| `voltar` | chevron-left |
| `concluir` | check |
| `comprarNovamente` | rotate-cw |

`tema_app.dart` — função `ThemeData temaApp()` que monta o tema do Material a partir dos valores acima: fundo `fundo`; família padrão Figtree; `ColorScheme` com `primary = acao`, `onPrimary` branco, `surface = fundo`, `onSurface = texto`; `TextTheme` com os estilos acima (*mapeamento exato: chamada do construtor*); checkbox marcado em `sucesso`; campos (`InputDecorationTheme`) com borda 2px `bordaCampo`, raio 16; `IconTheme` com tamanho 24. `ListaMercadoApp` passa a usar `temaApp()` no lugar de `ThemeData(colorSchemeSeed: Colors.green)`.

### Componentes (`lib/ui/components/`)

Todos recebem textos, ícones e callbacks por parâmetro e tiram cores/estilos de `lib/ui/tema/`. Medidas vêm das telas do canvas.

1. **`BotaoIcone`** — área 44×44, ícone 24. Parâmetros: `icone`, `rotulo` (obrigatório, acessível/tooltip), `aoTocar`, `cor` (padrão `texto`).
2. **`Cabecalho`** — faixa colorida no topo, respeitando a área do sistema (`SafeArea`; os 52–56px do canvas são a barra de status simulada). Parâmetros: `titulo`, `grande` (usa `tituloGrande` em vez de `titulo`), `subtitulo` opcional (`apoio`), `aoVoltar` opcional (mostra `BotaoIcone` com `IconesApp.voltar`), `rodape` opcional (widget abaixo, ex.: busca ou progresso), `fundo` (padrão `cabecalho`) e `corTexto` (padrão `texto`; no carrinho: `acao` + branco). Espaçamento 16 nas laterais, 12 entre título e rodapé.
3. **`BotaoPrincipal`** — largura total, altura 58, raio 29, fundo `acao`, texto branco `botao`. `aoTocar` nulo = desabilitado, com opacidade 0,45.
4. **`BotaoFlutuante`** — pílula altura 62, raio 31, ícone + rótulo (`botao`), espaçamento interno 18 à esquerda / 24 à direita, 10 entre ícone e texto, sombra `0 8 20` em `sombra`. Parâmetros: `icone`, `rotulo`, `aoTocar`, `fundo` (padrão `acao`; o design também usa `texto` e `sucesso`). Posicionar na tela fica com a view.
5. **`CampoBusca`** — altura 52, raio 16, fundo `fundo`, ícone `buscar` à esquerda, texto `corpo`. Parâmetros: `dica` (também rótulo acessível), `aoMudar`.
6. **`CampoRotulado`** — rótulo acima (`apoio`), 8 de espaço, campo altura 56, borda 2px `bordaCampo`, raio 16, texto `corpo`. Parâmetros: `rotulo`, `dica` opcional, `aoMudar`, `controller` opcional.
7. **`TituloSecao`** — texto `subtitulo` centralizado entre duas linhas de 2px em `divisor`, 12 de espaço. Parâmetro: `texto`.
8. **`ControleQuantidade`** — botão − , texto, botão + (botões 40×44, ícones em `acao`). Parâmetros: `texto` (já formatado pela view, ex.: `qtd: 2` ou `2`), `aoDiminuir`, `aoAumentar`, `rotuloDiminuir`, `rotuloAumentar` (acessíveis), `estilo` opcional (padrão `apoio`).
9. **`SeloContador`** — mínimo 28×28, raio 14, fundo `acao`, texto branco `legenda`, 6 de espaço lateral. Parâmetro: `texto`.
10. **`BarraProgresso`** — altura 10, raio 5, trilho `acaoEscura`, preenchimento `cabecalho`. Parâmetro: `valor` (0 a 1, limitado nesse intervalo), cores opcionais.

### Tela atual

- `ListaPage` passa `IconesApp.adicionar` em vez de `Icons.add`. Nada mais muda nela; `CampoComAcao` e `ItemMarcavel` herdam o visual pelo tema.
- O E2E atual (`integration_test/lista_e2e_test.dart`) continua valendo sem alteração.

### Testes

- Um teste de widget por componente em `test/ui/components/`, cobrindo comportamento: callbacks, partes opcionais aparecendo ou não, desabilitado, rótulos acessíveis. Não testar valores de cor/tamanho um a um.
- `BarraProgresso`: valor fora de 0–1 é limitado (regra mora nela, testada nela).
- `test/arquitetura/camadas_test.dart`: novo teste — `package:lucide_icons_flutter` só aparece em `lib/ui/tema/icones_app.dart`.
- `make format analyze test` e `make e2e` passando.

### Documentação

- `docs/arquitetura.md`: `lib/ui/tema/` na árvore e na tabela de camadas (importável por `view` e `ui/components`; não importa features), e a regra "cores, textos e ícones só via `lib/ui/tema/`".
- `CLAUDE.md`: uma linha no resumo apontando para `lib/ui/tema/`.
- `docs/todo.md`: peças específicas das telas e ilustrações de produtos/categorias ficam para quando cada tela for feita.

## Deixado para o construtor

- Origem exata e geração dos arquivos de fonte estáticos.
- Confirmação da espessura Lucide que equivale ao traço 2,5.
- Mapeamento exato dos estilos no `TextTheme` do Material.
- Detalhes internos dos widgets (quais widgets do Flutter usar), desde que as medidas e parâmetros acima valham.
