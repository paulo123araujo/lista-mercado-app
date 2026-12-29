import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/features/lista/domain/item.dart';
import 'package:lista_mercado/features/lista/domain/nome_item.dart';

void main() {
  test('alternarComprado retorna cópia invertida sem mudar o original', () {
    final original = Item(id: 1, nome: NomeItem('Leite'), comprado: false);

    final alternado = original.alternarComprado();

    expect(alternado, Item(id: 1, nome: NomeItem('Leite'), comprado: true));
    expect(original.comprado, isFalse);
  });
}
