import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/ui/components/linha_item.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/montar_componente.dart';

void main() {
  testWidgets('mostra nome e o widget do fim, com altura mínima 56', (
    tester,
  ) async {
    await tester.pumpWidget(
      montarComponente(
        const LinhaItem(
          fundo: Color(0xFFCFE8AE),
          ilustracao: ilustracaoDeTeste,
          nome: 'Maçã',
          fim: Text('qtd: 6'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Maçã'), findsOneWidget);
    expect(find.text('qtd: 6'), findsOneWidget);
    expect(
      tester.getSize(find.byType(LinhaItem)).height,
      greaterThanOrEqualTo(56),
    );
  });
}
