import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/ui/components/cartao_produto.dart';
import 'package:lista_mercado/ui/components/controle_quantidade.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/montar_componente.dart';

Widget _cartao({
  required int quantidade,
  double largura = 120,
  VoidCallback? aoAumentar,
  VoidCallback? aoDiminuir,
}) => montarComponente(
  largura: largura,
  CartaoProduto(
    nome: 'Maçã',
    fundo: const Color(0xFFCFE8AE),
    ilustracao: ilustracaoDeTeste,
    quantidade: quantidade,
    aoAumentar: aoAumentar ?? () {},
    aoDiminuir: aoDiminuir ?? () {},
    rotuloAumentar: 'Aumentar Maçã',
    rotuloDiminuir: 'Diminuir Maçã',
  ),
);

void main() {
  testWidgets('sem quantidade mostra Adicionar, que aumenta', (tester) async {
    var aumentos = 0;
    await tester.pumpWidget(
      _cartao(quantidade: 0, aoAumentar: () => aumentos++),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ControleQuantidade), findsNothing);
    await tester.tap(find.text('Adicionar'));

    expect(aumentos, 1);
  });

  testWidgets('com quantidade mostra o controle', (tester) async {
    var aumentos = 0;
    var reducoes = 0;
    await tester.pumpWidget(
      _cartao(
        quantidade: 2,
        aoAumentar: () => aumentos++,
        aoDiminuir: () => reducoes++,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Adicionar'), findsNothing);
    expect(find.text('2'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Aumentar Maçã'));
    await tester.tap(find.bySemanticsLabel('Diminuir Maçã'));

    expect(aumentos, 1);
    expect(reducoes, 1);
  });

  testWidgets('tocar no quadro também aumenta', (tester) async {
    var aumentos = 0;
    await tester.pumpWidget(
      _cartao(quantidade: 1, aoAumentar: () => aumentos++),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Maçã'));

    expect(aumentos, 1);
  });

  testWidgets('na largura da grade, o controle fica dentro do cartão', (
    tester,
  ) async {
    await tester.pumpWidget(_cartao(quantidade: 12, largura: 113.6));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final cartao = tester.getRect(find.byType(CartaoProduto));
    for (final rotulo in ['Aumentar Maçã', 'Diminuir Maçã']) {
      final botao = tester.getRect(find.bySemanticsLabel(rotulo));
      expect(cartao.contains(botao.topLeft), isTrue, reason: rotulo);
      expect(cartao.contains(botao.bottomRight - const Offset(1, 1)), isTrue);
    }
  });

  testWidgets('leitor de tela: Adicionar diz qual produto', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_cartao(quantidade: 0));
    await tester.pumpAndSettle();

    expect(
      tester.getSemantics(find.bySemanticsLabel('Aumentar Maçã')),
      isSemantics(isButton: true, hasTapAction: true),
    );
    expect(find.bySemanticsLabel('Adicionar'), findsNothing);
    handle.dispose();
  });
}
