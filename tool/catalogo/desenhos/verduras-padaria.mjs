// Lote verduras-padaria: folhas e ervas do Hortifruti e pães da Padaria.
// Guia de estilo: docs/ilustracoes.md.
import { P, S, E, C, R, SH, LZ } from '../primitivas.mjs';

// --- Geometria das folhas (base → ponta, meia-largura w) ---------------
const n1 = (v) => Math.round(v * 10) / 10;
const pt = (x, y) => `${n1(x)} ${n1(y)}`;

// ponto da borda da folha amendoada no parâmetro t (0 base, 1 ponta),
// lado +1 (direita de quem olha da base) ou -1
const eixo = (bx, by, tx, ty) => {
  const dx = tx - bx, dy = ty - by, l = Math.hypot(dx, dy);
  return { dx, dy, nx: -dy / l, ny: dx / l };
};

// folha lisa amendoada
const folha = (bx, by, tx, ty, w, cor) => {
  const { dx, dy, nx, ny } = eixo(bx, by, tx, ty);
  const k = w * 1.33;
  const c = (t, s) => pt(bx + dx * t + nx * k * s, by + dy * t + ny * k * s);
  return P(`M${pt(bx, by)}C${c(0.2, 1)} ${c(0.8, 1)} ${pt(tx, ty)}C${c(0.8, -1)} ${c(0.2, -1)} ${pt(bx, by)}z`, cor);
};

// metade de um lado da folha amendoada (para a sombra)
const meiaFolha = (bx, by, tx, ty, w, lado, cor) => {
  const { dx, dy, nx, ny } = eixo(bx, by, tx, ty);
  const k = w * 1.33 * lado;
  const c = (t) => pt(bx + dx * t + nx * k, by + dy * t + ny * k);
  return P(`M${pt(bx, by)}C${c(0.2)} ${c(0.8)} ${pt(tx, ty)}z`, cor);
};

// folha com contorno por perfil de largura (serrilhada ou recortada)
const contorno = (bx, by, tx, ty, perfil, passos, cor) => {
  const { dx, dy, nx, ny } = eixo(bx, by, tx, ty);
  const lado = (s) => {
    const pts = [];
    for (let i = 1; i < passos; i += 1) {
      const t = i / passos;
      const w = perfil(t, i) * s;
      pts.push(pt(bx + dx * t + nx * w, by + dy * t + ny * w));
    }
    return pts;
  };
  const dir = lado(1), esq = lado(-1).reverse();
  return P(`M${pt(bx, by)}L${dir.join('L')}L${pt(tx, ty)}L${esq.join('L')}z`, cor);
};

// silhueta amendoada: 0 na base e na ponta, máxima perto de 45 %
const amendoa = (t) => Math.sin(Math.PI * Math.pow(t, 0.85));

// hortelã: amendoada com dentinhos
const serrilhada = (bx, by, tx, ty, w, cor) =>
  contorno(bx, by, tx, ty, (t, i) => w * amendoa(t) * (i % 2 ? 1 : 0.8), 14, cor);

// rúcula: lóbulos laterais estreitos e um lóbulo grande na ponta
const recortada = (bx, by, tx, ty, w, cor) =>
  contorno(bx, by, tx, ty, (t) => {
    if (t < 0.12) return 1;
    if (t > 0.62) return w * Math.sin(Math.PI * ((t - 0.62) / 0.38) ** 0.8);
    const lobo = Math.abs(Math.sin(Math.PI * ((t - 0.12) / 0.5) * 2.5));
    return 1 + w * 0.75 * lobo;
  }, 40, cor);

// --- Hortifruti -----------------------------------------------------------
const couve = [
  folha(30, 56, 14, 14, 12, '#1f5a2e'),
  folha(32, 58, 40, 8, 17, '#2b6e3a'),
  meiaFolha(32, 58, 40, 8, 17, 1, SH),
  S('M32 59C34 44 36 26 40 9', '#8fc77a', 3),
  S('M34 46l-11-8M35 37l-12-10M37 28l-10-10M34 46l12-10M35 37l13-11M37 28l10-10', '#8fc77a', 2),
];

const rucula = [
  S('M32 58L12 20M32 58V16M32 58l20-36', '#7bb85a', 2.5),
  recortada(32, 58, 9, 12, 6, '#3c8a3a'),
  recortada(32, 58, 55, 12, 6, '#2f7a33'),
  recortada(32, 58, 32, 5, 5.5, '#4a9a3f'),
  S('M32 58V12', '#a9d98f', 2),
];

// ramo de agrião: talo com pares de folhinhas redondas e uma maior na ponta
const ramoAgriao = (tx, ty, cor) => {
  const bx = 32, by = 58;
  const { dx, dy, nx, ny } = eixo(bx, by, tx, ty);
  const par = (t, r) => {
    const x = bx + dx * t, y = by + dy * t, o = r + 1.5;
    return [C(n1(x + nx * o), n1(y + ny * o), r, cor), C(n1(x - nx * o), n1(y - ny * o), r, cor)];
  };
  return [...par(0.5, 3.2), ...par(0.7, 3.6), ...par(0.86, 3.4), C(tx, ty, 5, cor)];
};

