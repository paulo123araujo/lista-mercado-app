import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/ui/components/ilustracao.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/montar_componente.dart';

void main() {
  testWidgets('desenha o SVG no tamanho dado', (tester) async {
    await tester.pumpWidget(
      montarComponente(
        const Center(
          child: Ilustracao(caminho: ilustracaoDeTeste, tamanho: 68),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SvgPicture), findsOneWidget);
    expect(tester.getSize(find.byType(Ilustracao)), const Size(68, 68));
  });

  testWidgets('fica fora da leitura de tela', (tester) async {
    await tester.pumpWidget(
      montarComponente(
        const Center(
          child: Ilustracao(caminho: ilustracaoDeTeste, tamanho: 68),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.ancestor(
        of: find.byType(SvgPicture),
        matching: find.byType(ExcludeSemantics),
      ),
      findsWidgets,
    );
  });
}
