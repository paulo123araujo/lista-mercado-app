import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/features/lista/domain/item.dart';
import 'package:lista_mercado/features/lista/domain/lista.dart';
import 'package:lista_mercado/features/lista/domain/nome_item.dart';
import 'package:lista_mercado/features/lista/domain/nome_lista.dart';

Item _item(int id, {bool comprado = false}) =>
    Item(id: id, nome: NomeItem('Item $id'), comprado: comprado);

Lista _lista({DateTime? data, List<Item> itens = const []}) =>
    Lista(id: 1, nome: NomeLista('Feira'), dataPrevista: data, itens: itens);

void main() {
  test('totalItens conta os itens', () {
    expect(_lista().totalItens, 0);
    expect(_lista(itens: [_item(1), _item(2), _item(3)]).totalItens, 3);
  });

  group('situacao', () {
    test('algum comprado vence a data: no carrinho', () {
      final lista = _lista(
        data: DateTime(2026, 12, 30),
        itens: [_item(1, comprado: true), _item(2), _item(3)],
      );

      expect(lista.situacao, const NoCarrinho(1, 3));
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

  test('removerItem devolve cópia sem o item e mantém a original', () {
    final original = _lista(itens: [_item(1), _item(2), _item(3)]);

    final sem2 = original.removerItem(2);

    expect(sem2.itens.map((i) => i.id), [1, 3]);
    expect(original.itens.map((i) => i.id), [1, 2, 3]);
  });

  test('igualdade por valor, incluindo os itens', () {
    expect(_lista(itens: [_item(1)]), _lista(itens: [_item(1)]));
    expect(_lista(itens: [_item(1)]), isNot(_lista(itens: [_item(2)])));
  });
}
