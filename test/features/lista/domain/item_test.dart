import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/features/lista/domain/item.dart';
import 'package:lista_mercado/features/lista/domain/quantidade.dart';

void main() {
  test('alternarComprado retorna cópia invertida sem mudar o original', () {
    final original = Item(
      id: 1,
      produtoId: 'hortifruti-maca',
      quantidade: Quantidade(6),
      comprado: false,
    );

    final alternado = original.alternarComprado();

    expect(
      alternado,
      Item(
        id: 1,
        produtoId: 'hortifruti-maca',
        quantidade: Quantidade(6),
        comprado: true,
      ),
    );
    expect(original.comprado, isFalse);
  });
}
