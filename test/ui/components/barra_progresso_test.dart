import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/ui/components/barra_progresso.dart';
import 'package:lista_mercado/ui/tema/tema_app.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('limita o valor entre 0 e 1', () {
    expect(const BarraProgresso(valor: -0.5).valorLimitado, 0);
    expect(const BarraProgresso(valor: 1.7).valorLimitado, 1);
    expect(const BarraProgresso(valor: double.nan).valorLimitado, 0);
    expect(const BarraProgresso(valor: 0.4).valorLimitado, 0.4);
  });

  testWidgets('preenche a fração do valor', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: temaApp(),
        home: const Scaffold(
          body: Center(
            child: SizedBox(width: 300, child: BarraProgresso(valor: 0.5)),
          ),
        ),
      ),
    );

    expect(tester.getSize(find.byKey(const Key('preenchimento'))).width, 150);
  });

  testWidgets('com rótulo, o leitor de tela ouve rótulo e porcentagem', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        theme: temaApp(),
        home: const Scaffold(
          body: BarraProgresso(valor: 0.5, rotulo: 'Progresso das compras'),
        ),
      ),
    );

    expect(
      tester.getSemantics(find.byType(BarraProgresso)),
      isSemantics(label: 'Progresso das compras', value: '50%'),
    );
    handle.dispose();
  });
}
