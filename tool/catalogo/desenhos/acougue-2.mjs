// Lote açougue 2: mais cortes bovinos, suínos e miúdos de frango.
// Guia de estilo: docs/ilustracoes.md.
import { P, S, E, C, R, SH } from '../primitivas.mjs';

// Mesma paleta do lote açougue: bovino vermelho, suíno rosado.
const boi = '#c93a34', boiEscuro = '#a5382a', boiFundo = '#8e2a24';
const gordura = '#f7ecd9', marmore = '#f3b3a8', nervo = '#f3d8cc';
const porco = '#e0716b', porcoClaro = '#ee9a94', porcoEscuro = '#c9564f';
const osso = '#ffffff', tutano = '#d3a262', bordo = '#7a2330';

// Sombra em meia-lua no lado direito de uma elipse, sempre dentro dela.
const sombra = (x, y, a, b) => P(`M${x} ${y - b}A${a} ${b} 0 0 1 ${x} ${y + b}A${a * 0.55} ${b} 0 0 0 ${x} ${y - b}z`, SH);

// Rodela de rabo: lateral, face e vértebra em cruz.
const rodela = (x, y) => [
  E(x, y + 3, 12, 9, boiFundo),
  E(x, y, 12, 9, gordura),
  E(x, y, 10.5, 7.5, boiEscuro),
  S(`M${x - 5} ${y}h10`, osso, 2.5),
  C(x, y, 3.5, osso),
];

// Coraçãozinho em cone, com a pontinha de gordura em cima.
const coracao = (x, y) => [
  P(`M${x - 7} ${y - 2}c0-7 14-7 14 0 0 6-4 11-7 14-3-3-7-8-7-14z`, bordo),
  E(x, y - 5, 5, 2.2, gordura),
];

// Moela: dois lobos bordô unidos pela pele branca do meio.
const moela = (x, y) => [
  E(x - 8, y, 9, 8, '#8e2a3a'),
  E(x + 8, y, 9, 8, '#8e2a3a'),
  E(x, y, 4.5, 7, nervo),
];

