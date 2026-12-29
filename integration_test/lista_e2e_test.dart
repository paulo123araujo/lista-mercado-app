import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lista_mercado/app/app.dart';
import 'package:lista_mercado/app/flavor.dart';
import 'package:lista_mercado/app/providers.dart';
import 'package:material_ui/material_ui.dart';

const _lista = 'Lista E2E';
const _item = 'Leite E2E';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('cria lista, adiciona, marca e remove item', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [flavorProvider.overrideWithValue(Flavor.dev)],
        child: const ListaMercadoApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Minhas listas'), findsOneWidget);

    await tester.tap(find.text('Nova lista'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), _lista);
    await tester.pump();
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    // a lista nova fica no topo; o nome pode repetir de execuções anteriores
    final cartao = find.text(_lista).first;
    expect(cartao, findsOneWidget);
    expect(find.text('0 itens').first, findsOneWidget);
    expect(find.text('Sem data').first, findsOneWidget);

    await tester.tap(cartao);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), _item);
    await tester.tap(find.byKey(const Key('adicionar')));
    await tester.pumpAndSettle();
    expect(find.text(_item), findsOneWidget);

    await tester.tap(find.text(_item));
    await tester.pumpAndSettle();
    final linha = find.ancestor(
      of: find.text(_item),
      matching: find.byType(CheckboxListTile),
    );
    expect(tester.widget<CheckboxListTile>(linha).value, isTrue);

    await tester.drag(find.text(_item), const Offset(-1000, 0));
    await tester.pumpAndSettle();
    expect(find.text(_item), findsNothing);

    await tester.tap(find.bySemanticsLabel('Voltar'));
    await tester.pumpAndSettle();
    expect(find.text('Minhas listas'), findsOneWidget);
    expect(find.text('0 itens').first, findsOneWidget);
  });
}
