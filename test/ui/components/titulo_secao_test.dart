import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/ui/components/titulo_secao.dart';
import 'package:lista_mercado/ui/tema/tema_app.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('mostra o texto entre duas linhas', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: temaApp(),
        home: const Scaffold(body: TituloSecao(texto: 'Padaria')),
      ),
    );

    expect(find.text('Padaria'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(TituloSecao),
        matching: find.byType(Divider),
      ),
      findsNWidgets(2),
    );
  });

  testWidgets('leitor de tela vê um cabeçalho', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        theme: temaApp(),
        home: const Scaffold(body: TituloSecao(texto: 'Padaria')),
      ),
    );

    expect(
      tester.getSemantics(find.text('Padaria')),
      isSemantics(label: 'Padaria', isHeader: true),
    );
    handle.dispose();
  });

  testWidgets('texto longo não estoura em 320 px', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: temaApp(),
        home: Scaffold(
          body: SizedBox(
            width: 320,
            child: TituloSecao(texto: 'Produtos de limpeza ' * 4),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
