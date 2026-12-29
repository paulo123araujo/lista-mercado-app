import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/ui/components/controle_quantidade.dart';
import 'package:lista_mercado/ui/tema/tema_app.dart';
import 'package:material_ui/material_ui.dart';

Widget _montar({VoidCallback? aoDiminuir, VoidCallback? aoAumentar}) =>
    MaterialApp(
      theme: temaApp(),
      home: Scaffold(
        body: Center(
          child: ControleQuantidade(
            texto: 'qtd: 2',
            aoDiminuir: aoDiminuir ?? () {},
            aoAumentar: aoAumentar ?? () {},
            rotuloDiminuir: 'Diminuir Maçã',
            rotuloAumentar: 'Aumentar Maçã',
          ),
        ),
      ),
    );

void main() {
  testWidgets('mostra o texto como recebido', (tester) async {
    await tester.pumpWidget(_montar());

    expect(find.text('qtd: 2'), findsOneWidget);
  });

  testWidgets('menos e mais chamam os callbacks', (tester) async {
    var menos = 0;
    var mais = 0;
    await tester.pumpWidget(
      _montar(aoDiminuir: () => menos++, aoAumentar: () => mais++),
    );

    await tester.tap(find.bySemanticsLabel('Diminuir Maçã'));
    await tester.tap(find.bySemanticsLabel('Aumentar Maçã'));

    expect(menos, 1);
    expect(mais, 1);
  });

  testWidgets('alvos de toque ok', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_montar());

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    handle.dispose();
  });
}
