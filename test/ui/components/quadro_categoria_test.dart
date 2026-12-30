import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/ui/components/quadro_categoria.dart';
import 'package:lista_mercado/ui/components/selo_contador.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/montar_componente.dart';

QuadroCategoria _quadro({String? contador, VoidCallback? aoTocar}) =>
    QuadroCategoria(
      nome: 'Hortifruti',
      fundo: const Color(0xFFCFE8AE),
      ilustracao: ilustracaoDeTeste,
      contador: contador,
      aoTocar: aoTocar ?? () {},
    );

void main() {
  testWidgets('mostra o nome; selo só com contador', (tester) async {
    await tester.pumpWidget(montarComponente(_quadro(), largura: 110));
    await tester.pumpAndSettle();
    expect(find.text('Hortifruti'), findsOneWidget);
    expect(find.byType(SeloContador), findsNothing);

    await tester.pumpWidget(
      montarComponente(_quadro(contador: '3'), largura: 110),
    );
    await tester.pumpAndSettle();
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('toque chama aoTocar; leitor de tela vê um botão', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    var toques = 0;
    await tester.pumpWidget(
      montarComponente(_quadro(aoTocar: () => toques++), largura: 110),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Hortifruti'));
    expect(toques, 1);
    expect(
      tester.getSemantics(find.bySemanticsLabel(RegExp('Hortifruti'))),
      isSemantics(isButton: true, hasTapAction: true),
    );
    handle.dispose();
  });
}
