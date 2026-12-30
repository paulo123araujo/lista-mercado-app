// Começou como cópia do script do quadro "Início" do canvas de design
// (funções de desenho e DADOS) e foi ampliado com corredores e produtos
// pesquisados. Fonte do catálogo: edite aqui e rode `make catalogo`.
//
// Cada categoria: [nome, cor, desenho, produtos]. Cada produto:
// [nome, desenho] ou só [nome] quando ainda não há desenho próprio; aí o
// produto usa o desenho da categoria e entra em docs/ilustracoes-pendentes.md.
// O id é o slug do nome (produto: `<categoria>-<produto>`) e fica gravado
// nas listas do usuário. O gerador falha se um id já publicado sumir:
//   - para renomear, mantenha o id antigo em RENOMEADOS (id novo → antigo);
//   - para tirar um produto de vez, ponha o id em REMOVIDOS.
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
const maca = [S('M32 20c0-7 2-10 6-12', '#7a4a24', 3.5), P('M34 14c5-6 12-6 15-4-2 6-9 8-15 4z', '#4c9a3f'), P('M32 20c-5-4-20-4-20 14 0 13 8 24 15 24 2 0 3-1 5-1s3 1 5 1c7 0 15-11 15-24 0-18-15-18-20-14z', '#d63a26'), P('M40 17c7 1 12 7 12 17 0 13-8 24-15 24 9-8 11-26 3-41z', SH), E(21, 30, 3.5, 6, LZ)];
const pao = [P('M10 30c-6-14 8-18 22-18s28 4 22 18v23a5 5 0 0 1-5 5H15a5 5 0 0 1-5-5z', '#c9803a'), P('M15 30c-5-10 5-13 17-13s22 3 17 13v20a3 3 0 0 1-3 3H18a3 3 0 0 1-3-3z', '#f8dda6'), E(25, 30, 2, 1.5, '#e2b56d'), E(37, 38, 2.5, 1.6, '#e2b56d'), E(27, 45, 2, 1.4, '#e2b56d')];
const bife = [P('M8 34C6 18 20 10 34 12s24 10 22 24-14 20-26 18S10 46 8 34z', '#fbe3d8'), P('M13 34c-1-12 9-18 21-17s18 8 17 18-11 15-20 14-17-6-18-15z', '#c93a34'), S('M22 27c6-4 12 0 11 6s6 8 11 5', '#f3b3a8', 3), C(24, 39, 4.5, '#fbe3d8'), C(24, 39, 2, '#e8c8b8')];
const queijo = [P('M6 34L40 12c10 2 17 10 18 22z', '#ffd75e'), P('M6 34h52v20H6z', '#f6b92c'), C(19, 44, 4, '#d99a17'), C(40, 46, 5, '#d99a17'), C(30, 38, 2.5, '#d99a17'), E(40, 26, 5, 3, '#f0bd38')];
const sorvete = [P('M19 34h26L32 62z', '#d99046'), S('M25 36l10 18M39 36L29 54', '#b56f2b', 2), C(23, 27, 10, '#f48fb1'), C(41, 27, 10, '#8a5a3c'), C(32, 17, 11, '#fff3d6'), E(28, 12, 3, 4, LZ), R(17, 32, 30, 5, 2.5, '#c37a33')];
const osso = [C(14, 24, 8, '#f7ecd9'), C(23, 14, 8, '#f7ecd9'), C(41, 50, 8, '#f7ecd9'), C(50, 41, 8, '#f7ecd9'), P('M16 25l9-9 23 23-9 9z', '#f7ecd9'), S('M27 25l13 13', '#d8c5a3', 3)];
const mamadeira = [P('M26 14c0-3 3-4 3-8h6c0 4 3 5 3 8z', '#f0b48a'), R(20, 14, 24, 8, 3, '#e8618c'), R(18, 22, 28, 38, 8, '#ffffff'), P('M18 36h28v16a8 8 0 0 1-8 8H26a8 8 0 0 1-8-8z', '#fff1c9'), S('M24 34h7M24 42h7M24 50h7', '#e8618c', 2.5), P('M40 22a8 8 0 0 1 6 8v22a8 8 0 0 1-8 8z', SH)];
const panela = [R(10, 24, 44, 32, 7, '#4a7fb0'), R(2, 30, 10, 7, 3, '#2f3a44'), R(52, 30, 10, 7, 3, '#2f3a44'), P('M10 24c2-9 42-9 44 0z', '#8fb8dc'), R(27, 10, 10, 7, 3, '#2f3a44'), P('M44 24h3a7 7 0 0 1 7 7v18a7 7 0 0 1-7 7h-3z', SH)];
const T = 'transparent';
const DADOS = [
['Hortifruti', '#cfe8ae', maca, [
 ['Maçã', maca],
 ['Banana', [P('M14 10c-2 26 12 42 38 40 4-1 4-5 1-6C36 42 25 30 21 9c-1-3-6-3-7 1z', '#ffcf33'), P('M14 18c2 22 16 34 38 32 4-1 4-5 1-6-18 4-32-6-39-26z', '#eda91d'), R(14, 5, 7, 7, 2, '#6b4a1e')]],
 ['Tomate', [E(32, 36, 23, 21, '#e0402a'), P('M42 17c17 8 17 34-4 40 8-10 10-26 4-40z', SH), P('M32 20l-14 3 7-7-6-6 11 3 2-9 3 9 11-3-6 6 7 7z', '#3f8a35'), E(19, 32, 3.5, 5, LZ)]],
 ['Cenoura', [P('M30 18C20 2 14 8 18 18zM34 18C36 0 46 4 42 18z', '#4c9a3f'), P('M32 18C31 4 27 4 27 18z', '#6bb855'), P('M18 20c4-6 24-6 28 0 2 8-8 38-14 40-6-2-16-32-14-40z', '#f0842c'), S('M20 28h9M35 34h8M25 43h7', '#c9611a', 2.5)]],
 ['Alface', [C(20, 30, 14, '#5fae45'), C(44, 30, 14, '#5fae45'), C(32, 21, 14, '#7cc65a'), C(24, 44, 14, '#7cc65a'), C(41, 44, 14, '#6bb84d'), C(32, 35, 14, '#a5dc7c'), S('M32 54V32M32 44l-9-8M32 42l9-8', '#e8f7d4', 2.5)]],
 ['Batata', [P('M10 38c-4-14 10-26 24-26s24 12 20 26-14 18-24 18-17-6-20-18z', '#d3a262'), P('M46 16c10 6 11 16 8 22-4 14-14 18-24 18 18-6 24-22 16-40z', SH), E(24, 30, 2.5, 1.8, '#a87838'), E(36, 38, 2.5, 1.8, '#a87838'), E(27, 45, 2, 1.5, '#a87838'), E(38, 24, 2, 1.5, '#a87838')]],
 ['Cebola', [P('M32 4c1 9 4 12 12 17 16 10 9 35-12 35S4 31 20 21c8-5 11-8 12-17z', '#b9528a'), S('M32 14c-14 12-14 32 0 41M32 14c14 12 14 32 0 41', '#e59cc2', 2.5), S('M27 57l-2 4M32 57v4M37 57l2 4', '#8a6a45', 2)]],
 ['Laranja', [C(32, 35, 23, '#f78f1e'), P('M42 14c18 10 17 36-6 44 12-12 14-28 6-44z', SH), P('M32 14c4-8 12-8 16-6-2 7-9 9-16 6z', '#4c9a3f'), E(20, 28, 4, 5, LZ)]],
 ['Uva', [S('M32 16V6', '#7a4a24', 3.5), P('M33 13c4-7 13-7 17-4-3 7-11 9-17 4z', '#4c9a3f'), C(18, 24, 8, '#6d3a94'), C(32, 22, 8, '#8450ac'), C(46, 24, 8, '#6d3a94'), C(25, 36, 8, '#8450ac'), C(39, 36, 8, '#7443a0'), C(32, 49, 8, '#6d3a94'), C(29, 19, 2, LZ), C(22, 33, 2, LZ)]],
 ['Limão'],
 ['Mamão'],
 ['Melancia'],
 ['Melão'],
 ['Abacaxi'],
 ['Manga'],
 ['Morango'],
 ['Pera'],
 ['Abacate'],
 ['Maracujá'],
 ['Kiwi'],
 ['Tangerina'],
 ['Goiaba'],
 ['Coco'],
 ['Alho'],
 ['Batata-doce'],
 ['Mandioca'],
 ['Abóbora'],
 ['Abobrinha'],
 ['Berinjela'],
 ['Pimentão'],
 ['Pepino'],
 ['Beterraba'],
 ['Chuchu'],
 ['Brócolis'],
 ['Couve-flor'],
 ['Repolho'],
 ['Quiabo'],
 ['Vagem'],
 ['Milho verde'],
 ['Gengibre'],
 ['Cogumelo'],
 ['Couve'],
 ['Rúcula'],
 ['Agrião'],
 ['Espinafre'],
 ['Cheiro-verde'],
 ['Manjericão'],
 ['Hortelã']]],
['Padaria', '#ffdf9e', pao, [
 ['Pão de forma', pao],
 ['Pão francês', [E(32, 36, 27, 16, '#d08a3e'), E(32, 33, 25, 12, '#e6a852'), S('M18 34c8-7 20-8 29-3', '#fbe3b4', 5)]],
 ['Croissant', [P('M6 46C6 24 18 12 32 12s26 12 26 34c-6 4-12 1-13-5-6-7-20-7-26 0-1 6-7 9-13 5z', '#e0a04a'), S('M22 17l3 20M42 17l-3 20M12 30l8 11M52 30l-8 11', '#b9742a', 2.8)]],
 ['Bolo', [P('M8 34h48v20a4 4 0 0 1-4 4H12a4 4 0 0 1-4-4z', '#8a4f2c'), P('M8 34c0-14 48-14 48 0v6c-4 6-8 0-12 0s-6 8-12 4-6-4-10 0-10 2-14-4z', '#ffd9e4'), C(32, 19, 6, '#d63a26'), S('M8 50h48', '#f3cfa3', 3)]],
 ['Biscoito', [C(32, 34, 23, '#d99a50'), C(24, 27, 3.5, '#5b3420'), C(39, 25, 3, '#5b3420'), C(43, 38, 3.5, '#5b3420'), C(30, 40, 4, '#5b3420'), C(20, 41, 2.5, '#5b3420')]],
 ['Bisnaguinha', [E(20, 38, 12, 17, '#d08a3e'), E(44, 38, 12, 17, '#d08a3e'), E(32, 34, 13, 19, '#e6a852'), E(28, 26, 3, 6, LZ)]],
 ['Pão de queijo'],
 ['Pão integral'],
 ['Pão de hambúrguer'],
 ['Pão de cachorro-quente'],
 ['Torrada', caixa('#e2a24a', '#ffffff')],
 ['Rosca'],
 ['Sonho'],
 ['Broa de milho'],
 ['Salgado'],
 ['Torta']]],
['Açougue', '#ffc8bd', bife, [
 ['Bife', bife],
 ['Frango', [S('M40 42l12 12', '#f7ecd9', 7), C(55, 52, 4.5, '#f7ecd9'), C(51, 57, 4.5, '#f7ecd9'), P('M44 46c-10 6-28 4-34-12S20 6 32 10s22 26 12 36z', '#d98a44'), E(22, 24, 5, 8, LZ)]],
 ['Linguiça', [S('M12 20c0 26 14 34 40 28', '#a5382a', 13), S('M14 20c1 20 12 29 34 26', '#cf6a52', 3), S('M12 12V8M58 47l4-1', '#7a2318', 3)]],
 ['Carne moída', [R(6, 24, 52, 32, 6, '#ffffff'), P('M12 44c-2-10 4-10 6-16s10-4 14-6 10 2 14 6 8 8 6 16-38 8-40 0z', '#c93a34'), S('M18 40c4-6 8 2 12-4s8 2 14-2M24 31c4-3 8 2 14 0', '#ee8d80', 2.8)]],
 ['Peixe', [P('M42 32l18-13c-3 9-3 17 0 26z', '#3f7fa8'), P('M4 33c10-20 32-20 44-1-12 19-34 19-44 1z', '#6bacd0'), P('M8 38c12 6 26 4 40-6-12 19-32 18-40 6z', '#cfe8f3'), C(15, 30, 2.6, '#231a16'), S('M24 23c4 6 4 12 0 18', '#3f7fa8', 2.5)]],
 ['Bacon', [S('M16 8c10 12-8 22 2 48', '#b5352b', 13), S('M20 8c10 12-8 22 2 48', '#fbd5c6', 4), S('M40 8c10 12-8 22 2 48', '#b5352b', 13), S('M44 8c10 12-8 22 2 48', '#fbd5c6', 4)]],
 ['Picanha'],
 ['Alcatra'],
 ['Contrafilé'],
 ['Patinho'],
 ['Acém'],
 ['Costela'],
 ['Fraldinha'],
 ['Cupim'],
 ['Músculo'],
 ['Fígado'],
 ['Peito de frango'],
 ['Coxa de frango'],
 ['Sobrecoxa'],
 ['Asa de frango'],
 ['Lombo suíno'],
 ['Costelinha suína'],
 ['Bisteca suína'],
 ['Pernil'],
 ['Tilápia'],
 ['Salmão'],
 ['Camarão']]],
['Frios e laticínios', '#c9e1ff', queijo, [
 ['Queijo', queijo], ['Leite', caixinha('#ffffff', '#2f6fb5')], ['Iogurte', copo('#ffffff', '#e8618c')],
 ['Manteiga', [P('M8 34l10-12h40v24L48 56H8z', '#f6c945'), P('M8 34l10-12h40L48 34z', '#ffe48a'), P('M8 34h22v22H8z', '#2f6fb5')]],
 ['Ovos', [E(21, 28, 10, 14, '#f3d3b0'), E(43, 28, 10, 14, '#e9bf94'), E(32, 26, 10, 14, '#fbe6cd'), P('M6 36h52l-5 18a4 4 0 0 1-4 3H15a4 4 0 0 1-4-3z', '#8b93a0'), S('M23 38v17M41 38v17', '#6d7582', 2.5)]],
 ['Presunto', [E(32, 36, 26, 20, '#f7cfc6'), E(32, 34, 23, 17, '#ee9a94'), S('M20 32c6-6 14-4 22-2M26 41c6-2 10-2 16-1', '#fbd9d3', 3)]],
 ['Muçarela'],
 ['Queijo prato'],
 ['Queijo minas'],
 ['Parmesão'],
 ['Ricota'],
 ['Requeijão', pote('#ffffff', '#2f6fb5', '#2f6fb5')],
 ['Cream cheese', pote('#ffffff', '#c0c8d0', '#4aa3df')],
 ['Margarina', pote('#f6c945', '#ffffff', '#4c9a3f')],
 ['Leite fermentado', copo('#ffffff', '#c92a17')],
 ['Bebida láctea', garrafa('#f9bfd5', '#e8618c', '#ffffff')],
 ['Peito de peru'],
 ['Mortadela'],
 ['Salame'],
 ['Apresuntado'],
 ['Salsicha', saco('#c93a34', '#ffd23f')],
 ['Massa de pastel', caixa('#f8dda6', '#c92a17')]]],
['Mercearia', '#f7d3a8', saco('#ffffff', '#c92a17'), [
 ['Arroz', saco('#ffffff', '#2f6fb5')], ['Feijão', saco('#8a3f22', '#ffd23f')], ['Macarrão', saco('#f6c945', '#c92a17')],
 ['Óleo', garrafa('#f5c330', '#c92a17', '#ffffff')], ['Café', saco('#4b2a1a', '#e2a24a')], ['Açúcar', saco('#ffffff', '#e8618c')],
 ['Molho de tomate', lata('#c92a17', '#ffffff')], ['Farinha', saco('#e9d9bb', '#8a5a3c')], ['Sal', caixa('#2f6fb5', '#ffffff')],
 ['Azeite', garrafa('#6b8e23', '#2f3a44', '#f7ecd9')], ['Farinha de mandioca', saco('#f7ecd9', '#4c9a3f')], ['Fubá', saco('#ffd23f', '#c92a17')],
 ['Amido de milho', caixa('#ffd23f', '#2f6fb5')], ['Farinha de rosca', saco('#e2a24a', '#ffffff')], ['Lentilha', saco('#ffffff', '#8a4f2c')],
 ['Grão-de-bico', saco('#ffffff', '#e2a24a')], ['Milho de pipoca', saco('#ffffff', '#ffd23f')], ['Macarrão instantâneo', saco('#c92a17', '#ffd23f')],
 ['Extrato de tomate', lata('#c92a17', '#4c9a3f')], ['Leite em pó', lata('#2f6fb5', '#ffffff')], ['Leite condensado', lata('#4aa3df', '#ffffff')],
 ['Creme de leite', caixinha('#ffffff', '#4aa3df')], ['Gelatina', caixa('#e8618c', '#ffffff')], ['Fermento', lata('#ffffff', '#c92a17')],
 ['Adoçante', garrafa('#ffffff', '#4c9a3f', '#4c9a3f')]]],
['Matinais', '#fff0a8', caixa('#f6c945', '#c92a17'), [
 ['Cereal matinal', caixa('#f6c945', '#c92a17')], ['Aveia', caixa('#e9d9bb', '#4c9a3f')], ['Granola', saco('#e2a24a', '#ffffff')],
 ['Achocolatado', pote('#8a4f2c', '#ffd23f', '#ffd23f')], ['Mel', pote('#f6b92c', '#8a4f2c', '#ffffff')], ['Geleia', pote('#c93a34', '#ffffff', '#ffffff')],
 ['Doce de leite', pote('#c9803a', '#ffffff', '#ffffff')], ['Pasta de amendoim', pote('#d3a262', '#c92a17', '#ffffff')], ['Café solúvel', pote('#4b2a1a', '#e2a24a', '#e2a24a')],
 ['Cappuccino', pote('#e2a24a', '#4b2a1a', '#ffffff')], ['Chá', caixa('#4c9a3f', '#ffffff')], ['Barra de cereal', caixa('#e2a24a', '#4c9a3f')]]],
['Temperos e molhos', '#e3efb0', garrafa('#c92a17', '#ffffff', '#ffffff'), [
 ['Vinagre', garrafa('#f7ecd9', '#c92a17', '#ffffff')], ['Ketchup', garrafa('#c92a17', '#ffffff', '#ffffff')], ['Mostarda', garrafa('#ffd23f', '#c92a17', '#ffffff')],
 ['Maionese', pote('#ffffff', '#2f6fb5', '#2f6fb5')], ['Molho shoyu', garrafa('#2a0d1a', '#c92a17', '#ffffff')], ['Molho inglês', garrafa('#4b2a1a', '#f7ecd9', '#f7ecd9')],
 ['Molho de pimenta', garrafa('#c92a17', '#4c9a3f', '#ffffff')], ['Pimenta-do-reino', pote('#30353b', '#c92a17', '#ffffff')], ['Orégano', pote('#4c9a3f', '#ffffff', '#ffffff')],
 ['Colorau', pote('#c92a17', '#ffd23f', '#ffffff')], ['Cominho', pote('#c9803a', '#ffffff', '#ffffff')], ['Páprica', pote('#d63a26', '#30353b', '#ffffff')],
 ['Canela', pote('#8a4f2c', '#ffffff', '#ffffff')], ['Louro', saco('#ffffff', '#4c9a3f')], ['Caldo em tablete', caixa('#ffd23f', '#c92a17')],
 ['Tempero pronto', pote('#ffffff', '#f78f1e', '#f78f1e')], ['Sal grosso', saco('#ffffff', '#4aa3df')]]],
['Enlatados e conservas', '#d4e6e1', lata('#2f6fb5', '#ffd23f'), [
 ['Milho em conserva', lata('#4c9a3f', '#ffd23f')], ['Ervilha', lata('#3f8a35', '#ffffff')], ['Seleta de legumes', lata('#f78f1e', '#ffffff')],
 ['Sardinha em lata', lata('#2f6fb5', '#ffffff')], ['Atum', lata('#c92a17', '#ffffff')], ['Feijoada pronta', lata('#30353b', '#ffd23f')],
 ['Pêssego em calda', lata('#f78f1e', '#ffd23f')], ['Azeitona', pote('#ffffff', '#4c9a3f', '#4c9a3f')], ['Palmito', pote('#ffffff', '#c92a17', '#f7ecd9')],
 ['Pepino em conserva', pote('#ffffff', '#3f8a35', '#3f8a35')], ['Champignon', pote('#ffffff', '#8a4f2c', '#f7ecd9')]]],
['Doces e salgadinhos', '#f3c6dc', saco('#8450ac', '#ffd23f'), [
 ['Chocolate'], ['Bombom', caixa('#c92a17', '#e2a24a')], ['Bala', saco('#ffffff', '#e8618c')],
 ['Chiclete', caixa('#6fcf5b', '#ffffff')], ['Biscoito recheado', saco('#2f6fb5', '#8a4f2c')], ['Biscoito de água e sal', saco('#ffd23f', '#2f6fb5')],
 ['Biscoito maisena', saco('#ffd23f', '#c92a17')], ['Wafer', saco('#c92a17', '#f8dda6')], ['Batata chips', saco('#ffd23f', '#c92a17')],
 ['Salgadinho', saco('#f78f1e', '#2f6fb5')], ['Amendoim', saco('#d3a262', '#c92a17')], ['Pipoca de micro-ondas', caixa('#c92a17', '#ffffff')],
 ['Paçoca', pote('#d3a262', '#c92a17', '#ffffff')], ['Pirulito']]],
['Bebidas', '#ffcf7a', garrafa('#7a2d1c', '#c92a17', '#ffffff'), [
 ['Água', garrafa('#a9dbf5', '#2f6fb5', '#ffffff')], ['Refrigerante', garrafa('#6b2a1a', '#c92a17', '#c92a17')], ['Suco', caixinha('#f78f1e', '#ffffff')],
 ['Cerveja', lata('#e8a91c', '#ffffff')], ['Vinho', garrafa('#4d1730', '#2a0d1a', '#f7ecd9')], ['Chá gelado', lata('#4c9a3f', '#ffd23f')],
 ['Água com gás', garrafa('#a9dbf5', '#4c9a3f', '#ffffff')], ['Água de coco', caixinha('#6fcf5b', '#ffffff')], ['Suco concentrado', garrafa('#f78f1e', '#4c9a3f', '#ffffff')],
 ['Refresco em pó', saco('#8450ac', '#ffd23f')], ['Energético', lata('#2f6fb5', '#c0c8d0')], ['Isotônico', garrafa('#4aa3df', '#ffffff', '#ffffff')],
 ['Espumante', garrafa('#2f3a44', '#e2a24a', '#f7ecd9')], ['Cachaça', garrafa('#f7ecd9', '#8a4f2c', '#c92a17')], ['Vodca', garrafa('#e8f4fa', '#2f6fb5', '#2f6fb5')],
 ['Uísque', garrafa('#c9803a', '#2f3a44', '#f7ecd9')]]],
['Congelados', '#bdeaf0', sorvete, [
 ['Sorvete', sorvete],
 ['Pizza', [P('M6 16C22 6 42 6 58 16L32 62z', '#d08a3e'), P('M11 20c14-7 28-7 42 0L32 57z', '#ffd75e'), C(25, 25, 4.5, '#c93a34'), C(40, 26, 4.5, '#c93a34'), C(32, 39, 4.5, '#c93a34')]],
 ['Lasanha', caixa('#c92a17', '#ffd75e')], ['Batata frita', saco('#f6c945', '#c92a17')], ['Hambúrguer', caixa('#8a4f2c', '#ffffff')], ['Legumes', saco('#4c9a3f', '#ffffff')],
 ['Nuggets', caixa('#f6c945', '#8a4f2c')], ['Pão de queijo congelado', saco('#ffffff', '#f6c945')], ['Polpa de fruta', saco('#e8618c', '#ffffff')],
 ['Açaí', pote('#5b2a6e', '#8450ac', '#ffffff')], ['Peixe empanado', caixa('#4aa3df', '#f6c945')], ['Pratos prontos', caixa('#30353b', '#f78f1e')],
 ['Gelo', saco('#e8f4fa', '#4aa3df')], ['Picolé']]],
['Limpeza', '#d6d2fa', borrifador('#4aa3df', '#ffffff', '#ffffff'), [
 ['Detergente', garrafa('#6fcf5b', '#ffffff', '#ffffff')], ['Sabão em pó', caixa('#2f6fb5', '#ffd23f')], ['Desinfetante', garrafa('#8450ac', '#ffffff', '#e6d5f5')],
 ['Multiuso', borrifador('#4aa3df', '#ffffff', '#ffffff')],
 ['Esponja', [R(8, 26, 48, 26, 5, '#ffd23f'), R(8, 18, 48, 13, 5, '#3f8a35'), C(20, 41, 2.5, '#dba51a'), C(34, 38, 3, '#dba51a'), C(45, 44, 2.5, '#dba51a')]],
 ['Água sanitária', garrafa('#ffffff', '#2f6fb5', '#2f6fb5')],
 ['Amaciante', garrafa('#8fc7f0', '#ffffff', '#ffffff')], ['Sabão líquido', garrafa('#2f6fb5', '#ffd23f', '#ffffff')], ['Sabão em barra'],
 ['Limpa-vidros', borrifador('#a9dbf5', '#2f6fb5', '#ffffff')], ['Lustra-móveis', lata('#8a4f2c', '#ffd23f')], ['Álcool', garrafa('#ffffff', '#4aa3df', '#4aa3df')],
 ['Tira-manchas', pote('#e8618c', '#ffffff', '#ffffff')], ['Inseticida', lata('#4c9a3f', '#ffd23f')], ['Palha de aço', saco('#e8618c', '#c0c8d0')],
 ['Pedra sanitária', caixa('#4aa3df', '#ffffff')], ['Pano de chão'], ['Flanela'], ['Vassoura'], ['Rodo'], ['Luva de limpeza']]],
['Higiene', '#bfeed8', [R(10, 20, 30, 38, 3, '#ffffff'), E(25, 20, 15, 7, '#eef1f3'), E(25, 20, 5, 2.5, '#b98a5c'), P('M38 22c12 0 14 6 14 14v18H40z', '#dfe5e9'), S('M14 34h22M14 44h22', '#d5dde2', 2)], [
 ['Papel higiênico', [R(10, 20, 30, 38, 3, '#ffffff'), E(25, 20, 15, 7, '#eef1f3'), E(25, 20, 5, 2.5, '#b98a5c'), P('M38 22c12 0 14 6 14 14v18H40z', '#dfe5e9'), S('M14 34h22M14 44h22', '#d5dde2', 2)]],
 ['Creme dental', [P('M12 14h36l-5 36H17z', '#ffffff'), P('M14 26h32l-2 12H16z', '#c92a17'), R(20, 50, 20, 9, 2, '#2f6fb5'), R(10, 8, 40, 7, 2, '#dfe5e9')]],
 ['Sabonete', [E(32, 38, 26, 16, '#e58fb3'), E(32, 34, 26, 16, '#f9bfd5'), E(32, 34, 15, 8, '#e58fb3'), C(50, 14, 5, '#ffffff'), C(41, 9, 3, '#ffffff')]],
 ['Xampu', garrafa('#f78f1e', '#ffffff', '#ffffff')], ['Condicionador', garrafa('#2a9d8f', '#ffffff', '#ffffff')], ['Desodorante', lata('#2f6fb5', '#ffffff')],
 ['Escova de dente'], ['Fio dental', caixa('#ffffff', '#4aa3df')], ['Enxaguante bucal', garrafa('#4aa3df', '#ffffff', '#ffffff')],
 ['Sabonete líquido', garrafa('#f9bfd5', '#ffffff', '#ffffff')], ['Absorvente', caixa('#8450ac', '#ffffff')], ['Protetor solar', garrafa('#f78f1e', '#ffd23f', '#ffffff')],
 ['Hidratante', pote('#ffffff', '#4aa3df', '#4aa3df')], ['Creme para pentear', pote('#2a9d8f', '#ffffff', '#ffffff')], ['Aparelho de barbear'],
 ['Espuma de barbear', lata('#30353b', '#4aa3df')], ['Algodão', saco('#ffffff', '#4aa3df')], ['Cotonete', pote('#ffffff', '#4aa3df', '#ffffff')],
 ['Lenço de papel', caixa('#ffffff', '#8fc7f0')], ['Curativo', caixa('#f3d3b0', '#c92a17')], ['Álcool em gel', garrafa('#ffffff', '#2f6fb5', '#2f6fb5')],
 ['Repelente', borrifador('#4c9a3f', '#ffffff', '#ffffff')]]],
['Pet shop', '#ecd3ba', osso, [
 ['Ração para cães', saco('#c92a17', '#ffffff')], ['Ração para gatos', saco('#8450ac', '#ffffff')], ['Petisco', osso], ['Sachê', saco('#f78f1e', '#ffffff')], ['Areia para gatos', saco('#4aa3df', '#ffffff')], ['Xampu pet', garrafa('#6fcf5b', '#8a4f2c', '#ffffff')],
 ['Tapete higiênico', saco('#ffffff', '#6fcf5b')], ['Antipulgas', caixa('#2f6fb5', '#6fcf5b')], ['Brinquedo pet'], ['Comedouro']]],
['Bebê', '#ffd6e4', mamadeira, [
 ['Fralda', saco('#8fc7f0', '#ffffff')], ['Lenço umedecido', caixa('#ffffff', '#4aa3df')], ['Fórmula infantil', pote('#ffffff', '#f6c945', '#4aa3df')], ['Papinha', pote('#f78f1e', '#ffffff', '#ffffff')], ['Mamadeira', mamadeira], ['Pomada', caixa('#ffffff', '#e8618c')],
 ['Xampu infantil', garrafa('#ffe27a', '#ffffff', '#ffffff')], ['Sabonete infantil'], ['Talco', garrafa('#ffffff', '#8fc7f0', '#8fc7f0')],
 ['Cereal infantil', lata('#ffd23f', '#ffffff')], ['Chupeta']]],
['Casa e cozinha', '#dcdfe3', panela, [
 ['Panela', panela],
 ['Lâmpada', [P('M32 6c-12 0-19 9-19 18 0 10 9 13 10 22h18c1-9 10-12 10-22 0-9-7-18-19-18z', '#ffe27a'), R(24, 46, 16, 12, 3, '#7d8894'), E(24, 20, 3.5, 6, 'rgba(255,255,255,0.7)')]],
 ['Papel alumínio', caixa('#aeb8c2', '#c92a17')], ['Guardanapo', caixa('#ffffff', '#c92a17')], ['Saco de lixo', saco('#30353b', '#8a939c')], ['Pilha', [R(20, 12, 24, 46, 4, '#e2a24a'), R(20, 26, 24, 32, 4, '#30353b'), R(27, 6, 10, 7, 2, '#aeb8c2'), S('M32 34v10M27 39h10', '#ffffff', 3)]],
 ['Papel toalha'], ['Filme plástico', caixa('#ffffff', '#4aa3df')], ['Filtro de café', caixa('#c92a17', '#ffffff')],
 ['Fósforo', caixa('#ffd23f', '#c92a17')], ['Saco para freezer', caixa('#4aa3df', '#ffffff')], ['Palito de dente', pote('#ffffff', '#e2a24a', '#ffffff')],
 ['Carvão', saco('#30353b', '#c92a17')], ['Prendedor de roupa', saco('#ffffff', '#e8618c')], ['Vela'], ['Isqueiro'],
 ['Copo descartável'], ['Prato descartável'], ['Pano de prato']]]
];

// Ids derivados de nomes novos → ids já publicados (ver o cabeçalho).
// Ex.: 'higiene-pessoal': 'higiene'.
const RENOMEADOS = {};

// Ids já publicados que saíram do catálogo de propósito.
const REMOVIDOS = [];

export { DADOS, REMOVIDOS, RENOMEADOS };