const agriao = [
  S('M32 58L10 22M32 58L32 9M32 58L54 22', '#7bb85a', 2.5),
  ...ramoAgriao(10, 22, '#2c7a35'),
  ...ramoAgriao(54, 22, '#2c7a35'),
  ...ramoAgriao(32, 9, '#3e8f3c'),
  C(56, 21, 3, SH),
];

const espinafre = [
  S('M32 58L16 32M32 58L32 26M32 58L48 32', '#86c56a', 3),
  folha(18, 36, 7, 10, 10, '#256b3a'),
  folha(46, 36, 57, 10, 10, '#256b3a'),
  meiaFolha(46, 36, 57, 10, 10, 1, SH),
  folha(32, 30, 32, 4, 10, '#2f7d43'),
  meiaFolha(32, 30, 32, 4, 10, 1, SH),
  S('M18 36L9 13M46 36l9-23M32 30V7', '#86c56a', 2),
  E(27, 15, 2, 4, LZ),
];

const cheiroVerde = [
  // cebolinha: tubos compridos
  S('M36 54L38 8M41 54L46 10M45 54L53 14', '#2f7a33', 4.5),
  S('M38 54L42 9', '#4a9a3f', 4.5),
  // salsinha: talos e folhinhas crespas
  S('M30 54L24 26M30 54L16 34M30 54l2-30', '#5a9a3a', 2.5),
  ...[[22, 20, 6], [14, 28, 5.5], [30, 18, 5.5], [18, 36, 5], [26, 28, 5]].map(
    ([x, y, r], i) => C(x, y, r, i % 2 ? '#3f8a35' : '#2c7230'),
  ),
  // amarrado
  R(24, 46, 26, 5, 2.5, '#d63a26'),
  S('M29 51v7M33 51v7M37 51v7M41 51v7M45 51v6', '#9ccf7a', 2.5),
];

const ramo = (cor, desenhaFolha, sombra) => [
  S('M32 58V14', '#5a8a35', 3),
  desenhaFolha(32, 48, 10, 40, 8, cor),
  desenhaFolha(32, 48, 54, 40, 8, cor),
  desenhaFolha(32, 33, 13, 22, 7, cor),
  desenhaFolha(32, 33, 51, 22, 7, cor),
  desenhaFolha(32, 18, 24, 5, 5, cor),
  desenhaFolha(32, 18, 40, 5, 5, cor),
  ...sombra,
];

const manjericao = [
  ...ramo('#2f8a3a', folha, [
    meiaFolha(32, 48, 54, 40, 8, 1, SH),
    meiaFolha(32, 33, 51, 22, 7, 1, SH),
    E(19, 41, 3, 2, LZ), E(21, 25, 2.5, 1.8, LZ),
  ]),
];

const hortela = [
  ...ramo('#5ab14a', serrilhada, []),
  S('M32 48L12 40.5M32 33L15 23M32 48l20-7.5M32 33l17-10', '#3a8a35', 1.8),
];

// --- Padaria --------------------------------------------------------------
const paoDeQueijo = [
  C(19, 31, 12, '#d99a3e'),
  C(45, 31, 12, '#d99a3e'),
  C(32, 40, 17, '#e8b04a'),
  P('M42 26c10 6 10 24-6 30 8-6 10-20 6-30z', SH),
  E(23, 33, 5, 3, '#f6cd6a'), E(13, 27, 3.5, 2, '#eab65a'), E(40, 27, 3.5, 2, '#eab65a'),
  E(36, 34, 2.4, 1.6, '#b97632'), E(27, 46, 2.2, 1.4, '#b97632'), E(40, 46, 2, 1.3, '#b97632'),
];

const paoIntegral = [
  P('M10 30c-6-14 8-18 22-18s28 4 22 18v23a5 5 0 0 1-5 5H15a5 5 0 0 1-5-5z', '#5b3420'),
  P('M15 30c-5-10 5-13 17-13s22 3 17 13v20a3 3 0 0 1-3 3H18a3 3 0 0 1-3-3z', '#a87838'),
  ...[[24, 28], [36, 25], [41, 36], [28, 38], [22, 46], [35, 47], [30, 31], [43, 45]].map(
    ([x, y]) => E(x, y, 1.6, 1.1, '#e2c08a'),
  ),
  E(20, 15.5, 2, 1.2, '#e2c08a'), E(30, 13.5, 2, 1.2, '#e2c08a'), E(40, 14.5, 2, 1.2, '#e2c08a'),
];

const paoDeHamburguer = [
  R(8, 42, 48, 14, 7, '#d08a3e'),
  R(8, 42, 48, 5, 2.5, '#f8dda6'),
  P('M6 40c0-16 12-26 26-26s26 10 26 26a3 3 0 0 1-3 3H9a3 3 0 0 1-3-3z', '#c9803a'),
  P('M10 37c1-12 11-19 22-19s21 7 22 19c-6 2-38 2-44 0z', '#e2a24a'),
  P('M44 20c9 5 14 12 14 20a3 3 0 0 1-3 3h-4c1-9-2-17-7-23z', SH),
  ...[[20, 26], [30, 22], [40, 25], [25, 32], [36, 30], [46, 32], [16, 34]].map(
    ([x, y]) => E(x, y, 1.8, 1.1, '#fbf3e0'),
  ),
];

