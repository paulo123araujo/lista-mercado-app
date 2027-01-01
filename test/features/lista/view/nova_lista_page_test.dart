import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/app/providers.dart';
import 'package:lista_mercado/features/lista/view/nova_lista_page.dart';
import 'package:lista_mercado/features/lista/view/textos_lista.dart';
import 'package:lista_mercado/ui/tema/tema_app.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/fake_lista_repository.dart';
import '../../../support/logger_em_memoria.dart';

void main() {
  testWidgets('teclado não reabre depois de escolher a data', (tester) async {
    final repo = FakeListaRepository();
    addTearDown(repo.fechar);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          listaRepositoryProvider.overrideWithValue(repo),
          logger5WsProvider.overrideWithValue(LoggerEmMemoria()),
        ],
        child: MaterialApp(theme: temaApp(), home: const NovaListaPage()),
      ),
    );

    await tester.enterText(find.byType(TextField), 'Feira');
    expect(tester.testTextInput.isVisible, isTrue);

    await tester.tap(find.text('Sem data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('falha ao salvar avisa e mantém a tela', (tester) async {
    final repo = FakeListaRepository()..falha = StateError('banco');
    addTearDown(repo.fechar);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          listaRepositoryProvider.overrideWithValue(repo),
          logger5WsProvider.overrideWithValue(LoggerEmMemoria()),
        ],
        child: MaterialApp(theme: temaApp(), home: const NovaListaPage()),
      ),
    );

    await tester.enterText(find.byType(TextField), 'Feira');
    await tester.pump();
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();

    expect(find.text(textoErroAoSalvar), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Feira'), findsOneWidget);
  });
}
