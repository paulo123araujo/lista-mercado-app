import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/ui/components/botao_principal.dart';
import 'package:lista_mercado/ui/tema/tema_app.dart';
import 'package:material_ui/material_ui.dart';

Widget _montar(Widget filho, {double escala = 1}) => MaterialApp(
  theme: temaApp(),
  home: MediaQuery(
    data: MediaQueryData(textScaler: TextScaler.linear(escala)),
    child: Scaffold(
      body: Center(child: SizedBox(width: 390, child: filho)),
    ),
  ),
);

void main() {
  testWidgets('chama aoTocar', (tester) async {
    var toques = 0;
    await tester.pumpWidget(
      _montar(BotaoPrincipal(rotulo: 'Confirmar', aoTocar: () => toques++)),
    );

    await tester.tap(find.text('Confirmar'));

    expect(toques, 1);
  });

  testWidgets('desabilitado não chama e fica com opacidade 0,45', (
    tester,
  ) async {
    await tester.pumpWidget(
      _montar(const BotaoPrincipal(rotulo: 'Salvar', aoTocar: null)),
    );

    await tester.tap(find.text('Salvar'));
    final opacidade = tester.widget<Opacity>(
      find.descendant(
        of: find.byType(BotaoPrincipal),
        matching: find.byType(Opacity),
      ),
    );

    expect(opacidade.opacity, 0.45);
    expect(tester.takeException(), isNull);
  });

  testWidgets('ocupa a largura toda', (tester) async {
    await tester.pumpWidget(
      _montar(BotaoPrincipal(rotulo: 'Confirmar', aoTocar: () {})),
    );

    expect(tester.getSize(find.byType(BotaoPrincipal)).width, 390);
  });

  testWidgets('fonte ampliada não estoura', (tester) async {
    await tester.pumpWidget(
      _montar(
        BotaoPrincipal(rotulo: 'Confirmar a lista', aoTocar: () {}),
        escala: 2,
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('leitor de tela vê botão habilitado', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _montar(BotaoPrincipal(rotulo: 'Confirmar', aoTocar: () {})),
    );

    expect(
      tester.getSemantics(find.bySemanticsLabel('Confirmar')),
      isSemantics(
        isButton: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
        label: 'Confirmar',
      ),
    );
    handle.dispose();
  });

  testWidgets('leitor de tela vê botão desabilitado', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      _montar(const BotaoPrincipal(rotulo: 'Salvar', aoTocar: null)),
    );

    expect(
      tester.getSemantics(find.bySemanticsLabel('Salvar')),
      isSemantics(
        isButton: true,
        hasEnabledState: true,
        isEnabled: false,
        label: 'Salvar',
      ),
    );
    handle.dispose();
  });
}
