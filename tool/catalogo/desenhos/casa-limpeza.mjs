// Lote casa-limpeza: Limpeza, Higiene, Pet shop, Bebê e Casa e cozinha.
// Guia de estilo: docs/ilustracoes.md.
import { P, S, E, C, R, SH, LZ } from '../primitivas.mjs';

// pregas radiais na borda do prato de papel
const pregas = Array.from({ length: 18 }, (_, i) => {
  const a = (i / 18) * 2 * Math.PI;
  const ponto = (r) => `${(32 + r * Math.cos(a)).toFixed(1)} ${(33 + r * Math.sin(a)).toFixed(1)}`;
  return `M${ponto(19)}L${ponto(24)}`;
}).join('');

// objeto comprido desenhado de pé (coordenadas locais) e girado 45° para a
// diagonal, com o cabo no canto superior direito; escala e centro ajustam ao quadro
const diagonal = (escala, cx, cy) => (pontos, fechar = true) => {
  const c = Math.SQRT1_2;
  const p = pontos.map(([x, y]) => {
    const gx = 32 + (x - 32) * c - (y - 32) * c;
    const gy = 32 + (x - 32) * c + (y - 32) * c;
    return `${(32 + (gx - cx) * escala).toFixed(1)} ${(32 + (gy - cy) * escala).toFixed(1)}`;
  });
  return `M${p.join('L')}${fechar ? 'z' : ''}`;
};
const vassoura = diagonal(0.875, 24.9, 39.1);
const rodo = diagonal(0.836, 23.5, 40.5);

