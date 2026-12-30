// Primitivas de desenho das ilustrações (grade 64×64) e embalagens
// prontas. Usadas por prototipo.mjs e pelos lotes em desenhos/.
// Guia de estilo: docs/ilustracoes.md.
const P = (d, f) => ({ d, f, s: 'none', w: 0 });
const S = (d, s, w) => ({ d, f: 'none', s, w });
const E = (x, y, a, b, f) => P(`M${x - a} ${y}a${a} ${b} 0 1 0 ${2 * a} 0a${a} ${b} 0 1 0 ${-2 * a} 0z`, f);
const C = (x, y, r, f) => E(x, y, r, r, f);
const R = (x, y, w, h, r, f) => P(`M${x + r} ${y}h${w - 2 * r}a${r} ${r} 0 0 1 ${r} ${r}v${h - 2 * r}a${r} ${r} 0 0 1 ${-r} ${r}h${2 * r - w}a${r} ${r} 0 0 1 ${-r} ${-r}v${2 * r - h}a${r} ${r} 0 0 1 ${r} ${-r}z`, f);
const SH = 'rgba(35,26,22,0.14)', LZ = 'rgba(255,255,255,0.45)';
const garrafa = (c, t, l) => [P('M27 9h10v8c0 5 8 8 8 17v20a5 5 0 0 1-5 5H24a5 5 0 0 1-5-5V34c0-9 8-12 8-17z', c), R(26, 4, 12, 7, 2, t), R(19, 36, 26, 13, 0, l), P('M37 11v6c0 5 8 8 8 17v20a5 5 0 0 1-5 5h-3z', SH)];
const lata = (c, l) => [R(17, 10, 30, 46, 6, c), R(17, 24, 30, 17, 0, l), E(32, 13, 13, 3.5, '#dfe3e6'), P('M39 11h2a6 6 0 0 1 6 6v33a6 6 0 0 1-6 6h-2z', SH)];
const caixinha = (c, l) => [P('M18 22l5-11h18l5 11v36H18z', c), R(22, 6, 20, 6, 1, l), P('M18 32h28v14H18z', l), P('M38 11h3l5 11v36h-8z', SH)];
const saco = (c, l) => [P('M17 8h30l-2 7 4 38a5 5 0 0 1-5 5H20a5 5 0 0 1-5-5l4-38z', c), S('M19 15h26', SH, 2.5), E(32, 36, 11, 10, l), P('M40 8h7l-2 7 4 38a5 5 0 0 1-5 5h-4z', SH)];
const pote = (c, t, l) => [R(16, 18, 32, 40, 7, c), R(18, 8, 28, 11, 3, t), R(16, 30, 32, 16, 0, l), P('M40 19h2a7 7 0 0 1 6 7v25a7 7 0 0 1-7 7h-1z', SH)];
const caixa = (c, l) => [R(13, 14, 38, 44, 3, c), P('M13 26h38v16H13z', l), P('M43 14h5a3 3 0 0 1 3 3v38a3 3 0 0 1-3 3h-5z', SH)];
const copo = (c, l) => [P('M15 16h34l-5 40a3 3 0 0 1-3 3H23a3 3 0 0 1-3-3z', c), R(12, 10, 40, 7, 3, l), P('M17 30h30l-2 13H19z', l), P('M41 17h8l-5 39a3 3 0 0 1-3 3h-2z', SH)];
const borrifador = (c, t, l) => [P('M22 28h20l4 10v16a5 5 0 0 1-5 5H23a5 5 0 0 1-5-5V38z', c), P('M26 28v-8h-8l-5-6 4-8h22l3 8v14z', t), S('M22 21c0 4-3 5-5 6', t, 3.5), R(18, 40, 28, 12, 0, l), P('M38 28h4l4 10v16a5 5 0 0 1-5 5h-3z', SH)];

export { P, S, E, C, R, SH, LZ, garrafa, lata, caixinha, saco, pote, caixa, copo, borrifador };
