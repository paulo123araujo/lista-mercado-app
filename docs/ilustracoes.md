# Ilustrações do catálogo: guia e processo

Fonte única de como desenhar e entregar as ilustrações dos produtos. Vale para quem desenha, pessoa ou agente. A lista do que falta está em [`ilustracoes-pendentes.md`](ilustracoes-pendentes.md), gerada pelo `make catalogo`.

## Onde fica cada coisa

| Arquivo | Papel |
|---|---|
| `tool/catalogo/primitivas.mjs` | primitivas de desenho e embalagens prontas (`garrafa`, `lata`…) |
| `tool/catalogo/prototipo.mjs` | catálogo (categorias, produtos, cores) e os desenhos do design original |
| `tool/catalogo/desenhos/<lote>.mjs` | **desenhos novos**, um arquivo por lote: `{ '<id do produto>': desenho }` |
| `tool/catalogo/previa.mjs` | folha de prévia de um lote (`make previa LOTE=<lote>`) |
| `tool/catalogo/gerar.mjs` | `make catalogo`: junta tudo e gera os SVGs e o Dart |

Um produto que aparece só com o nome no `prototipo.mjs` (`['Limão']`) ganha o desenho de um lote quando o id dele (`hortifruti-limao`) está no lote. O gerador recusa id de lote que não existe no catálogo ou que já tem desenho próprio, e recusa o mesmo id em dois lotes.

## Primitivas

A grade é **64 × 64** (viewBox `0 0 64 64`), com origem no canto superior esquerdo. O desenho é uma lista de traços, pintados na ordem: o último fica por cima.

| Primitiva | O que desenha |
|---|---|
| `P(d, cor)` | caminho SVG (`d`) preenchido |
| `S(d, cor, largura)` | caminho só com contorno (pontas e cantos arredondados) |
| `E(x, y, rx, ry, cor)` | elipse com centro (x, y) |
| `C(x, y, r, cor)` | círculo |
| `R(x, y, largura, altura, raio, cor)` | retângulo arredondado (`raio` ≤ metade do menor lado) |
| `SH` | cor da sombra (marrom a 14 %) |
| `LZ` | cor do brilho (branco a 45 %) |
| `garrafa`, `lata`, `caixinha`, `saco`, `pote`, `caixa`, `copo`, `borrifador` | embalagens prontas, com as cores por parâmetro |

Use só essas primitivas e cores `'#rrggbb'` (minúsculas), `SH` ou `LZ`. Não use `rgba(...)` próprio, `transparent`, gradiente, texto nem imagem.

## Estilo

Olhe os desenhos de referência do design (`maca`, `pao`, `bife`, `queijo`, `sorvete`, banana, tomate, cenoura…) antes de começar: o novo tem de parecer da mesma família.

1. **Chapado e simples.** Formas cheias, sem contorno preto em volta. De 3 a 8 traços costuma bastar; acima de 12, simplifique.
2. **Silhueta primeiro.** O produto tem de ser reconhecido em 64 px (no app, o quadro tem de 68 a 78 px). A forma geral precisa dizer o que é antes dos detalhes.
3. **Volume:** uma cor base, um tom mais escuro para a parte de trás ou de baixo, e no máximo um detalhe de cor (folha, cabo, casca).
4. **Sombra (`SH`):** à **direita** e **dentro** da silhueta, seguindo a borda direita do objeto. Não pode sair da forma (é o erro mais comum).
5. **Brilho (`LZ`):** uma elipse pequena no alto à esquerda, em frutas, legumes e superfícies lisas. Não use brilho em tecido, papel ou carne.
6. **Ocupação:** o desenho fica entre 4 e 60 nos dois eixos, centralizado, com o peso visual um pouco abaixo do meio (base perto de 56–58). Sem nada colado na borda.
7. **Contornos (`S`):** para veios, costuras e cabos, use larguras de 2 a 3,5. Larguras de 7 a 13 servem para formas tubulares (linguiça, bacon).
8. **Cores:** prefira a paleta do catálogo (abaixo). A cor principal tem de contrastar com o **fundo da categoria** (`prototipo.mjs`, 2º campo da categoria), que é claro: não pinte o produto de uma cor quase igual ao fundo.
9. **Produto natural desenhado como ele é**, sem embalagem: fruta, legume, corte de carne, utensílio. Produtos embalados já usam as embalagens prontas.
10. **Itens parecidos precisam ser distinguíveis** entre si e em relação aos que já existem. Exemplos:
    - **Limão × laranja × tangerina:** cor, tamanho e textura.
    - **Picanha:** capa de gordura em cima.
    - **Costela:** ossos aparentes.
    - **Coxa e sobrecoxa:** formatos diferentes.

    Use o traço característico, não o rótulo.
