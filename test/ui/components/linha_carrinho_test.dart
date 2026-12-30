import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/ui/components/linha_carrinho.dart';
import 'package:lista_mercado/ui/tema/cores_app.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/montar_componente.dart';

Widget _linha({required bool marcado, VoidCallback? aoAlternar}) =>
    montarComponente(
      LinhaCarrinho(
        nome: 'Maçã',
        quantidade: 'qtd: 6',
        marcado: marcado,
        aoAlternar: aoAlternar ?? () {},
      ),
    );

void main() {
  testWidgets('mostra nome e quantidade; toque em qualquer ponto alterna', (
    tester,
  ) async {
    var toques = 0;
    await tester.pumpWidget(_linha(marcado: false, aoAlternar: () => toques++));

    expect(find.text('Maçã'), findsOneWidget);
    expect(find.text('qtd: 6'), findsOneWidget);
    await tester.tap(find.text('qtd: 6'));
    await tester.tap(find.byType(Checkbox));

    expect(toques, 2);
  });

  testWidgets('marcado: nome riscado e cinza', (tester) async {
    await tester.pumpWidget(_linha(marcado: true));

    final estilo = tester.widget<Text>(find.text('Maçã')).style!;
    expect(estilo.decoration, TextDecoration.lineThrough);
    expect(estilo.color, CoresApp.textoApoio);
  });

  testWidgets('leitor de tela vê o estado marcado', (tester) async {
    final handle = tester.ensureSemantics();
    for (final marcado in [false, true]) {
      await tester.pumpWidget(_linha(marcado: marcado));

      expect(
        tester.getSemantics(find.bySemanticsLabel(RegExp('Maçã'))),
        isSemantics(hasCheckedState: true, isChecked: marcado),
      );
    }
    handle.dispose();
  });
}
