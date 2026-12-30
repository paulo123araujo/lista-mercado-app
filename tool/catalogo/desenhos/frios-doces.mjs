// Lote frios-doces: queijos, frios, chocolate, pirulito e picolé.
// Guia de estilo: docs/ilustracoes.md.
import { P, S, E, C, R, SH, LZ } from '../primitivas.mjs';

// fatia quadrada de queijo prato vista de cima, com espessura
const fatiaPrato = (x, y) => [
  P(`M${x - 24} ${y}v4l24 12 24-12v-4l-24 12z`, '#d99a17'),
  P(`M${x - 24} ${y}l24-12 24 12-24 12z`, '#ffd23f'),
];

// fatia oval de peito de peru, com borda
const fatiaPeru = (x, y) => [E(x, y, 17, 12, '#d3a262'), E(x - 1, y - 1, 15, 10, '#fbe3d8')];

export default {
  'frios-e-laticinios-mucarela': [
    R(22, 8, 38, 32, 14, '#e2d3b0'),
    E(50, 24, 9, 15, '#fbf5ea'),
    C(25, 40, 19, '#e2d3b0'),
    C(24, 39, 17.5, '#fbf5ea'),
    P('M31 23c8 3 12 10 12 17 0 10-8 18-18 18 8-4 12-11 12-19 0-7-2-12-6-16z', SH),
    E(16, 31, 3.5, 5, LZ),
  ],
  'frios-e-laticinios-queijo-prato': [
    ...fatiaPrato(30, 42),
    ...fatiaPrato(34, 36),
    ...fatiaPrato(30, 30),
    ...fatiaPrato(33, 24),
  ],
  'frios-e-laticinios-queijo-minas': [
    P('M8 30v18c0 6 11 10 24 10s24-4 24-10V30z', '#f7ecd9'),
    S('M14 37v14M22 39v16M32 40v17M42 39v16M50 37v14', '#e2d3b0', 2.5),
    P('M46 37c6-2 10-4 10-7v18c0 4-4 7-10 8z', SH),
    E(32, 30, 24, 9, '#ffffff'),
    E(32, 30, 18, 6, '#fbf5ea'),
  ],
  'frios-e-laticinios-parmesao': [
    P('M8 52L46 10c6 12 10 26 10 42z', '#f6b92c'),
    P('M46 10c6 12 10 26 10 42h-6c0-15-2-28-4-42z', '#a87838'),
    P('M8 52h48v5H8z', '#a87838'),
    S('M24 44l3-2M34 36l2 2M30 48l3 1M40 26l1 3M42 44l2-2', '#d99a17', 2.5),
    P('M50 52c0-15-2-28-4-42 6 12 10 26 10 42v5h-6z', SH),
  ],
  'frios-e-laticinios-ricota': [
    P('M7 56c0-24 11-38 25-38s25 14 25 38z', '#ffffff'),
    E(26, 26, 2, 1.4, '#e6dcc6'), E(32, 26, 2, 1.4, '#e6dcc6'), E(38, 26, 2, 1.4, '#e6dcc6'),
    E(20, 33, 2, 1.4, '#e6dcc6'), E(26, 33, 2, 1.4, '#e6dcc6'), E(32, 33, 2, 1.4, '#e6dcc6'), E(38, 33, 2, 1.4, '#e6dcc6'), E(44, 33, 2, 1.4, '#e6dcc6'),
    E(15, 40, 2, 1.4, '#e6dcc6'), E(21, 40, 2, 1.4, '#e6dcc6'), E(27, 40, 2, 1.4, '#e6dcc6'), E(33, 40, 2, 1.4, '#e6dcc6'), E(39, 40, 2, 1.4, '#e6dcc6'), E(45, 40, 2, 1.4, '#e6dcc6'), E(51, 40, 2, 1.4, '#e6dcc6'),
    E(18, 47, 2, 1.4, '#e6dcc6'), E(24, 47, 2, 1.4, '#e6dcc6'), E(30, 47, 2, 1.4, '#e6dcc6'), E(36, 47, 2, 1.4, '#e6dcc6'), E(42, 47, 2, 1.4, '#e6dcc6'), E(48, 47, 2, 1.4, '#e6dcc6'),
    P('M40 20c10 6 16 18 17 36h-8c0-15-3-27-9-36z', SH),
  ],
  'frios-e-laticinios-peito-de-peru': [
    ...fatiaPeru(42, 26),
    ...fatiaPeru(32, 36),
    ...fatiaPeru(22, 46),
    P('M34 43c3-3 4-7 4-10 0 6-4 12-12 15 3 0 6-2 8-5z', SH),
  ],
  'frios-e-laticinios-mortadela': [
    C(32, 34, 26, '#c93a34'),
    C(32, 34, 24, '#f6a8b8'),
    E(22, 26, 3, 2, '#ffffff'), E(38, 22, 2.5, 2, '#ffffff'), E(44, 34, 3, 2.2, '#ffffff'),
    E(28, 38, 2.5, 2, '#ffffff'), E(18, 42, 2, 1.6, '#ffffff'), E(36, 46, 3, 2, '#ffffff'),
    E(46, 46, 2, 1.6, '#ffffff'), E(30, 16, 2, 1.5, '#ffffff'), E(14, 32, 1.8, 1.4, '#ffffff'),
    P('M44 14c8 5 12 12 12 20 0 9-5 17-12 21 4-6 6-13 6-20 0-8-2-15-6-21z', SH),
  ],
  'frios-e-laticinios-salame': [
    R(4, 12, 46, 22, 11, '#8a4f2c'),
    S('M16 12v22M28 12v22M40 12v22', '#f7ecd9', 2),
    P('M38 12h1c6 0 11 5 11 11s-5 11-11 11h-1c5-4 5-18 0-22z', SH),
    C(40, 44, 16, '#5b3420'),
    C(40, 44, 14, '#a8322a'),
    C(34, 38, 1.6, '#fbe3d8'), C(41, 35, 1.4, '#fbe3d8'), C(47, 40, 1.6, '#fbe3d8'),
    C(36, 46, 1.4, '#fbe3d8'), C(43, 46, 1.8, '#fbe3d8'), C(31, 45, 1.3, '#fbe3d8'),
    C(39, 52, 1.6, '#fbe3d8'), C(47, 51, 1.3, '#fbe3d8'), C(50, 45, 1.2, '#fbe3d8'),
    C(37, 41, 1.2, '#fbe3d8'), C(44, 41, 1.2, '#fbe3d8'),
  ],
  'frios-e-laticinios-apresuntado': [
    P('M5 30l10-10h34v26l-10 10H5z', '#ee9a94'),
    P('M5 30l10-10h34l-10 10z', '#f7cfc6'),
    P('M39 30l10-10v26l-10 10z', SH),
    S('M10 38h24M10 46h24', '#f7cfc6', 2),
    P('M44 57l4-24h11l-3 24z', '#f7cfc6'),
    P('M45 56l3-20h9l-3 20z', '#ee9a94'),
  ],
  'doces-e-salgadinhos-chocolate': [
    R(15, 6, 34, 52, 3, '#5b3420'),
    R(18, 9, 13, 10, 2, '#8a4f2c'), R(33, 9, 13, 10, 2, '#8a4f2c'),
    R(18, 21, 13, 10, 2, '#8a4f2c'), R(33, 21, 13, 10, 2, '#8a4f2c'),
    P('M13 36l6-2 5 3 6-3 5 3 6-3 5 3 5-2v22a3 3 0 0 1-3 3H16a3 3 0 0 1-3-3z', '#c0c8d0'),
    P('M13 40l6-1 5 2 6-2 5 2 6-2 5 2 5-1v18a3 3 0 0 1-3 3H16a3 3 0 0 1-3-3z', '#c92a17'),
    R(13, 46, 38, 5, 0, '#ffd23f'),
    P('M43 6h3a3 3 0 0 1 3 3v49h-6z', SH),
  ],
  'doces-e-salgadinhos-pirulito': [
    R(30, 38, 5, 22, 2.5, '#ffffff'),
    C(32, 26, 19, '#d63a26'),
    S('M32 26c0-3 5-3 5 0 0 6-10 6-10 0 0-8 15-8 15 0 0 10-20 10-20 0 0-13 25-13 25 0', '#ffffff', 3),
    P('M43 11c6 4 8 9 8 15 0 10-7 18-16 19 7-4 11-11 11-19 0-6-1-11-3-15z', SH),
    E(22, 16, 3, 4, LZ),
  ],
  'congelados-picole': [
    R(28, 44, 8, 16, 4, '#d3a262'),
    P('M18 18c0-8 6-13 14-13s14 5 14 13v28a4 4 0 0 1-4 4H22a4 4 0 0 1-4-4z', '#e8618c'),
    P('M18 18c0-8 6-13 14-13s14 5 14 13v6c-2 0-2 6-5 6s-3-4-5-4-2 6-5 6-3-6-6-6-2 4-4 4-3-4-3-4z', '#5b3420'),
    P('M38 6c5 3 8 7 8 12v28a4 4 0 0 1-4 4h-3c2-1 3-2 3-4V18c0-5-2-9-4-12z', SH),
    E(24, 14, 2.5, 4, LZ),
  ],
};
