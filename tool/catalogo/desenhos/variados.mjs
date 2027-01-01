// Lote variados: itens avulsos de mercearia, frios, doces, limpeza e higiene.
// Guia de estilo: docs/ilustracoes.md.
import { P, S, E, C, R, SH, saco } from '../primitivas.mjs';

export default {
  // Sachê com um pãozinho no rótulo.
  'mercearia-fermento-de-pao': [
    R(13, 7, 38, 50, 3, '#c92a17'),
    R(13, 7, 38, 7, 3, '#f6c945'),
    R(13, 50, 38, 7, 3, '#f6c945'),
    E(32, 32, 15, 13, '#f7ecd9'),
    E(32, 33, 11, 7, '#c9803a'),
    S('M26 31l3 4M31 30l3 4M36 30l3 4', '#f8dda6', 2),
    P('M44 7h4a3 3 0 0 1 3 3v44a3 3 0 0 1-3 3h-4z', SH),
  ],
  // Folhas compridas empilhadas, com a borda ondulada.
  'mercearia-massa-de-lasanha': [
    P('M22 8q4 4 8 0t8 0 8 0 8 0v36q-4 4-8 0t-8 0-8 0-8 0z', '#d99a17'),
    P('M16 13q4 4 8 0t8 0 8 0 8 0v36q-4 4-8 0t-8 0-8 0-8 0z', '#f6b92c'),
    P('M10 18q4 4 8 0t8 0 8 0 8 0v36q-4 4-8 0t-8 0-8 0-8 0z', '#ffe48a'),
    S('M18 25v22M26 25v22M34 25v22', '#f6b92c', 2),
  ],
  // Monte de fios de queijo, com a cunha atrás.
  'frios-e-laticinios-queijo-ralado': [
    P('M22 26L46 8c7 2 11 7 12 15v19H22z', '#f6b92c'),
    P('M22 26L46 8c7 2 11 7 12 15z', '#ffd75e'),
    C(47, 31, 3.5, '#d99a17'),
    P('M5 56c1-9 8-11 11-17s8-9 13-8 8 7 13 10 13 6 15 15z', '#f6c945'),
    S('M14 50l6-5M22 40l7-2M25 50l7 2M33 42l5 4M39 52l7-3M28 34l-2 8', '#fff1c9', 2.8),
    S('M10 54l6 0M19 53l4-5M34 48l5 1M47 54l4-2', '#d99a17', 2.2),
  ],
  // Frasquinho âmbar com a flor da baunilha no rótulo.
  'doces-e-salgadinhos-essencia-de-baunilha': [
    R(25, 5, 14, 12, 3, '#30353b'),
    P('M27 17h10v5c8 2 11 6 11 12v19a5 5 0 0 1-5 5H21a5 5 0 0 1-5-5V34c0-6 3-10 11-12z', '#8a4f2c'),
    R(16, 33, 32, 19, 0, '#f7ecd9'),
    E(32, 37.5, 2.8, 4, '#f6c945'),
    E(27, 41.5, 4, 2.8, '#f6c945'),
    E(37, 41.5, 4, 2.8, '#f6c945'),
    E(29, 47, 2.8, 3.5, '#f6c945'),
    E(35, 47, 2.8, 3.5, '#f6c945'),
    C(32, 42.5, 2.5, '#8a4f2c'),
    P('M41 23.5c5 2 7 6 7 10.5v19a5 5 0 0 1-5 5h-2z', SH),
  ],
  // Pacote com os palitinhos finos no rótulo.
  'doces-e-salgadinhos-batata-palha': [
    ...saco('#4c9a3f', '#f7ecd9'),
    S('M25 33l9 6M28 42l9-9M24 38l8 4M31 30l3 11M33 42l6-3M27 30l9 2', '#e2a24a', 2),
  ],
  // Frasco escuro com caveira no rótulo.
  'limpeza-veneno': [
    R(24, 5, 16, 11, 3, '#c92a17'),
    P('M26 16h12v4c8 2 12 6 12 12v21a5 5 0 0 1-5 5H19a5 5 0 0 1-5-5V32c0-6 4-10 12-12z', '#30353b'),
    R(14, 29, 36, 24, 0, '#ffd23f'),
    C(32, 39, 8, '#ffffff'),
    R(27.5, 43, 9, 7, 2, '#ffffff'),
    C(29, 39.5, 2.2, '#30353b'),
    C(35, 39.5, 2.2, '#30353b'),
    S('M30.5 47v2M33.5 47v2', '#30353b', 1.2),
    P('M43 21.8c5 2 7 5.5 7 10.2v21a5 5 0 0 1-5 5h-2z', SH),
  ],
  // Bucha vegetal: cilindro de fibras trançadas com alça de corda.
  'higiene-bucha-de-banho': [
    S('M32 16c-9-4-7-11 0-11s9 7 0 11', '#c93a34', 2.8),
    R(17, 14, 30, 45, 13, '#e2a24a'),
    S('M22 24l20 12M19 33l23 15M20 44l15 11M42 24L22 36M45 33L22 48M44 44L29 55', '#f8dda6', 2.2),
    P('M38 14.63A13 13 0 0 1 47 27v19A13 13 0 0 1 38 58.37C41 46 41 27 38 14.63z', SH),
  ],
};
