import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lista_mercado/app/app.dart';
import 'package:lista_mercado/app/flavor.dart';
import 'package:lista_mercado/app/providers.dart';
import 'package:material_ui/material_ui.dart';

const _nome = 'Leite E2E';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('adiciona, marca e remove um item', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [flavorProvider.overrideWithValue(Flavor.dev)],
        child: const ListaMercadoApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Lista (dev)'), findsOneWidget);

    await tester.enterText(find.byType(TextField), _nome);
    await tester.tap(find.byKey(const Key('adicionar')));
    await tester.pumpAndSettle();
    expect(find.text(_nome), findsOneWidget);

    await tester.tap(find.text(_nome));
    await tester.pumpAndSettle();
    final linha = find.ancestor(
      of: find.text(_nome),
      matching: find.byType(CheckboxListTile),
    );
    expect(tester.widget<CheckboxListTile>(linha).value, isTrue);

    await tester.drag(find.text(_nome), const Offset(-1000, 0));
    await tester.pumpAndSettle();
    expect(find.text(_nome), findsNothing);
  });
}
