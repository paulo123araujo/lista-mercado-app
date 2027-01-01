import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/app/providers.dart';
import 'package:lista_mercado/features/lista/view/categorias_page.dart';
import 'package:lista_mercado/features/lista/view/produtos_page.dart';
import 'package:lista_mercado/ui/components/cartao_produto.dart';
import 'package:lista_mercado/ui/tema/tema_app.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/fake_lista_repository.dart';
import '../../../support/logger_em_memoria.dart';

Future<void> _montar(
  WidgetTester tester,
  Widget tela, {
  double escala = 1,
}) async {
  // tela de celular comum: 1080×2340 px a 2,75
  tester.view
    ..physicalSize = const Size(1080, 2340)
    ..devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  final repo = FakeListaRepository();
  addTearDown(repo.fechar);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        listaRepositoryProvider.overrideWithValue(repo),
        logger5WsProvider.overrideWithValue(LoggerEmMemoria()),
      ],
      child: MaterialApp(
        theme: temaApp(),
        home: MediaQuery(
          data: MediaQueryData(
            size: const Size(1080 / 2.75, 2340 / 2.75),
            textScaler: TextScaler.linear(escala),
          ),
          child: tela,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final escala in [1.0, 1.5]) {
    testWidgets('categorias sem estouro (fonte x$escala)', (tester) async {
      await _montar(tester, const CategoriasPage(), escala: escala);

      expect(tester.takeException(), isNull);
    });

    testWidgets('produtos sem estouro (fonte x$escala)', (tester) async {
      await _montar(
        tester,
        const ProdutosPage(categoriaId: 'frios-e-laticinios'),
        escala: escala,
      );

      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('outra categoria abre sem a busca anterior', (tester) async {
    await _montar(tester, const CategoriasPage());
    await tester.tap(find.text('Hortifruti'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Voltar'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Padaria'));
    // já no primeiro quadro em que a tela de produtos existe
    while (find.byType(ProdutosPage).evaluate().isEmpty) {
      await tester.pump();
    }

    expect(find.text('Pão francês'), findsOneWidget);
  });

  testWidgets('busca por produto acha a categoria e abre já filtrada', (
    tester,
  ) async {
    await _montar(tester, const CategoriasPage());
    await tester.enterText(find.byType(TextField), 'bombom');
    await tester.pumpAndSettle();

    expect(find.text('Açougue'), findsOneWidget);
    expect(find.text('Doces e salgadinhos'), findsOneWidget);
    expect(find.text('Hortifruti'), findsNothing);

    await tester.tap(find.text('Açougue'));
    await tester.pumpAndSettle();

    expect(find.widgetWithText(TextField, 'bombom'), findsOneWidget);
    expect(find.text('Bombom de alcatra'), findsOneWidget);
    expect(find.byType(CartaoProduto), findsOneWidget);
  });
}
