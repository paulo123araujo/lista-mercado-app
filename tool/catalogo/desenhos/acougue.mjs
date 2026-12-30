// Lote açougue: cortes bovinos, frango, suínos e peixes.
// Guia de estilo: docs/ilustracoes.md.
import { P, S, E, C, R, SH } from '../primitivas.mjs';

// Paleta do lote: bovino em vermelho escuro (contrasta com o fundo
// rosado), suíno mais rosado, frango creme.
const boi = '#c93a34', boiEscuro = '#a5382a', boiFundo = '#8e2a24';
const gordura = '#f7ecd9', marmore = '#f3b3a8';
const porco = '#e0716b', porcoClaro = '#ee9a94', porcoEscuro = '#c9564f';
const pele = '#f8dda6', peleEscura = '#e2b878', osso = '#ffffff';

// Sombra em meia-lua no lado direito de uma elipse, sempre dentro dela.
const sombra = (x, y, a, b) => P(`M${x} ${y - b}A${a} ${b} 0 0 1 ${x} ${y + b}A${a * 0.55} ${b} 0 0 0 ${x} ${y - b}z`, SH);

export default {
  // Triângulo com capa de gordura grossa em cima.
  'acougue-picanha': [
    P('M6 26c2-14 50-14 52 0 0 3-2 6-4 6H10c-2 0-4-3-4-6z', gordura),
    P('M9 30h46c3 0 4 3 2 6L36 56c-2 3-6 3-8 0L7 36c-2-3-1-6 2-6z', boi),
    S('M20 37l7 9M31 35l5 8', boiEscuro, 2.5),
    P('M46 30h9c3 0 4 3 2 6L36 56c-1 1-2 1.5-3 1.5z', SH),
  ],
  // Bloco alto e marmorizado, visto de cima e de lado.
  'acougue-alcatra': [
    E(32, 44, 24, 12, boiFundo),
    R(8, 26, 48, 18, 0, boiFundo),
    E(32, 26, 24, 12, boi),
    S('M16 25c5-3 9 1 14-1s9 2 14-1M22 31c4-2 8 1 12-1', marmore, 2.5),
    P('M48 26h8v18A24 12 0 0 1 48 52.9z', SH),
  ],
  // Bife retangular com faixa de gordura numa lateral.
  'acougue-contrafile': [
    R(6, 12, 52, 20, 8, gordura),
    R(6, 22, 52, 34, 8, boi),
    S('M15 34c6-3 10 3 16 0s10 3 16 0M17 45c5-2 9 2 14 0', marmore, 2.5),
    P('M50 22a8 8 0 0 1 8 8v18a8 8 0 0 1-8 8z', SH),
  ],
  // Peça magra e arredondada, dividida por membranas finas.
  'acougue-patinho': [
    E(32, 38, 26, 18, boi),
    S('M28 21c-6 8-6 22 2 34M30 38c8-3 16-2 24 3', '#e2766c', 2.5),
    sombra(32, 38, 26, 18),
  ],
  // Peça irregular cortada por veios grossos de gordura.
  'acougue-acem': [
    P('M8 26c4-10 16-12 24-9 9-5 22-2 26 8 3 9 0 20-6 26-8 7-22 7-32 4-10-4-15-12-14-21 0-3 1-6 2-8z', boi),
    S('M12 32c8-4 12 4 20 0s12-6 22-2M16 44c8-4 14 2 22-2', gordura, 3.5),
    S('M30 18c4 6 2 10 4 14', gordura, 3),
    P('M50 20c7 5 9 14 6 22-2 6-6 10-10 12 6-8 8-24 4-34z', SH),
  ],
  // Ossos paralelos aparentes sobre a carne.
  'acougue-costela': [
    R(8, 18, 48, 30, 6, boi),
    R(8, 40, 48, 8, 4, boiFundo),
    R(12, 10, 7, 46, 3.5, gordura),
    R(24, 10, 7, 46, 3.5, gordura),
    R(36, 10, 7, 46, 3.5, gordura),
    R(48, 10, 7, 46, 3.5, gordura),
    P('M43 18h7v30h-7z', SH),
  ],
  // Peça longa e fina com fibras no sentido do comprimento.
  'acougue-fraldinha': [
    P('M6 46C14 28 36 14 58 12c-2 16-22 36-46 42-5 1-8-3-6-8z', boi),
    S('M14 45C24 34 38 24 52 17M20 49C30 41 42 31 52 23', boiEscuro, 2.5),
    P('M58 12c-2 16-22 36-46 42 18-10 36-26 46-42z', SH),
  ],
  // Corcova arredondada, capa de gordura e marmoreio.
  'acougue-cupim': [
    P('M6 56c0-16 6-32 18-40 9-6 20-4 26 6 6 9 8 22 8 34z', gordura),
    P('M9 56c0-14 6-28 16-35 8-5 17-3 22 5 5 8 7 19 7 30z', boi),
    S('M20 32c3 2 6 1 8-1M34 28c2 3 5 3 8 2M16 44c4 2 8 1 10-2M32 40c3 2 7 2 10 0M40 50c3 1 6 0 8-2M22 52c3 0 5-1 7-3', marmore, 2.5),
    P('M44 24c5 8 7 19 7 32h-7c2-11 2-22 0-32z', SH),
  ],
  // Corte redondo com nervos e membrana em volta.
  'acougue-musculo': [
    C(32, 36, 23, '#e8c8b8'),
    C(32, 36, 20, boi),
    S('M32 17v13M32 30l-11 13M32 30l13 9M13 31c7 2 12 0 19-1', '#f3d8cc', 2.5),
    sombra(32, 36, 20, 20),
  ],
  // Bordô liso, em dois lobos, sem gordura.
  'acougue-figado': [
    P('M6 34c0-14 14-20 28-17 10-6 24-2 24 10 0 10-8 16-18 20-12 4-34 6-34-13z', '#7a2330'),
    P('M34 17c10-6 24-2 24 10 0 10-8 16-18 20 6-8 6-22-6-30z', '#5e1a24'),
    S('M34 17c-2 8-6 14-12 18', '#5e1a24', 2.5),
  ],
  // Filé em gota, sem pele e sem osso.
  'acougue-peito-de-frango': [
    P('M6 35c0-12 10-20 22-18 6-4 14-4 20 0 8 4 12 12 10 18-2 10-18 18-34 18-12 0-18-8-18-18z', '#e8a084'),
    P('M7 31c0-11 9-17 21-16 6-4 13-4 18 0 8 4 11 10 9 16-2 8-16 15-30 15-10 0-18-6-18-15z', '#f4c7b0'),
    S('M14 27l9 11M24 23l12 15M37 21l10 12', '#f9dccd', 2),
    P('M46 15c8 4 11 10 9 16-2 7-10 12-20 14 10-6 14-18 11-30z', SH),
  ],
  // Coxa em pé, crua, com o osso para cima.
  'acougue-coxa-de-frango': [
    S('M32 26V11', osso, 6),
    C(28.5, 9, 4, osso),
    C(35.5, 9, 4, osso),
    P('M32 20c10 0 18 12 18 24 0 8-8 14-18 14s-18-6-18-14c0-12 8-24 18-24z', pele),
    S('M24 40c4 3 10 3 14 0', peleEscura, 2.5),
    P('M38 22c7 5 12 14 12 22 0 8-8 14-18 14 10-6 12-22 6-36z', SH),
  ],
  // Peça baixa e larga, pele por cima e carne aparecendo embaixo.
  'acougue-sobrecoxa': [
    P('M8 40c0-6 6-8 12-8h24c6 0 12 2 12 8 0 10-10 16-24 16S8 50 8 40z', '#ec9a86'),
    P('M8 36c0-14 10-22 24-22s24 8 24 22c0 6-6 8-12 6-8-2-16-2-24 0-6 2-12 0-12-6z', pele),
    S('M18 28c4-4 10-5 14-3M34 25c4 0 8 2 10 5', peleEscura, 2.5),
    P('M44 17c8 4 12 11 12 19 0 6-6 8-12 6 4-8 4-17 0-25z', SH),
  ],
  // Asa em V, com a coxinha, o meio e a ponta.
  'acougue-asa-de-frango': [
    P('M41 42l4 14c1 2 4 2 5 0l4-12z', pele),
    S('M18 19L28 27', pele, 11),
    E(15, 17, 10, 10, pele),
    P('M22 27c9-7 25-5 33 6 4 6 2 13-6 13-10 0-24-5-28-11-2-3-2-6 1-8z', pele),
    S('M24 25c-1 3 0 6 2 8M43 45c3 1 7 1 10-1', peleEscura, 2.5),
    C(10, 14, 1.3, peleEscura), C(16, 20, 1.3, peleEscura), C(14, 12, 1.3, peleEscura),
    C(32, 30, 1.3, peleEscura), C(38, 36, 1.3, peleEscura), C(30, 38, 1.3, peleEscura), C(42, 30, 1.3, peleEscura),
    P('M47 29c6 3 10 11 4 16-2 1-4 1-6 1 4-4 5-12 2-17z', SH),
  ],
  // Rolo rosado amarrado, com a face do corte à esquerda.
  'acougue-lombo-suino': [
    R(8, 20, 48, 32, 16, porco),
    S('M30 20v32M42 21v30', osso, 2),
    E(18, 36, 10, 16, gordura),
    E(18, 36, 8, 13.5, porcoClaro),
    P('M40 20a16 16 0 0 1 0 32a9 16 0 0 0 0-32z', SH),
  ],
  // Tira rosada curvada com as pontas curtas dos ossos embaixo.
  'acougue-costelinha-suina': [
    S('M14 36v14M24 33v15M34 32v15M44 33v15M53 36v13', gordura, 5),
    P('M6 24c14-8 38-8 52 0v16c-14-6-38-6-52 0z', porco),
    S('M14 24v12M24 21v13M34 20v13M44 21v13M53 24v12', porcoClaro, 2.5),
    P('M50 21c3 1 6 2 8 3v16c-2-1-5-2-8-3z', SH),
  ],
  // Bisteca rosada com borda de gordura e osso numa lateral.
  'acougue-bisteca-suina': [
    P('M10 20c8-9 30-11 42-3 9 6 9 21 1 29-8 8-27 12-37 6-9-5-13-22-6-32z', gordura),
    P('M18 22c8-6 24-7 32-1 7 5 7 17 0 23-7 6-22 9-29 4-6-4-9-17-3-26z', porco),
    S('M19 21c3 11 3 21-2 30', osso, 5),
    S('M26 32c6-3 12 0 18-2', porcoClaro, 2.5),
    P('M50 21c7 5 7 17 0 23-3 3-7 5-11 6 8-6 13-18 11-29z', SH),
  ],
  // Pernil inteiro: perna larga com o osso na ponta fina.
  'acougue-pernil': [
    S('M34 32L49 15', porcoEscuro, 13),
    S('M50 14l4-4', osso, 5),
    C(56, 7, 3.2, osso),
    C(58, 11, 3.2, osso),
    E(26, 40, 21, 17, gordura),
    E(28, 41, 18, 14, porco),
    S('M20 36c4-3 10-3 14 0', porcoClaro, 2.5),
    sombra(28, 41, 18, 14),
  ],
  // Filé branco e fino, sem cabeça nem rabo.
  'acougue-tilapia': [
    P('M6 41C12 24 34 15 56 19c2 0 3 2 2 4-8 17-30 25-48 23-4-1-5-3-4-5z', '#ffffff'),
    P('M8 44c18 2 38-6 50-21-8 17-30 25-48 23z', '#dfe5e9'),
    S('M12 40C24 32 38 26 52 22', '#f9bfd5', 2),
    S('M22 32c2 3 2 6 1 9M32 27c2 3 2 7 1 10M42 23c2 3 2 6 1 9', '#e3e9ee', 2),
  ],
  // Posta laranja com listras claras e pele cinza na borda.
  'acougue-salmao': [
    P('M32 12c14 0 26 10 26 24 0 12-8 20-16 20-4 0-7-4-10-10-3 6-6 10-10 10-8 0-16-8-16-20 0-14 12-24 26-24z', '#f47c48'),
    S('M20 22c5 6 5 15 0 23M44 22c-5 6-5 15 0 23M32 16v10', '#fbd5c6', 2.5),
    C(32, 31, 2.5, '#fbd5c6'),
    S('M32 12c14 0 26 10 26 24 0 12-8 20-16 20-4 0-7-4-10-10-3 6-6 10-10 10-8 0-16-8-16-20 0-14 12-24 26-24z', '#6d7582', 2.5),
  ],
  // Camarão curvado em C, com gomos, cauda e antena.
  'acougue-camarao': [
    S('M46 18C30 10 12 20 14 36s16 20 26 16', '#f26b4a', 13),
    S('M30 13l2 9M18 21l6 6M12 36h9M18 47l5-5M30 52l1-7', '#c9481f', 2),
    P('M37 46l15 1-3 12-11-5z', '#e2552f'),
    S('M48 16c5-2 9-6 11-11M48 20c6 0 10-2 12-5', '#c9481f', 2),
    C(44, 15, 2, '#231a16'),
  ],
};
