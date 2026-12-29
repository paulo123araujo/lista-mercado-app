import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/ui/components/botao_icone.dart';
import 'package:lista_mercado/ui/tema/icones_app.dart';
import 'package:lista_mercado/ui/tema/tema_app.dart';
import 'package:material_ui/material_ui.dart';

Widget _montar(Widget filho) => MaterialApp(
  theme: temaApp(),
  home: Scaffold(body: Center(child: filho)),
);

void main() {
  testWidgets('chama aoTocar ao tocar', (tester) async {
    var toques = 0;
    await tester.pumpWidget(
      _montar(
        BotaoIcone(
          icone: IconesApp.voltar,
          rotulo: 'Voltar',
          aoTocar: () => toques++,
        ),
      ),
    );

    await tester.tap(find.byType(BotaoIcone));

    expect(toques, 1);
  });

  testWidgets('anuncia o rótulo', (tester) async {
    await tester.pumpWidget(
      _montar(
        BotaoIcone(icone: IconesApp.voltar, rotulo: 'Voltar', aoTocar: () {}),
      ),
    );

    expect(find.bySemanticsLabel('Voltar'), findsOneWidget);
  });

  testWidgets('leitor de tela vê um botão acionável e focável', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _montar(
        BotaoIcone(icone: IconesApp.voltar, rotulo: 'Voltar', aoTocar: () {}),
      ),
    );

    expect(
      tester.getSemantics(find.bySemanticsLabel('Voltar')),
      isSemantics(
        isButton: true,
        hasTapAction: true,
        isFocusable: true,
        hasEnabledState: true,
        isEnabled: true,
        label: 'Voltar',
      ),
    );
    handle.dispose();
  });

  testWidgets('alvo de toque cumpre o mínimo do Android', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _montar(
        BotaoIcone(
          icone: IconesApp.diminuir,
          rotulo: 'Diminuir',
          aoTocar: () {},
        ),
      ),
    );

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    handle.dispose();
  });
}
