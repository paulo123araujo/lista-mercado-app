import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/ui/components/campo_data.dart';
import 'package:lista_mercado/ui/components/campo_rotulado.dart';
import 'package:lista_mercado/ui/tema/tema_app.dart';
import 'package:material_ui/material_ui.dart';

Widget _montar(Widget filho) => MaterialApp(
  theme: temaApp(),
  home: Scaffold(body: filho),
);

CampoData _campo({String? texto, VoidCallback? aoTocar}) => CampoData(
  rotulo: 'Data de previsão',
  dica: 'Sem data',
  texto: texto,
  aoTocar: aoTocar ?? () {},
);

void main() {
  testWidgets('sem texto mostra a dica e o rótulo', (tester) async {
    await tester.pumpWidget(_montar(_campo()));

    expect(find.text('Data de previsão'), findsOneWidget);
    expect(find.text('Sem data'), findsOneWidget);
  });

  testWidgets('com texto mostra o texto e não a dica', (tester) async {
    await tester.pumpWidget(_montar(_campo(texto: 'qua., 30 de dezembro')));

    expect(find.text('qua., 30 de dezembro'), findsOneWidget);
    expect(find.text('Sem data'), findsNothing);
  });

  testWidgets('toque chama aoTocar', (tester) async {
    var toques = 0;
    await tester.pumpWidget(_montar(_campo(aoTocar: () => toques++)));

    await tester.tap(find.text('Sem data'));

    expect(toques, 1);
  });

  testWidgets('leitor de tela vê um botão com o rótulo', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_montar(_campo()));

    expect(
      tester.getSemantics(find.bySemanticsLabel(RegExp('Data de previsão'))),
      isSemantics(isButton: true, hasTapAction: true),
    );
    handle.dispose();
  });

  testWidgets('texto alinha com o do CampoRotulado (mesma tela)', (
    tester,
  ) async {
    await tester.pumpWidget(
      _montar(
        Column(
          children: [
            CampoRotulado(
              rotulo: 'Nome',
              dica: 'Dica do nome',
              aoMudar: (_) {},
            ),
            _campo(),
          ],
        ),
      ),
    );

    final noCampoDeTexto = tester.getTopLeft(find.text('Dica do nome')).dx;
    final noCampoDeData = tester.getTopLeft(find.text('Sem data')).dx;
    expect(noCampoDeData, moreOrLessEquals(noCampoDeTexto, epsilon: 0.5));
  });
}