11. **Nada de marca, logotipo, letra ou número.**

Paleta usada no catálogo (escolha daqui sempre que servir):

`#ffffff #f7ecd9 #f8dda6 #fbe3d8 #ffd23f #ffd75e #f6c945 #f6b92c #e2a24a #d99a17 #f78f1e #d08a3e #c9803a #d3a262 #a87838 #8a4f2c #5b3420 #4b2a1a #d63a26 #c93a34 #c92a17 #e8618c #f9bfd5 #8450ac #6d3a94 #4c9a3f #3f8a35 #6fcf5b #4aa3df #8fc7f0 #a9dbf5 #2f6fb5 #c0c8d0 #dfe5e9 #2f3a44 #30353b`

## Formato de um lote

```js
// tool/catalogo/desenhos/<lote>.mjs
import { P, S, E, C, R, SH, LZ } from '../primitivas.mjs';

export default {
  'hortifruti-limao': [
    E(32, 37, 21, 17, '#7cc04a'),
    P('M44 22c12 6 13 24 0 31 6-9 6-22 0-31z', SH),
    E(24, 31, 4, 5, LZ),
  ],
};
```

- A chave é o **id do produto** (coluna "Arquivo" de `ilustracoes-pendentes.md`, sem o `.svg`).
- Importe de `../primitivas.mjs` só o que usar.
- Um desenho pode ser reaproveitado dentro do lote (`const folha = [...]`), mas cada produto precisa ter aparência própria.

## Processo de um lote

**Quem desenha:**
1. Edita **só** o próprio `tool/catalogo/desenhos/<lote>.mjs`.
2. Roda `make previa LOTE=<lote>` e abre `build/previa/<lote>.png`. A prévia mostra cada desenho em 64 px e em 192 px sobre o fundo da categoria e, no fim, referências do design ("ref").
3. Confere cada desenho pela lista abaixo e corrige até passar.
4. Entrega quando todos os ids do lote estiverem desenhados e conferidos.

Quem desenha **não** roda `make catalogo`, `flutter` nem `git`, e não edita outro arquivo: o gerador apaga e reescreve todos os SVGs, e lotes em paralelo se atropelariam. A prévia pode rodar em paralelo à vontade.

**Lista de conferência** (cada desenho):
- [ ] Dá para reconhecer o produto no quadro de 64 px, sem ler o nome.
- [ ] Não se confunde com outro do lote nem com as referências.
- [ ] A sombra está à direita e dentro da silhueta; o brilho, se houver, no alto à esquerda.
- [ ] O desenho cabe entre 4 e 60, sem tocar a borda, e não está pequeno demais (ocupa a maior parte do quadro).
- [ ] As cores contrastam com o fundo da categoria, e só aparecem `'#rrggbb'`, `SH` e `LZ`.
- [ ] Não há letra, número nem marca.

**Revisor** (depois dos lotes):
1. Abre a prévia de cada lote e confere pela mesma lista. Devolve o que não passar, com o motivo, a quem desenhou.
2. Com os lotes aprovados, roda `make catalogo` e confere `ilustracoes-pendentes.md`, que deve diminuir.
3. Roda `make format analyze test` e faz um commit por lote: `feat: ilustrações de <lote>`.
