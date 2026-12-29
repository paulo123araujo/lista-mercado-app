import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/ui/components/miniatura_categoria.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/montar_componente.dart';

void main() {
  testWidgets('tem 38 por 38', (tester) async {
    await tester.pumpWidget(
      montarComponente(
        const Center(
          child: MiniaturaCategoria(
            fundo: Color(0xFFCFE8AE),
            ilustracao: ilustracaoDeTeste,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.getSize(find.byType(MiniaturaCategoria)), const Size(38, 38));
  });
}
