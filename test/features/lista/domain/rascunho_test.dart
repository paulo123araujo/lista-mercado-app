import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/features/lista/domain/catalogo.dart';
import 'package:lista_mercado/features/lista/domain/item.dart';
import 'package:lista_mercado/features/lista/domain/lista.dart';
import 'package:lista_mercado/features/lista/domain/nome_lista.dart';
import 'package:lista_mercado/features/lista/domain/quantidade.dart';
import 'package:lista_mercado/features/lista/domain/rascunho.dart';

const _maca = Produto(id: 'h-maca', nome: 'Maçã', categoriaId: 'h');
const _banana = Produto(id: 'h-banana', nome: 'Banana', categoriaId: 'h');
const _pao = Produto(id: 'p-pao', nome: 'Pão', categoriaId: 'p');
const _catalogo = Catalogo([
  Categoria(id: 'h', nome: 'Hortifruti', produtos: [_maca, _banana]),
  Categoria(id: 'p', nome: 'Padaria', produtos: [_pao]),
]);

void main() {
  test('aumentar começa em 1 e soma', () {
    final r = Rascunho().aumentar('h-maca').aumentar('h-maca');

    expect(r.quantidadeDe('h-maca'), 2);
    expect(r.quantidadeDe('h-banana'), 0);
  });

  test('diminuir de 1 tira o produto; de ausente não muda', () {
    final r = Rascunho().aumentar('h-maca');

    expect(r.diminuir('h-maca').itens, isEmpty);
    expect(r.diminuir('h-banana'), r);
  });

  test('totais somam as quantidades', () {
    final r = Rascunho(const {'h-maca': 2, 'h-banana': 3, 'p-pao': 12});

    expect(r.totalItens, 17);
    expect(r.totalNaCategoria(_catalogo, 'h'), 5);
    expect(r.totalNaCategoria(_catalogo, 'p'), 12);
  });

  test('vazio', () {
    expect(Rascunho().vazio, isTrue);
    expect(Rascunho().aumentar('h-maca').vazio, isFalse);
  });

  test('grupos seguem a ordem do catálogo e ignoram ids desconhecidos', () {
    final r = Rascunho(const {
      'p-pao': 1,
      'h-banana': 2,
      'h-maca': 3,
      'sumiu': 1,
    });

    final grupos = r.grupos(_catalogo);

    expect(grupos.map((g) => g.categoria.id), ['h', 'p']);
    expect(grupos.first.itens.map((i) => (i.produto, i.quantidade)), [
      (_maca, 3),
      (_banana, 2),
    ]);
  });

  test('quantidade menor que 1 é recusada', () {
    expect(
      () => Rascunho(const {'h-maca': 0}),
      throwsA(isA<QuantidadeInvalida>()),
    );
    expect(
      () => Rascunho(const {'h-maca': -2}),
      throwsA(isA<QuantidadeInvalida>()),
    );
  });

  test('é imutável', () {
    final original = Rascunho(const {'h-maca': 1})..aumentar('h-maca');

    expect(original.quantidadeDe('h-maca'), 1);
    expect(() => original.itens['x'] = 1, throwsUnsupportedError);
  });

  test('daLista copia produtos e quantidades', () {
    final lista = Lista(
      id: 1,
      nome: NomeLista('Feira'),
      itens: [
        Item(
          id: 1,
          produtoId: 'h-maca',
          quantidade: Quantidade(6),
          comprado: true,
        ),
        Item(
          id: 2,
          produtoId: 'p-pao',
          quantidade: Quantidade(12),
          comprado: false,
        ),
      ],
    );

    expect(Rascunho.daLista(lista), Rascunho(const {'h-maca': 6, 'p-pao': 12}));
  });
}
