// Gera o catálogo do app a partir de prototipo.mjs (cópia do protótipo):
//   assets/ilustracoes/<produto>.svg e categoria-<categoria>.svg
//   lib/features/lista/domain/catalogo_gerado.dart
//   lib/features/lista/view/aparencia_catalogo_gerado.dart
//   docs/ilustracoes-pendentes.md (produtos que usam o desenho da categoria)
// Uso: make catalogo (roda este script e formata os .dart gerados).
import { existsSync, mkdirSync, readFileSync, readdirSync, rmSync, writeFileSync } from 'node:fs';
import { idCategoria, idProduto as idDoProduto } from './ids.mjs';
import { DADOS, REMOVIDOS } from './prototipo.mjs';
import { cor, svg } from './svg.mjs';

const AVISO = '// Gerado por tool/catalogo/gerar.mjs — não editar.';
const PASTA_SVG = 'assets/ilustracoes';
const DART_CATALOGO = 'lib/features/lista/domain/catalogo_gerado.dart';

// Desenhos dos produtos que entram só com o nome em prototipo.mjs: cada
// lote em desenhos/<lote>.mjs exporta { '<id do produto>': desenho }.
const PASTA_DESENHOS = new URL('./desenhos/', import.meta.url);
const desenhos = {};
for (const arquivo of existsSync(PASTA_DESENHOS) ? readdirSync(PASTA_DESENHOS).sort() : []) {
  if (!arquivo.endsWith('.mjs')) continue;
  const { default: lote } = await import(new URL(arquivo, PASTA_DESENHOS));
  for (const [id, desenho] of Object.entries(lote)) {
    if (id in desenhos) throw new Error(`desenho repetido para ${id} (desenhos/${arquivo})`);
    desenhos[id] = { desenho, arquivo };
  }
}

// Ids já publicados: os do catálogo gerado antes desta execução.
const publicados = existsSync(DART_CATALOGO)
  ? [...readFileSync(DART_CATALOGO, 'utf8').matchAll(/id: '([^']+)'/g)].map((m) => m[1])
  : [];

const texto = (valor) => `'${valor.replace(/\\/g, '\\\\').replace(/'/g, "\\'")}'`;

const ids = new Set();
const unico = (id) => {
  if (ids.has(id)) throw new Error(`id repetido: ${id}`);
  ids.add(id);
  return id;
};

// Confere os ids antes de escrever qualquer arquivo.
{
  const novos = new Set();
  const semDesenho = new Set();
  for (const [nome, , , produtos] of DADOS) {
    const id = idCategoria(nome);
    novos.add(id);
    for (const [nomeProduto, desenhoProduto] of produtos) {
      const idProduto = idDoProduto(id, nomeProduto);
      novos.add(idProduto);
      if (!desenhoProduto) semDesenho.add(idProduto);
    }
  }
  // um lote só desenha produto que está no catálogo e sem desenho próprio
  const fora = Object.entries(desenhos).filter(([id]) => !semDesenho.has(id));
  if (fora.length > 0) {
    throw new Error(
      `desenhos/ tem ids fora do catálogo ou que já têm desenho em prototipo.mjs: ${fora
        .map(([id, d]) => `${id} (${d.arquivo})`)
        .join(', ')}`,
    );
  }
  const sumidos = publicados.filter((id) => !novos.has(id) && !REMOVIDOS.includes(id));
  if (sumidos.length > 0) {
    throw new Error(
      `ids já publicados sumiram: ${sumidos.join(', ')}. ` +
        'Itens gravados com eles deixariam de aparecer nas listas. Para renomear, ' +
        'ponha o id antigo em RENOMEADOS; para remover de propósito, em REMOVIDOS ' +
        '(tool/catalogo/prototipo.mjs).',
    );
  }
}

mkdirSync(PASTA_SVG, { recursive: true });
for (const arquivo of readdirSync(PASTA_SVG)) {
  if (arquivo.endsWith('.svg')) rmSync(`${PASTA_SVG}/${arquivo}`);
}

const pendentes = [];
const categorias = DADOS.map(([nome, corHex, desenho, produtos]) => {
  const id = unico(idCategoria(nome));
  writeFileSync(`${PASTA_SVG}/categoria-${id}.svg`, svg(desenho));
  return {
    id,
    nome,
    cor: cor(corHex).cor,
    produtos: produtos.map(([nomeProduto, desenhoProduto]) => {
      const idProduto = unico(idDoProduto(id, nomeProduto));
      const proprio = desenhoProduto ?? desenhos[idProduto]?.desenho;
      if (!proprio) pendentes.push({ categoria: nome, produto: nomeProduto, id: idProduto });
      writeFileSync(`${PASTA_SVG}/${idProduto}.svg`, svg(proprio ?? desenho));
      return { id: idProduto, nome: nomeProduto };
    }),
  };
});

const catalogo = [
  AVISO,
  "import 'package:lista_mercado/features/lista/domain/catalogo.dart';",
  '',
  '/// Catálogo do app, na ordem do design.',
  'const catalogoPadrao = Catalogo([',
  ...categorias.map((c) =>
    [
      `  Categoria(id: ${texto(c.id)}, nome: ${texto(c.nome)}, produtos: [`,
      ...c.produtos.map(
        (p) =>
          `    Produto(id: ${texto(p.id)}, nome: ${texto(p.nome)}, categoriaId: ${texto(c.id)}),`,
      ),
      '  ]),',
    ].join('\n'),
  ),
  ']);',
  '',
].join('\n');
writeFileSync(DART_CATALOGO, catalogo);

const aparencia = [
  AVISO,
  "import 'package:lista_mercado/ui/tema/cores_app.dart';",
  "import 'package:material_ui/material_ui.dart';",
  '',
  'const _cores = <String, Color>{',
  ...categorias.map(
    (c) => `  ${texto(c.id)}: Color(0xFF${c.cor.slice(1).toUpperCase()}),`,
  ),
  '};',
  '',
  '/// Cor de fundo dos quadros da categoria e de seus produtos.',
  'Color corDaCategoria(String categoriaId) =>',
  '    _cores[categoriaId] ?? CoresApp.divisorClaro;',
  '',
  '/// Ilustração (asset SVG) do produto.',
  "String ilustracaoDoProduto(String produtoId) => 'assets/ilustracoes/\$produtoId.svg';",
  '',
  '/// Ilustração (asset SVG) da categoria.',
  'String ilustracaoDaCategoria(String categoriaId) =>',
  "    'assets/ilustracoes/categoria-\$categoriaId.svg';",
  '',
].join('\n');
writeFileSync('lib/features/lista/view/aparencia_catalogo_gerado.dart', aparencia);

const tabelaPendentes = [
  '<!-- Gerado por tool/catalogo/gerar.mjs — não editar. -->',
  '# Ilustrações pendentes',
  '',
  'Produtos do catálogo sem desenho próprio: por enquanto mostram o desenho da',
  'categoria. Para criar um, siga `docs/ilustracoes.md` (lotes em',
  '`tool/catalogo/desenhos/`) e rode `make catalogo`.',
  '',
  `Total: ${pendentes.length}`,
  '',
  '| Categoria | Produto | Arquivo |',
  '|---|---|---|',
  ...pendentes.map((p) => `| ${p.categoria} | ${p.produto} | \`${p.id}.svg\` |`),
  '',
].join('\n');
writeFileSync('docs/ilustracoes-pendentes.md', tabelaPendentes);

console.log(
  `${categorias.length} categorias, ${ids.size - categorias.length} produtos, ${ids.size} SVGs, ${pendentes.length} ilustrações pendentes`,
);
