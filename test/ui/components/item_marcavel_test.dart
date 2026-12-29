import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/ui/components/item_marcavel.dart';
import 'package:material_ui/material_ui.dart';

Widget _montar(Widget filho) => MaterialApp(home: Scaffold(body: filho));

void main() {
  testWidgets('chama aoAlternar ao tocar', (tester) async {
    var alternou = false;
    await tester.pumpWidget(
      _montar(
        ItemMarcavel(
          titulo: 'Leite',
          marcado: false,
          aoAlternar: () => alternou = true,
        ),
      ),
    );

    await tester.tap(find.text('Leite'));

    expect(alternou, isTrue);
  });

  testWidgets('chama aoRemover ao arrastar', (tester) async {
    var removeu = false;
    await tester.pumpWidget(
      _montar(
        ItemMarcavel(
          titulo: 'Leite',
          marcado: false,
          aoAlternar: () {},
          aoRemover: () => removeu = true,
        ),
      ),
    );

    await tester.drag(find.text('Leite'), const Offset(-800, 0));
    await tester.pumpAndSettle();

    expect(removeu, isTrue);
  });

  testWidgets('sem aoRemover não permite arrastar', (tester) async {
    await tester.pumpWidget(
      _montar(ItemMarcavel(titulo: 'Leite', marcado: true, aoAlternar: () {})),
    );

    expect(find.byType(Dismissible), findsNothing);
  });
}
