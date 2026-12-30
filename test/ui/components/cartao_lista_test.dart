import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/ui/components/cartao_lista.dart';
import 'package:lista_mercado/ui/tema/tema_app.dart';
import 'package:material_ui/material_ui.dart';

Widget _montar(Widget filho, {double largura = 390, double escala = 1}) =>
    MaterialApp(
      theme: temaApp(),
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(escala)),
        child: Scaffold(
          body: Center(
            child: SizedBox(width: largura, child: filho),
          ),
        ),
      ),
    );

CartaoLista _cartao({
  String titulo = 'Compras da semana',
  VoidCallback? aoTocar,
}) => CartaoLista(
  titulo: titulo,
  total: '22 itens',
  situacao: 'qua., 30 de dezembro',
  aoTocar: aoTocar ?? () {},
);

void main() {
  testWidgets('mostra título, total e situação', (tester) async {
    await tester.pumpWidget(_montar(_cartao()));

    expect(find.text('Compras da semana'), findsOneWidget);
    expect(find.text('22 itens'), findsOneWidget);
    expect(find.text('qua., 30 de dezembro'), findsOneWidget);
  });

  testWidgets('toque chama aoTocar', (tester) async {
    var toques = 0;
    await tester.pumpWidget(_montar(_cartao(aoTocar: () => toques++)));

    await tester.tap(find.byType(CartaoLista));

    expect(toques, 1);
  });

  testWidgets('leitor de tela vê um botão', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_montar(_cartao()));

    expect(
      tester.getSemantics(find.bySemanticsLabel(RegExp('Compras da semana'))),
      isSemantics(isButton: true, hasTapAction: true),
    );
    handle.dispose();
  });

  testWidgets('nome longo e fonte ampliada não estouram', (tester) async {
    await tester.pumpWidget(
      _montar(_cartao(titulo: 'Compras ' * 10), largura: 320, escala: 2),
    );

    expect(tester.takeException(), isNull);
    final cartao = tester.getRect(find.byType(CartaoLista));
    final total = tester.getRect(find.text('22 itens'));
    expect(cartao.contains(total.topLeft), isTrue, reason: '$total em $cartao');
    expect(
      cartao.contains(total.bottomRight - const Offset(0.1, 0.1)),
      isTrue,
      reason: '$total em $cartao',
    );
  });

  testWidgets('mostra as miniaturas dadas', (tester) async {
    await tester.pumpWidget(
      _montar(
        const CartaoLista(
          titulo: 'Feira',
          total: '2 itens',
          situacao: 'Sem data',
          aoTocar: _nada,
          miniaturas: [Text('m1'), Text('m2')],
        ),
      ),
    );

    expect(find.text('m1'), findsOneWidget);
    expect(find.text('m2'), findsOneWidget);
  });

  testWidgets('esmaecido fica com opacidade 0,65', (tester) async {
    await tester.pumpWidget(
      _montar(
        const CartaoLista(
          titulo: 'Feira',
          total: '2 itens',
          situacao: 'Concluída',
          aoTocar: _nada,
          esmaecido: true,
        ),
      ),
    );

    final opacidade = tester.widget<Opacity>(
      find.descendant(
        of: find.byType(CartaoLista),
        matching: find.byType(Opacity),
      ),
    );
    expect(opacidade.opacity, 0.65);
  });
}

void _nada() {}