export default {
  'limpeza-sabao-em-barra': [
    P('M8 30h40v24H8z', '#4aa3df'),
    P('M8 30l10-10h38l-8 10z', '#8fc7f0'),
    P('M48 30l8-10v24l-8 10z', '#2f6fb5'),
    R(15, 36, 26, 12, 4, '#2f6fb5'),
    R(17, 38, 22, 8, 3, '#4aa3df'),
  ],
  'limpeza-pano-de-chao': [
    P('M8 40h48v12c-4 3-8 3-12 1s-8-2-12 0-8 2-12 0-8-2-12 1z', '#c0c8d0'),
    P('M10 28h44v14c-4 3-8 3-11 1s-7-2-11 0-7 2-11 0-7-2-11 1z', '#dfe5e9'),
    P('M12 14h40v16c-4 3-7 3-10 1s-7-2-10 0-7 2-10 0-6-2-10 1z', '#dfe5e9'),
    S('M14 21h36M12 35h40', '#c0c8d0', 3.5),
    R(8, 46, 48, 3, 0, '#4aa3df'),
    P('M44 14h8v16c-2 1-5 2-8 1zM46 28h8v14c-2 1-5 2-8 1zM48 40h8v12c-2 1-5 2-8 1z', SH),
  ],
  'limpeza-flanela': [
    P('M10 10h44v28L38 54H10z', '#ffd23f'),
    S('M14 14h36v22L36 50H14z', '#f78f1e', 2.5),
    P('M54 38L38 54V38z', '#f6b92c'),
    P('M46 10h8v28l-8 8z', SH),
  ],
  'limpeza-vassoura': [
    S(vassoura([[32, 2], [32, 40]], false), '#d08a3e', 4.5),
    S(vassoura([[32, 1], [32, 6]], false), '#d63a26', 5.5),
    P(vassoura([[21, 38], [43, 38], [43, 46], [21, 46]]), '#d63a26'),
    P(vassoura([[22, 46], [42, 46], [50, 66], [14, 66]]), '#f6c945'),
    S(vassoura([[27, 49], [23, 63]], false) + vassoura([[32, 49], [32, 63]], false) + vassoura([[37, 49], [41, 63]], false), '#d99a17', 2),
    P(vassoura([[37, 46], [42, 46], [50, 66], [43, 66]]), SH),
  ],
  'limpeza-rodo': [
    S(rodo([[32, 3], [32, 46]], false), '#d08a3e', 4.5),
    S(rodo([[32, 2], [32, 8]], false), '#2f6fb5', 5.5),
    P(rodo([[28, 44], [36, 44], [36, 51], [28, 51]]), '#2f6fb5'),
    P(rodo([[8, 50], [56, 50], [56, 58], [8, 58]]), '#4aa3df'),
    P(rodo([[7, 58], [57, 58], [57, 63], [7, 63]]), '#30353b'),
    P(rodo([[46, 50], [56, 50], [56, 58], [46, 58]]), SH),
  ],
  'limpeza-luva-de-limpeza': [
    S('M20 40l-9-11', '#ffd23f', 8),
    R(17, 10, 7, 24, 3.5, '#ffd23f'),
    R(24, 6, 7, 26, 3.5, '#ffd23f'),
    R(31, 8, 7, 24, 3.5, '#ffd23f'),
    R(38, 14, 7, 20, 3.5, '#ffd23f'),
    R(16, 24, 29, 26, 8, '#ffd23f'),
    P('M19 46h24l3 12H16z', '#f6b92c'),
    S('M17 51h28', '#ffd23f', 2.5),
    P('M40 26h1a4 4 0 0 1 4 4v12a8 8 0 0 1-5 7z', SH),
  ],
  'higiene-escova-de-dente': [
    R(29, 5, 6, 26, 3, '#e8618c'),
    P('M27 28h10l1 26a4 4 0 0 1-4 4h-4a4 4 0 0 1-4-4z', '#e8618c'),
    R(19, 6, 11, 19, 2, '#ffffff'),
    S('M19 10h10M19 15h10M19 20h10', '#8fc7f0', 2),
    R(29, 38, 8, 12, 3, '#2f6fb5'),
    P('M35 28h2l1 26a4 4 0 0 1-3 4z', SH),
  ],
  'higiene-aparelho-de-barbear': [
    P('M12 8h40l-4 13H16z', '#2f6fb5'),
    S('M16 12h32M17 17h30', '#dfe5e9', 2),
    R(29, 20, 6, 8, 2, '#c0c8d0'),
    P('M27 27h10l1 27a4 4 0 0 1-4 4h-4a4 4 0 0 1-4-4z', '#4aa3df'),
    S('M30 36h4M30 41h4M30 46h4', '#2f6fb5', 2),
    P('M35 27h2l1 27a4 4 0 0 1-3 4z', SH),
  ],
  'pet-shop-brinquedo-pet': [
    C(32, 38, 20, '#6fcf5b'),
    S('M16 28c8 4 10 16 4 25', '#ffffff', 3),
    S('M48 28c-8 4-10 16-4 25', '#ffffff', 3),
    P('M32 18a20 20 0 0 1 0 40a12 20 0 0 0 0-40z', SH),
    E(24, 28, 3.5, 5, LZ),
  ],
  'pet-shop-comedouro': [
    P('M8 32h48l-5 22a4 4 0 0 1-4 4H17a4 4 0 0 1-4-4z', '#d63a26'),
    E(32, 32, 24, 6, '#c93a34'),
    E(32, 32, 19, 4, '#8a4f2c'),
    P('M14 32c4-12 32-12 36 0z', '#a87838'),
    C(24, 27, 3, '#8a4f2c'),
    C(33, 24, 3, '#8a4f2c'),
    C(41, 28, 3, '#8a4f2c'),
    P('M46 37h9l-4 17a4 4 0 0 1-4 4h-3z', SH),
  ],
  'bebe-sabonete-infantil': [
    R(8, 26, 48, 30, 12, '#8fc7f0'),
    R(8, 20, 48, 30, 12, '#a9dbf5'),
    E(30, 39, 12, 6, '#ffd23f'),
    P('M19 37l-4-5 7 2z', '#ffd23f'),
    C(37, 30, 5.5, '#ffd23f'),
    P('M42 29l6 2-6 2z', '#f78f1e'),
    C(38, 28.5, 1.2, '#2f3a44'),
    P('M48 21a12 12 0 0 1 8 11v12a12 12 0 0 1-8 11z', SH),
  ],
  'bebe-chupeta': [
    S('M24 47a8 8 0 1 0 16 0a8 8 0 1 0-16 0', '#e8618c', 4),
    E(32, 16, 7, 11, '#f8dda6'),
    P('M10 32c0-9 9-10 22-6 13-4 22-3 22 6s-9 10-22 6c-13 4-22 3-22-6z', '#8fc7f0'),
    C(32, 32, 6, '#4aa3df'),
    P('M44 25c7 0 10 2 10 7s-4 7-10 7z', SH),
    E(28, 12, 2, 4, LZ),
  ],
  'casa-e-cozinha-papel-toalha': [
    R(16.5, 8.5, 29, 51, 4, '#c0c8d0'),
    R(18, 10, 26, 48, 3, '#ffffff'),
    S('M18 26h26M18 42h26', '#dfe5e9', 2),
    P('M37 10h4a3 3 0 0 1 3 3v42a3 3 0 0 1-3 3h-4z', SH),
    E(31, 10, 14.5, 5.5, '#c0c8d0'),
    E(31, 10, 13, 4, '#eef1f3'),
    E(31, 10, 4.5, 1.8, '#b98a5c'),
  ],
  'casa-e-cozinha-vela': [
    E(32, 55, 18, 4, '#7d8894'),
    R(23, 26, 18, 30, 3, '#f8dda6'),
    P('M23 29c0-3 2-3 3-3h12c1 0 3 0 3 3v4c-1 2-3 2-3 0s-2-2-3 0v6c0 2-3 2-3 0v-7c-1-2-3-2-3 0s-3 2-4 0z', '#f7ecd9'),
    P('M35 26h3a3 3 0 0 1 3 3v24a3 3 0 0 1-3 3h-3z', SH),
    S('M32 20v6', '#2f3a44', 2),
    P('M32 5c4 5 6 8 6 11a6 6 0 0 1-12 0c0-3 2-6 6-11z', '#f78f1e'),
    P('M32 11c2 3 3 4 3 6a3 3 0 0 1-6 0c0-2 1-3 3-6z', '#ffd23f'),
  ],
  'casa-e-cozinha-isqueiro': [
    P('M27 4c5 4 7 7 7 10a6 6 0 0 1-12 0c0-3 2-6 5-10z', '#f78f1e'),
    P('M27 9c2 3 3 4 3 6a3 3 0 0 1-6 0c0-2 1-3 3-6z', '#ffd23f'),
    R(21, 17, 22, 11, 2, '#c0c8d0'),
    C(24.5, 22.5, 1.3, '#7d8894'),
    C(28.5, 22.5, 1.3, '#7d8894'),
    C(38, 18, 6, '#30353b'),
    S('M35 15l6 6M38 13.5v9M41 15l-6 6', '#7d8894', 1.5),
    R(21, 27, 22, 31, 5, '#c92a17'),
    P('M36 27h2a5 5 0 0 1 5 5v21a5 5 0 0 1-5 5h-2z', SH),
  ],
  'casa-e-cozinha-copo-descartavel': [
    P('M15 12h34l-5 44a3 3 0 0 1-3 3H23a3 3 0 0 1-3-3z', '#ffffff'),
    S('M15 12h34l-5 44a3 3 0 0 1-3 3H23a3 3 0 0 1-3-3z', '#c0c8d0', 2),
    S('M17 20h30M18 26h28', '#dfe5e9', 2),
    P('M41 13h7l-5 43a3 3 0 0 1-3 3h-3z', SH),
    R(12, 8, 40, 6, 3, '#c0c8d0'),
  ],
  'casa-e-cozinha-prato-descartavel': [
    C(32, 33, 27, '#c0c8d0'),
    C(32, 33, 25.5, '#ffffff'),
    S(pregas, '#dfe5e9', 2),
    C(32, 33, 17, '#dfe5e9'),
    C(32, 33, 15.5, '#ffffff'),
    P('M32 7.5a25.5 25.5 0 0 1 0 51a18 25.5 0 0 0 0-51z', SH),
  ],
  'casa-e-cozinha-pano-de-prato': [
    S('M27 12c0-7 10-7 10 0', '#c92a17', 2.5),
    R(12.5, 10.5, 39, 47, 2, '#c0c8d0'),
    R(14, 12, 36, 44, 1, '#ffffff'),
    R(14, 40, 36, 5, 0, '#c92a17'),
    R(14, 48, 36, 3, 0, '#c92a17'),
    S('M22 40v11M32 40v11M42 40v11', '#ffffff', 2),
    P('M44 12h6v44h-6z', SH),
  ],
};