const paoDeCachorroQuente = [
  R(4, 28, 56, 24, 12, '#c9803a'),
  R(6, 26, 52, 18, 9, '#e2a24a'),
  E(32, 34, 23, 4.5, '#f8dda6'),
  S('M12 34h40', '#d08a3e', 2),
  P('M49 28a10 10 0 0 1 11 10v2a12 12 0 0 1-12 12h-3c7-5 8-17 4-24z', SH),
];

const rosca = [
  C(32, 36, 23, '#c9803a'),
  C(32, 34, 21, '#e2a24a'),
  S('M15 26c4 4 8 2 10-2M39 15c0 5 4 7 8 6M52 37c-4 1-7 5-5 9M30 54c0-4-4-7-8-6', '#c9803a', 2.5),
  P('M14 32c2-12 10-18 18-18s16 6 18 18c-4 2-4-4-8-2s-2 6-6 4-4-6-8-4-2 6-6 4-4-4-8-2z', '#fbf3e0'),
  C(32, 34, 8, '#ffdf9e'),
  P('M46 20c10 8 12 26-2 36 6-10 8-24 2-36z', SH),
];

const sonho = [
  E(32, 38, 26, 19, '#d08a3e'),
  P('M6 38c0-12 12-20 26-20s26 8 26 20c-6 2-46 2-52 0z', '#e6a852'),
  E(32, 39, 24, 4.5, '#ffd23f'),
  P('M48 24c8 4 10 10 10 14 0 8-6 14-14 17 6-6 8-20 4-31z', SH),
  ...[[18, 28], [26, 24], [36, 23], [44, 27], [22, 33], [31, 30], [41, 32], [14, 34], [50, 34], [20, 50], [32, 52], [42, 49]].map(
    ([x, y]) => C(x, y, 1.3, '#ffffff'),
  ),
];

const broaDeMilho = [
  P('M7 50c0-19 11-30 25-30s25 11 25 30a6 6 0 0 1-6 6H13a6 6 0 0 1-6-6z', '#d99a17'),
  P('M11 44c2-14 11-21 21-21s19 7 21 21c-6 3-36 3-42 0z', '#e2a24a'),
  P('M45 25c8 6 12 15 12 25a6 6 0 0 1-6 6h-4c3-11 3-22-2-31z', SH),
  folha(17, 42, 45, 27, 3, '#f8dda6'),
  folha(20, 28, 46, 43, 3, '#f8dda6'),
  E(22, 28, 1.6, 1, '#ffffff'), E(28, 25, 1.4, 0.9, '#f7ecd9'), E(37, 26, 1.6, 1, '#ffffff'),
  E(16, 35, 1.3, 0.9, '#f7ecd9'), E(42, 32, 1.3, 0.9, '#ffffff'), E(31, 22, 1.2, 0.8, '#ffffff'),
];

const salgado = [
  P('M32 5c3 10 22 24 22 37 0 10-10 16-22 16S10 52 10 42C10 29 29 15 32 5z', '#c9803a'),
  P('M40 18c10 9 14 17 14 24 0 10-10 16-22 16 16-6 18-24 8-40z', SH),
  ...[[24, 34], [31, 28], [36, 38], [22, 45], [30, 48], [40, 48], [28, 40], [44, 40], [34, 20]].map(
    ([x, y]) => E(x, y, 1.6, 1.1, '#a8642a'),
  ),
  E(24, 30, 3, 5, '#e2a24a'),
];

const torta = [
  P('M6 38L56 28v24L6 56z', '#d08a3e'),
  P('M6 43L56 33.5v11L6 51z', '#c93a34'),
  P('M6 38L56 28v4L6 41.5z', '#f8dda6'),
  P('M6 38L40 20l16 8z', '#fbf3e0'),
  P('M44 28.8L56 28v24l-12 1.2z', SH),
  C(36, 25, 3.2, '#d63a26'), C(45, 25, 3.2, '#d63a26'), C(26, 30, 3, '#d63a26'),
];

export default {
  'hortifruti-couve': couve,
  'hortifruti-rucula': rucula,
  'hortifruti-agriao': agriao,
  'hortifruti-espinafre': espinafre,
  'hortifruti-cheiro-verde': cheiroVerde,
  'hortifruti-manjericao': manjericao,
  'hortifruti-hortela': hortela,
  'padaria-pao-de-queijo': paoDeQueijo,
  'padaria-pao-integral': paoIntegral,
  'padaria-pao-de-hamburguer': paoDeHamburguer,
  'padaria-pao-de-cachorro-quente': paoDeCachorroQuente,
  'padaria-rosca': rosca,
  'padaria-sonho': sonho,
  'padaria-broa-de-milho': broaDeMilho,
  'padaria-salgado': salgado,
  'padaria-torta': torta,
};
