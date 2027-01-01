import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/ui/components/campo_busca.dart';
import 'package:lista_mercado/ui/tema/icones_app.dart';
import 'package:lista_mercado/ui/tema/tema_app.dart';
import 'package:material_ui/material_ui.dart';

Widget _montar(Widget filho) => MaterialApp(
  theme: temaApp(),
  home: Scaffold(body: filho),
);

void main() {
  testWidgets('repassa o texto digitado', (tester) async {
    String? recebido;
    await tester.pumpWidget(
      _montar(CampoBusca(dica: 'Buscar produto', aoMudar: (t) => recebido = t)),
    );

    await tester.enterText(find.byType(TextField), 'arroz');

    expect(recebido, 'arroz');
  });

  testWidgets('nasce com o texto inicial', (tester) async {
    await tester.pumpWidget(
      _montar(
        CampoBusca(dica: 'Buscar produto', aoMudar: (_) {}, inicial: 'leite'),
      ),
    );

    expect(find.text('leite'), findsOneWidget);
  });

  testWidgets('mostra a dica e o ícone de busca', (tester) async {
    await tester.pumpWidget(
      _montar(CampoBusca(dica: 'Buscar produto', aoMudar: (_) {})),
    );

    expect(find.text('Buscar produto'), findsOneWidget);
    expect(find.byIcon(IconesApp.buscar), findsOneWidget);
  });

  testWidgets('dica é o rótulo acessível', (tester) async {
    await tester.pumpWidget(
      _montar(CampoBusca(dica: 'Buscar produto', aoMudar: (_) {})),
    );

    expect(find.bySemanticsLabel('Buscar produto'), findsOneWidget);
  });
}
