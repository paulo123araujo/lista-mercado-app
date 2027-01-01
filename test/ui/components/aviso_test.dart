import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/ui/components/aviso.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/montar_componente.dart';

void main() {
  testWidgets('um aviso novo toma o lugar do anterior', (tester) async {
    var n = 0;
    await tester.pumpWidget(
      montarComponente(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => mostrarAviso(context, 'Aviso ${++n}'),
            child: const Text('avisar'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('avisar'));
    await tester.pumpAndSettle();
    expect(find.text('Aviso 1'), findsOneWidget);

    await tester.tap(find.text('avisar'));
    await tester.pumpAndSettle();
    expect(find.text('Aviso 1'), findsNothing);
    expect(find.text('Aviso 2'), findsOneWidget);
  });
}
