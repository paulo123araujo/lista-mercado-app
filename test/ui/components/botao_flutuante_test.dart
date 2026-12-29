import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/ui/components/botao_flutuante.dart';
import 'package:lista_mercado/ui/tema/icones_app.dart';
import 'package:lista_mercado/ui/tema/tema_app.dart';
import 'package:material_ui/material_ui.dart';

Widget _montar(Widget filho, {double largura = 390}) => MaterialApp(
  theme: temaApp(),
  home: Scaffold(
    body: Center(
      child: SizedBox(
        width: largura,
        child: Align(alignment: Alignment.centerRight, child: filho),
      ),
    ),
  ),
);

void main() {
  testWidgets('mostra ícone e rótulo e chama aoTocar', (tester) async {
    var toques = 0;
    await tester.pumpWidget(
      _montar(
        BotaoFlutuante(
          icone: IconesApp.compras,
          rotulo: 'Ir às compras',
          aoTocar: () => toques++,
        ),
      ),
    );

    expect(find.byIcon(IconesApp.compras), findsOneWidget);
    await tester.tap(find.text('Ir às compras'));

    expect(toques, 1);
  });

  testWidgets('altura mínima 62', (tester) async {
    await tester.pumpWidget(
      _montar(
        BotaoFlutuante(
          icone: IconesApp.adicionar,
          rotulo: 'Nova lista',
          aoTocar: () {},
        ),
      ),
    );

    expect(
      tester.getSize(find.byType(BotaoFlutuante)).height,
      greaterThanOrEqualTo(62),
    );
  });

  testWidgets('rótulo longo não estoura em 320 px', (tester) async {
    await tester.pumpWidget(
      _montar(
        BotaoFlutuante(
          icone: IconesApp.comprarNovamente,
          rotulo: 'Comprar novamente ' * 3,
          aoTocar: () {},
        ),
        largura: 320,
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('leitor de tela vê um botão', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _montar(
        BotaoFlutuante(
          icone: IconesApp.compras,
          rotulo: 'Ir às compras',
          aoTocar: () {},
        ),
      ),
    );

    expect(
      tester.getSemantics(find.bySemanticsLabel('Ir às compras')),
      isSemantics(isButton: true, hasTapAction: true, label: 'Ir às compras'),
    );
    handle.dispose();
  });
}
