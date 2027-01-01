import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/ui/components/erro_ao_carregar.dart';

import '../../support/montar_componente.dart';

void main() {
  testWidgets('mostra o texto e o botão chama aoTentar', (tester) async {
    var toques = 0;
    await tester.pumpWidget(
      montarComponente(
        ErroAoCarregar(
          texto: 'Não carregou',
          rotuloAcao: 'Tentar de novo',
          aoTentar: () => toques++,
        ),
      ),
    );

    expect(find.text('Não carregou'), findsOneWidget);
    await tester.tap(find.text('Tentar de novo'));
    expect(toques, 1);
  });
}
