import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/features/lista/domain/catalogo_gerado.dart';

void main() {
  test('16 categorias e ids únicos', () {
    final ids = [
      for (final c in catalogoPadrao.categorias) ...[
        c.id,
        for (final p in c.produtos) p.id,
      ],
    ];

    expect(catalogoPadrao.categorias, hasLength(16));
    expect(ids.toSet(), hasLength(ids.length));
  });
}
