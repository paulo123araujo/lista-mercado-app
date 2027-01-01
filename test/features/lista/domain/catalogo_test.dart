import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/features/lista/domain/catalogo.dart';

const _maca = Produto(
  id: 'hortifruti-maca',
  nome: 'Maçã',
  categoriaId: 'hortifruti',
);
const _banana = Produto(
  id: 'hortifruti-banana',
  nome: 'Banana',
  categoriaId: 'hortifruti',
);
const _pao = Produto(
  id: 'padaria-pao-frances',
  nome: 'Pão francês',
  categoriaId: 'padaria',
);
const _hortifruti = Categoria(
  id: 'hortifruti',
  nome: 'Hortifruti',
  produtos: [_maca, _banana],
);
const _padaria = Categoria(id: 'padaria', nome: 'Padaria', produtos: [_pao]);
const _catalogo = Catalogo([_hortifruti, _padaria]);

void main() {
  test('normalizarBusca tira acentos, maiúsculas e espaços', () {
    expect(normalizarBusca('  MAÇÃ '), 'maca');
    expect(normalizarBusca('Pão'), 'pao');
  });

  group('produtosQueCombinam', () {
    test('ignora acento, maiúscula e espaços', () {
      expect(_catalogo.produtosQueCombinam('hortifruti', 'maca'), [_maca]);
      expect(_catalogo.produtosQueCombinam('hortifruti', '  MAÇÃ '), [_maca]);
    });

    test('texto vazio devolve todos', () {
      expect(_catalogo.produtosQueCombinam('hortifruti', ''), [_maca, _banana]);
      expect(_catalogo.produtosQueCombinam('hortifruti', '   '), [
        _maca,
        _banana,
      ]);
    });

    test('sem resultado ou categoria inexistente devolve vazio', () {
      expect(_catalogo.produtosQueCombinam('hortifruti', 'xyz'), isEmpty);
      expect(_catalogo.produtosQueCombinam('nao-existe', ''), isEmpty);
    });
  });

  group('categoriasQueCombinam', () {
    test('filtra pelo nome da categoria e mantém a ordem', () {
      expect(_catalogo.categoriasQueCombinam('pad'), [_padaria]);
      expect(_catalogo.categoriasQueCombinam(''), [_hortifruti, _padaria]);
    });

    test('também traz a categoria de um produto que combina', () {
      expect(_catalogo.categoriasQueCombinam('BANANA'), [_hortifruti]);
      expect(_catalogo.categoriasQueCombinam('a'), [_hortifruti, _padaria]);
    });
  });

  group('buscaDeProdutoAoAbrir', () {
    test('leva o texto quando algum produto da categoria combina', () {
      expect(_catalogo.buscaDeProdutoAoAbrir('hortifruti', 'Maçã'), 'Maçã');
    });

    test('abre sem filtro quando só o nome da categoria combina', () {
      expect(_catalogo.buscaDeProdutoAoAbrir('hortifruti', 'horti'), '');
    });

    test('abre sem filtro quando a busca está vazia', () {
      expect(_catalogo.buscaDeProdutoAoAbrir('hortifruti', '  '), '');
    });
  });

  test('produto e categoria por id', () {
    expect(_catalogo.produto('hortifruti-banana'), _banana);
    expect(_catalogo.produto('nao-existe'), isNull);
    expect(_catalogo.categoria('padaria'), _padaria);
    expect(_catalogo.categoria('nao-existe'), isNull);
  });
}
