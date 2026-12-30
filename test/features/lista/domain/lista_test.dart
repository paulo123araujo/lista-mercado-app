import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/features/lista/domain/catalogo.dart';
import 'package:lista_mercado/features/lista/domain/item.dart';
import 'package:lista_mercado/features/lista/domain/lista.dart';
import 'package:lista_mercado/features/lista/domain/nome_lista.dart';
import 'package:lista_mercado/features/lista/domain/quantidade.dart';

Item _item(
  int id, {
  bool comprado = false,
  int quantidade = 1,
  String? produtoId,
}) => Item(
  id: id,
  produtoId: produtoId ?? 'h-$id',
  quantidade: Quantidade(quantidade),
  comprado: comprado,
);

const _catalogo = Catalogo([
  Categoria(
    id: 'h',
    nome: 'Hortifruti',
    produtos: [
      Produto(id: 'h-maca', nome: 'Maçã', categoriaId: 'h'),
      Produto(id: 'h-banana', nome: 'Banana', categoriaId: 'h'),
    ],
  ),
  Categoria(
    id: 'p',
    nome: 'Padaria',
    produtos: [Produto(id: 'p-pao', nome: 'Pão', categoriaId: 'p')],
  ),
  Categoria(
    id: 'b',
    nome: 'Bebidas',
    produtos: [Produto(id: 'b-agua', nome: 'Água', categoriaId: 'b')],
  ),
]);

Lista _lista({DateTime? data, List<Item> itens = const []}) =>
    Lista(id: 1, nome: NomeLista('Feira'), dataPrevista: data, itens: itens);

void main() {
  test('totalItens soma as quantidades', () {
    expect(_lista().totalItens, 0);
    expect(
      _lista(itens: [_item(1, quantidade: 2), _item(2, quantidade: 6)])
          .totalItens,
      8,
    );
  });

  test('categoriasDosItens: distintas, na ordem do catálogo', () {
    final lista = _lista(
      itens: [
        _item(1, produtoId: 'b-agua'),
        _item(2, produtoId: 'h-banana'),
        _item(3, produtoId: 'h-maca'),
        _item(4, produtoId: 'sumiu'),
      ],
    );

    expect(lista.categoriasDosItens(_catalogo), ['h', 'b']);
  });

  group('situacao', () {
    test('algum comprado vence a data: no carrinho, contando produtos', () {
      final lista = _lista(
        data: DateTime(2026, 12, 30),
        itens: [
          _item(1, comprado: true, quantidade: 6),
          _item(2, quantidade: 12),
        ],
      );

      expect(lista.situacao, const NoCarrinho(1, 2));
    });

    test('nenhum comprado e com data: com data', () {
      final lista = _lista(data: DateTime(2026, 12, 30), itens: [_item(1)]);

      expect(lista.situacao, ComData(DateTime(2026, 12, 30)));
    });

    test('nenhum comprado e sem data: sem data', () {
      expect(_lista(itens: [_item(1)]).situacao, const SemData());
    });

    test('lista vazia sem data: sem data', () {
      expect(_lista().situacao, const SemData());
    });
  });

  test('dataPrevista guarda só a data', () {
    final lista = _lista(data: DateTime(2026, 12, 31, 23, 30));

    expect(lista.dataPrevista, DateTime(2026, 12, 31));
  });

  test('igualdade por valor, incluindo os itens', () {
    expect(_lista(itens: [_item(1)]), _lista(itens: [_item(1)]));
    expect(_lista(itens: [_item(1)]), isNot(_lista(itens: [_item(2)])));
  });
}
