// Gera o catálogo do app a partir de prototipo.mjs (cópia do protótipo):
//   assets/ilustracoes/<produto>.svg e categoria-<categoria>.svg
//   lib/features/lista/domain/catalogo_gerado.dart
//   lib/features/lista/view/aparencia_catalogo_gerado.dart
//   docs/ilustracoes-pendentes.md (produtos que usam o desenho da categoria)
// Uso: make catalogo (roda este script e formata os .dart gerados).
import { existsSync, mkdirSync, readFileSync, readdirSync, rmSync, writeFileSync } from 'node:fs';
import { DADOS, REMOVIDOS, RENOMEADOS } from './prototipo.mjs';

const AVISO = '// Gerado por tool/catalogo/gerar.mjs — não editar.';
const PASTA_SVG = 'assets/ilustracoes';
const DART_CATALOGO = 'lib/features/lista/domain/catalogo_gerado.dart';

// Ids já publicados: os do catálogo gerado antes desta execução.
const publicados = existsSync(DART_CATALOGO)
  ? [...readFileSync(DART_CATALOGO, 'utf8').matchAll(/id: '([^']+)'/g)].map((m) => m[1])
  : [];

const slug = (texto) =>
  texto
    .normalize('NFD')
    .replace(/[̀-ͯ]/g, '')
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-|-$/g, '');

// rgba(r,g,b,a) vira #rrggbb + opacidade; transparent vira none.
const cor = (valor) => {
  if (!valor || valor === 'none' || valor === 'transparent') {
    return { cor: 'none', opacidade: null };
  }
  const rgba = valor.match(/^rgba\((\d+),\s*(\d+),\s*(\d+),\s*([\d.]+)\)$/);
  if (rgba) {
    const hex = rgba
      .slice(1, 4)
      .map((n) => Number(n).toString(16).padStart(2, '0'))
      .join('');
    return { cor: `#${hex}`, opacidade: rgba[4] };
  }
  if (!/^#[0-9a-fA-F]{6}$/.test(valor)) throw new Error(`cor desconhecida: ${valor}`);
  return { cor: valor.toLowerCase(), opacidade: null };
};

const svg = (desenho) => {
  const traços = desenho.map(({ d, f, s, w }) => {
    const preenchimento = cor(f);
    const atributos = [`d="${d}"`, `fill="${preenchimento.cor}"`];
    if (preenchimento.opacidade) atributos.push(`fill-opacity="${preenchimento.opacidade}"`);
    if (w > 0) {
      const contorno = cor(s);
      atributos.push(`stroke="${contorno.cor}"`, `stroke-width="${w}"`);
      if (contorno.opacidade) atributos.push(`stroke-opacity="${contorno.opacidade}"`);
    }
    atributos.push('stroke-linecap="round"', 'stroke-linejoin="round"');
    return `  <path ${atributos.join(' ')}/>`;
  });
  return [
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64">',
    ...traços,
    '</svg>',
    '',
  ].join('\n');
};

const texto = (valor) => `'${valor.replace(/\\/g, '\\\\').replace(/'/g, "\\'")}'`;

const ids = new Set();
const comoPublicado = (id) => RENOMEADOS[id] ?? id;
const unico = (id) => {
  if (ids.has(id)) throw new Error(`id repetido: ${id}`);
  ids.add(id);
  return id;
};

// Confere os ids antes de escrever qualquer arquivo.
{
  const novos = new Set();
  for (const [nome, , , produtos] of DADOS) {
    const id = comoPublicado(slug(nome));
    novos.add(id);
    for (const [nomeProduto] of produtos) novos.add(comoPublicado(`${id}-${slug(nomeProduto)}`));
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
  const id = unico(comoPublicado(slug(nome)));
  writeFileSync(`${PASTA_SVG}/categoria-${id}.svg`, svg(desenho));
  return {
    id,
    nome,
    cor: cor(corHex).cor,
    produtos: produtos.map(([nomeProduto, desenhoProduto]) => {
      const idProduto = unico(comoPublicado(`${id}-${slug(nomeProduto)}`));
      if (!desenhoProduto) pendentes.push({ categoria: nome, produto: nomeProduto, id: idProduto });
      writeFileSync(`${PASTA_SVG}/${idProduto}.svg`, svg(desenhoProduto ?? desenho));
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
  'categoria. Para criar um, desenhe em `tool/catalogo/prototipo.mjs` (troque',
  "`['Nome']` por `['Nome', desenho]`) e rode `make catalogo`.",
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
