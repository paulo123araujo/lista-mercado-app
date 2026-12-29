import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/ui/components/campo_rotulado.dart';
import 'package:lista_mercado/ui/tema/tema_app.dart';
import 'package:material_ui/material_ui.dart';

Widget _montar(Widget filho) => MaterialApp(
  theme: temaApp(),
  home: Scaffold(body: filho),
);

void main() {
  testWidgets('mostra o rótulo e repassa o texto', (tester) async {
    String? recebido;
    await tester.pumpWidget(
      _montar(
        CampoRotulado(rotulo: 'Nome da lista', aoMudar: (t) => recebido = t),
      ),
    );

    expect(find.text('Nome da lista'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Feira');

    expect(recebido, 'Feira');
  });

  testWidgets('usa o controller dado', (tester) async {
    final controller = TextEditingController(text: 'Feira');
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _montar(
        CampoRotulado(
          rotulo: 'Nome da lista',
          aoMudar: (_) {},
          controller: controller,
        ),
      ),
    );

    expect(find.text('Feira'), findsOneWidget);
  });

  testWidgets('rótulo associado ao campo', (tester) async {
    await tester.pumpWidget(
      _montar(CampoRotulado(rotulo: 'Nome da lista', aoMudar: (_) {})),
    );

    expect(find.bySemanticsLabel('Nome da lista'), findsOneWidget);
  });
}
