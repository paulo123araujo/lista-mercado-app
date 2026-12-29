import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/ui/components/campo_com_acao.dart';
import 'package:material_ui/material_ui.dart';

Widget _montar(Future<bool> Function(String) aoConfirmar) => MaterialApp(
  home: Scaffold(
    body: CampoComAcao(
      rotulo: 'Novo item',
      icone: Icons.add,
      chaveAcao: const Key('acao'),
      aoConfirmar: aoConfirmar,
    ),
  ),
);

String _texto(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField)).controller!.text;

void main() {
  testWidgets('limpa o campo quando aoConfirmar retorna true', (tester) async {
    String? recebido;
    await tester.pumpWidget(
      _montar((t) async {
        recebido = t;
        return true;
      }),
    );

    await tester.enterText(find.byType(TextField), 'Arroz');
    await tester.tap(find.byKey(const Key('acao')));
    await tester.pumpAndSettle();

    expect(recebido, 'Arroz');
    expect(_texto(tester), isEmpty);
  });

  testWidgets('mantém o texto quando aoConfirmar retorna false', (
    tester,
  ) async {
    await tester.pumpWidget(_montar((_) async => false));

    await tester.enterText(find.byType(TextField), '  ');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    expect(_texto(tester), '  ');
  });
}
