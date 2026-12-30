// Folha de prévia de um lote de desenhos (desenhos/<lote>.mjs), para
// conferir o traço antes de gerar o catálogo. Não toca nos arquivos do
// repositório: escreve só em build/previa/ e numa pasta temporária, então
// vários lotes podem rodar ao mesmo tempo.
//
// Uso: node tool/catalogo/previa.mjs <lote>   (ou: make previa LOTE=<lote>)
// Saída: build/previa/<lote>.png — cada desenho em 64 px (tamanho real no
// app, aproximado) e em 192 px, sobre a cor da categoria, com o nome; no
// fim, desenhos já aprovados da mesma categoria como referência ("ref").
// Precisa de rsvg-convert e do ImageMagick (magick).
import { execFileSync } from 'node:child_process';
import { mkdirSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { idCategoria, idProduto } from './ids.mjs';
import { DADOS } from './prototipo.mjs';
import { cor, svg } from './svg.mjs';

const lote = process.argv[2];
if (!lote) {
  console.error('uso: node tool/catalogo/previa.mjs <lote>');
  process.exit(2);
}
const { default: desenhos } = await import(new URL(`./desenhos/${lote}.mjs`, import.meta.url));

// id → produto do catálogo
const produtos = new Map();
for (const [nome, corHex, , lista] of DADOS) {
  const categoria = idCategoria(nome);
  for (const [nomeProduto, desenho] of lista) {
    produtos.set(idProduto(categoria, nomeProduto), {
      nome: nomeProduto,
      categoria,
      fundo: cor(corHex).cor,
      desenho,
    });
  }
}

const desconhecidos = Object.keys(desenhos).filter((id) => !produtos.has(id));
if (desconhecidos.length > 0) {
  console.error(`ids fora do catálogo: ${desconhecidos.join(', ')}`);
  process.exit(1);
}

const temp = mkdtempSync(join(tmpdir(), `previa-${lote}-`));
const quadros = [];
const quadro = (id, desenho, rotulo) => {
  const { fundo } = produtos.get(id);
  const arquivoSvg = join(temp, `${id}.svg`);
  writeFileSync(arquivoSvg, svg(desenho));
  const grande = join(temp, `${id}-192.png`);
  const pequeno = join(temp, `${id}-64.png`);
  execFileSync('rsvg-convert', ['-w', '192', '-h', '192', arquivoSvg, '-o', grande]);
  execFileSync('rsvg-convert', ['-w', '64', '-h', '64', arquivoSvg, '-o', pequeno]);
  const saida = join(temp, `${String(quadros.length).padStart(3, '0')}.png`);
  // cartão com a cor da categoria: 64 px à esquerda, 192 px à direita
  execFileSync('magick', [
    '-size', '300x230', `xc:${fundo}`,
    pequeno, '-geometry', '+10+83', '-composite',
    grande, '-geometry', '+96+8', '-composite',
    '-gravity', 'south', '-background', '#ffffff', '-splice', '0x28',
    '-pointsize', '18', '-fill', '#231a16', '-annotate', '+0+4', rotulo,
    saida,
  ]);
  quadros.push(saida);
};

const categorias = new Set();
for (const [id, desenho] of Object.entries(desenhos)) {
  quadro(id, desenho, produtos.get(id).nome);
  categorias.add(produtos.get(id).categoria);
}
// referência: até 3 desenhos já aprovados de cada categoria do lote
for (const categoria of categorias) {
  const aprovados = [...produtos].filter(
    ([, p]) => p.categoria === categoria && p.desenho,
  );
  for (const [id, p] of aprovados.slice(0, 3)) quadro(id, p.desenho, `ref: ${p.nome}`);
}

mkdirSync('build/previa', { recursive: true });
const destino = `build/previa/${lote}.png`;
execFileSync('magick', [
  'montage', ...quadros, '-tile', '5x', '-geometry', '+6+6', '-background', '#eeeeee', destino,
]);
rmSync(temp, { recursive: true, force: true });
console.log(`${Object.keys(desenhos).length} desenhos → ${destino}`);