export default {
  // Medalhão alto e estreito, com fina capa de gordura em volta.
  'acougue-bombom-de-alcatra': [
    E(32, 48, 20, 9, boiEscuro),
    R(12, 24, 40, 24, 0, boiEscuro),
    P('M12 24A20 9 0 0 0 52 24v4A20 9 0 0 1 12 28z', gordura),
    E(32, 24, 20, 9, gordura),
    E(32, 24, 17, 7.5, boi),
    P('M43 24h9v24A20 9 0 0 1 43 56z', SH),
  ],
  // Cunha deitada, grossa à esquerda e fina à direita, com capinha de gordura.
  'acougue-maminha': [
    P('M8 40C5 30 12 20 24 18C36 16 50 20 58 26C50 34 36 44 22 48C15 50 10 46 8 40z', gordura),
    P('M8 44C5 34 12 24 24 22C36 20 50 24 58 30C50 38 36 48 22 52C15 54 10 50 8 44z', boi),
    S('M14 42C24 36 38 32 50 30M18 48C28 42 40 37 50 34', boiEscuro, 2),
    P('M58 30C50 38 36 48 24 52C38 42 48 36 52 30z', SH),
  ],
  // Peça grande, magra e arredondada, com marmoreio leve.
  'acougue-miolo-da-alcatra': [
    R(6, 20, 52, 36, 15, boiFundo),
    R(6, 14, 52, 36, 15, boi),
    S('M18 26c3-1 5 0 7-1M34 24c3 1 6 0 8-1M22 37c3 1 5 0 7-1M38 34c2 1 4 1 6 0', marmore, 2),
    P('M43 14a15 15 0 0 1 15 15v6a15 15 0 0 1-15 15z', SH),
  ],
  // Peça inteira longa, cabeça grossa afinando numa ponta.
  'acougue-file-mignon': [
    P('M6 38C6 26 14 22 22 23C34 24 46 26 59 22C57 32 46 42 34 46C24 50 6 50 6 38z', boi),
    P('M7 42C10 48 24 48 34 46C46 42 57 32 59 22C52 34 40 40 30 42C20 44 10 44 7 42z', boiEscuro),
    S('M14 30c8-2 20-1 32-2', nervo, 2),
    P('M59 22C57 32 46 42 34 46C46 38 54 30 59 22z', SH),
  ],
  // Bloco grande e macio, com a camada de gordura do lado esquerdo.
  'acougue-coxao-mole': [
    P('M6 22C14 12 40 10 50 20C56 28 56 44 48 52C38 60 14 60 6 50C0 42 0 30 6 22z', gordura),
    P('M11 22C19 12 45 10 55 20C61 28 61 44 53 52C43 60 19 60 11 50C5 42 5 30 11 22z', boi),
    S('M22 26c6 4 6 12 0 18M34 22c8 6 8 22 0 30', boiEscuro, 2.5),
    P('M50 18c5 4 8 10 8 17 0 8-2 13-6 17 3-8 3-24-2-34z', SH),
  ],
  // Bloco escuro, baixo e achatado, cheio de fibras.
  'acougue-coxao-duro': [
    R(6, 30, 52, 24, 9, '#6e1f1a'),
    R(6, 20, 52, 26, 9, boiEscuro),
    S('M13 27h38M11 33h42M13 39h38', boiFundo, 2),
    P('M49 20a9 9 0 0 1 9 9v16a9 9 0 0 1-9 9z', SH),
  ],
  // Peça cilíndrica comprida e uniforme, com uma rodela cortada na frente.
  'acougue-lagarto': [
    R(4, 14, 50, 22, 11, boi),
    S('M14 30h30', boiEscuro, 2.5),
    P('M43 14a11 11 0 0 1 0 22a6 11 0 0 0 0-22z', SH),
    E(42, 46, 13, 12, boiFundo),
    E(40, 45, 11, 10.5, '#d9574c'),
    E(40, 45, 4, 3.5, marmore),
  ],
  // Peça arredondada com o nervo central claro aparecendo no corte.
  'acougue-miolo-da-paleta': [
    E(32, 41, 27, 17, boiFundo),
    E(30, 37, 25, 16, boi),
    S('M12 40c8-2 12-6 18-4s10 0 16-6', nervo, 4.5),
    S('M30 36c1 5 4 8 8 10', nervo, 2.5),
    sombra(30, 37, 25, 16),
  ],
  // Bife alto com o olho de gordura no meio e muito marmoreio.
  'acougue-ancho': [
    P('M6 38C4 26 16 18 32 18S60 24 58 38c0 10-12 18-26 18S8 50 6 38z', boiFundo),
    P('M6 33C4 21 16 13 32 13S60 19 58 33c-1 10-12 17-26 17S7 43 6 33z', boi),
    P('M26 30c0-5 9-7 13-3 3 4-1 9-7 9-4 0-6-3-6-6z', gordura),
    S('M13 28c3-2 6-1 8-3M15 38c3 1 6 0 8 2M42 22c3 0 5 2 7 1M44 38c2-2 5-2 7-4M28 20c2 1 4 0 6 1M30 44c2-1 5 0 7-1', marmore, 2),
    P('M50 17c6 4 9 10 8 16-1 9-8 15-17 17 9-7 13-21 9-33z', SH),
  ],
  // Bife alto e retangular, com a faixa de gordura na lateral.
  'acougue-bife-de-chorizo': [
    R(8, 34, 48, 22, 6, boiFundo),
    R(8, 34, 12, 22, 6, '#e8c8b8'),
    R(8, 12, 48, 32, 6, boi),
    R(8, 12, 12, 32, 6, gordura),
    S('M26 22c5-2 9 1 14-1s8 1 10 0M28 33c4-1 8 1 12-1', marmore, 2),
    P('M48 12h2a6 6 0 0 1 6 6v20a6 6 0 0 1-6 6h-2z', SH),
  ],
  // Peça larga e achatada, com uma camada grossa de gordura em cima.
  'acougue-peito-bovino': [
    P('M4 30C4 24 8 22 14 22L50 28C56 29 60 31 60 36V44C60 49 56 50 50 50L12 54C7 54 4 51 4 46z', boi),
    P('M4 30C4 24 8 22 14 22L50 28C56 29 60 31 60 36V34C44 31 22 31 4 34z', gordura),
    S('M10 42c14-3 28-5 42-5M10 49c14-3 28-4 42-4', boiEscuro, 2),
    P('M52 28.4C57 29.5 60 31 60 36V44C60 49 56 50 52 50z', SH),
  ],
  // Fatia redonda com o osso e o tutano no centro.
  'acougue-ossobuco': [
    E(32, 40, 26, 18, boiFundo),
    P('M8 34C6 20 20 12 34 13s24 10 22 23-14 19-26 18S10 46 8 34z', boi),
    S('M20 22c4 4 6 7 4 10M44 20c-2 4-2 8 1 10M18 46c4-3 6-6 6-8M46 46c-4-2-6-5-6-8', boiEscuro, 2.5),
    C(32, 34, 9, osso),
    C(32, 34, 5.5, tutano),
    sombra(32, 34, 24, 21),
  ],
  // Rodelas de rabo empilhadas, com a vértebra no centro.
  'acougue-rabada': [
    ...rodela(20, 44),
    ...rodela(44, 44),
    ...rodela(32, 28),
    sombra(32, 28, 12, 9),
  ],
  // Manta escura e achatada, com cristais de sal.
  'acougue-carne-seca': [
    P('M6 30c0-6 4-10 10-10h34c6 0 10 4 9 10l-2 18c-1 5-5 8-10 8H15c-5 0-8-3-9-8z', '#5e2318'),
    P('M6 26c0-6 4-10 10-10h34c6 0 10 4 9 10l-2 18c-1 5-5 8-10 8H15c-5 0-8-3-9-8z', boiFundo),
    S('M12 28h40M12 36h38M14 44h34', '#6e1f1a', 2),
    P('M15 21h3v3h-3zM28 24h3v3h-3zM42 20h3v3h-3zM20 32h3v3h-3zM36 31h3v3h-3zM48 34h3v3h-3zM13 39h3v3h-3zM27 41h3v3h-3zM41 44h3v3h-3zM22 48h3v3h-3z', osso),
    P('M50 16c6 0 10 4 9 10l-2 18c-1 5-5 8-10 8h-1c4-2 6-5 6-9l2-19c0-4-1-7-4-8z', SH),
  ],
  // Bloco de barriga suína: couro em cima e camadas de carne e gordura.
  'acougue-panceta': [
    R(6, 18, 52, 38, 5, porco),
    R(6, 14, 52, 8, 4, '#d3a262'),
    S('M8 28c8-2 16 2 24 0s16-2 24 0M8 40c8 2 16-2 24 0s16 2 24 0', gordura, 4),
    S('M8 49c10-1 30 1 48 0', porcoClaro, 2.5),
    P('M50 18h3a5 5 0 0 1 5 5v28a5 5 0 0 1-5 5h-3z', SH),
  ],
  // Triângulo rosado inclinado, com a capa de gordura no lado de cima.
  'acougue-picanha-suina': [
    P('M6 21C20 13 44 9 57 11C60 11 61 14 58 18C44 16 22 19 8 26C5 27 4 23 6 21z', gordura),
    P('M8 24C22 18 44 14 56 16C58 16 58 18 57 20L33 55C31 58 28 58 27 55L7 28C6 26 6 25 8 24z', porco),
    S('M20 26l8 14M34 22l3 12', porcoClaro, 2.5),
    P('M57 20L33 55C32 56.5 31 57 30 57L50 21z', SH),
  ],
  // Cilindro rosado sem barbante, face do corte bem marmorizada.
  'acougue-copa-lombo': [
    S('M24 40L42 28', porco, 30),
    P('M42 13A15 15 0 0 1 42 43A8 15 0 0 0 42 13z', SH),
    E(22, 41, 13, 15, gordura),
    E(22, 41, 11, 13, porcoClaro),
    S('M14 36c4 2 8-1 12 2M13 45c5-1 8 2 14 0M20 31c1 4 4 6 3 10M26 46c0 3-2 5-4 6', '#fbe3d8', 2),
  ],
  // Coraçõezinhos de frango num espetinho.
  'acougue-coracao-de-frango': [
    S('M8 58L56 8', '#d3a262', 2.5),
    ...coracao(16, 46),
    ...coracao(27, 35),
    ...coracao(38, 24),
    ...coracao(49, 13),
  ],
  // Moelas: feijão duplo bordô com a pele branca no meio.
  'acougue-moela': [
    ...moela(22, 18),
    ...moela(41, 34),
    ...moela(22, 50),
  ],
};
