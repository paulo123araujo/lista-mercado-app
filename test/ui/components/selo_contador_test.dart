import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/ui/components/selo_contador.dart';
import 'package:lista_mercado/ui/tema/tema_app.dart';
import 'package:material_ui/material_ui.dart';

Widget _montar(Widget filho, {double escala = 1}) => MaterialApp(
  theme: temaApp(),
  home: MediaQuery(
    data: MediaQueryData(textScaler: TextScaler.linear(escala)),
    child: Scaffold(body: Center(child: filho)),
  ),
);

void main() {
  testWidgets('mostra o texto', (tester) async {
    await tester.pumpWidget(_montar(const SeloContador(texto: '3')));

    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('número grande alarga o selo', (tester) async {
    await tester.pumpWidget(_montar(const SeloContador(texto: '3')));
    final pequeno = tester.getSize(find.byType(SeloContador));

    await tester.pumpWidget(_montar(const SeloContador(texto: '999')));
    final grande = tester.getSize(find.byType(SeloContador));

    expect(pequeno.width, greaterThanOrEqualTo(28));
    expect(pequeno.height, greaterThanOrEqualTo(28));
    expect(grande.width, greaterThan(pequeno.width));
  });

  testWidgets('fonte ampliada não estoura', (tester) async {
    await tester.pumpWidget(
      _montar(const SeloContador(texto: '12'), escala: 2),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('continua pílula com fonte ampliada', (tester) async {
    await tester.pumpWidget(
      _montar(const SeloContador(texto: '12'), escala: 2),
    );

    final caixa = tester.widget<Container>(
      find.descendant(
        of: find.byType(SeloContador),
        matching: find.byType(Container),
      ),
    );
    final decoracao = caixa.decoration! as ShapeDecoration;
    expect(decoracao.shape, isA<StadiumBorder>());
  });
}
