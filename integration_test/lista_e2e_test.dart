import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lista_mercado/app/app.dart';
import 'package:lista_mercado/app/flavor.dart';
import 'package:lista_mercado/app/providers.dart';
import 'package:material_ui/material_ui.dart';

const _lista = 'Lista E2E';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('monta, salva e edita uma lista pelo catálogo', (tester) async {
    final semantica = tester.ensureSemantics();
    Future<void> tocar(Finder alvo) async {
      await tester.tap(alvo);
      await tester.pumpAndSettle();
    }

    await tester.pumpWidget(
      ProviderScope(
        overrides: [flavorProvider.overrideWithValue(Flavor.dev)],
        child: const ListaMercadoApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Minhas listas'), findsOneWidget);

    // montar: Hortifruti → Maçã x2
    await tocar(find.text('Nova lista'));
    await tocar(find.text('Hortifruti'));
    await tocar(find.text('Adicionar').first);
    await tocar(find.bySemanticsLabel('Aumentar Maçã'));
    expect(find.text('2'), findsWidgets);
    await tocar(find.bySemanticsLabel('Voltar'));
    expect(find.text('2'), findsWidgets); // selo da categoria e total

    // revisar e salvar
    await tocar(find.bySemanticsLabel('Revisar a lista'));
    expect(find.text('qtd: 2'), findsOneWidget);
    await tocar(find.text('Confirmar'));
    await tester.enterText(find.byType(TextField), _lista);
    await tester.pump();
    await tocar(find.text('Salvar'));
    expect(find.text(_lista), findsOneWidget);
    expect(find.text('2 itens'), findsOneWidget);

    // abrir e marcar
    await tocar(find.text(_lista));
    await tocar(find.text('Maçã · qtd: 2'));

    // editar: diminuir a maçã para 1
    await tocar(find.text('Editar'));
    expect(find.text('Editar lista'), findsOneWidget);
    await tocar(find.text('Hortifruti'));
    await tocar(find.bySemanticsLabel('Diminuir Maçã'));
    await tocar(find.bySemanticsLabel('Voltar'));
    await tocar(find.bySemanticsLabel('Revisar a lista'));
    await tocar(find.text('Confirmar'));
    expect(find.text('Confirme o nome e a data'), findsOneWidget);
    await tocar(find.text('Salvar'));

    // de volta na lista, com a maçã ainda marcada
    final linha = find.ancestor(
      of: find.text('Maçã · qtd: 1'),
      matching: find.byType(CheckboxListTile),
    );
    expect(tester.widget<CheckboxListTile>(linha).value, isTrue);

    await tocar(find.bySemanticsLabel('Voltar'));
    expect(find.text('1 item'), findsOneWidget);
    expect(find.text('1 de 1 no carrinho'), findsOneWidget);
    semantica.dispose();
  });
}
