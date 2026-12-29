import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/ui/components/barra_total.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/montar_componente.dart';

BarraTotal _barra({VoidCallback? aoAvancar}) => BarraTotal(
  total: '7',
  rotulo: 'itens na lista',
  rotuloAcao: 'Revisar a lista',
  aoAvancar: aoAvancar,
);

void main() {
  testWidgets('mostra total e rótulo; toque avança', (tester) async {
    var avancos = 0;
    await tester.pumpWidget(
      montarComponente(_barra(aoAvancar: () => avancos++)),
    );

    expect(find.text('7'), findsOneWidget);
    expect(find.text('itens na lista'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Revisar a lista'));

    expect(avancos, 1);
  });

  testWidgets('desabilitada: esmaecida e anunciada como desabilitada', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(montarComponente(_barra()));

    final opacidade = tester.widget<Opacity>(
      find.descendant(
        of: find.byType(BarraTotal),
        matching: find.byType(Opacity),
      ),
    );
    expect(opacidade.opacity, 0.45);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Revisar a lista')),
      isSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
    );
    handle.dispose();
  });
}
