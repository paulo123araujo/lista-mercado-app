import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/features/lista/view/concluida_page.dart';
import 'package:lista_mercado/ui/tema/tema_app.dart';
import 'package:material_ui/material_ui.dart';

/// Início com um botão que abre a "Lista concluída!".
Future<void> _abrir(WidgetTester tester, {required bool leitorDeTela}) async {
  await tester.pumpWidget(
    MaterialApp(
      theme: temaApp(),
      builder: (context, filho) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(accessibleNavigation: leitorDeTela),
        child: filho!,
      ),
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const ConcluidaPage(nome: 'Feira'),
            ),
          ),
          child: const Text('abrir'),
        ),
      ),
    ),
  );
  await tester.tap(find.text('abrir'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('volta ao início sozinha depois de um instante', (tester) async {
    await _abrir(tester, leitorDeTela: false);
    expect(find.text('Lista concluída!'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('Lista concluída!'), findsNothing);
  });

  testWidgets('com leitor de tela, fica tempo para ser lida', (tester) async {
    await _abrir(tester, leitorDeTela: true);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Lista concluída!'), findsOneWidget);

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text('Lista concluída!'), findsNothing);
  });
}
