import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/ui/tema/cores_app.dart';
import 'package:lista_mercado/ui/tema/tema_app.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('tema vem dos valores do app', () {
    final tema = temaApp();

    expect(tema.colorScheme.primary, CoresApp.acao);
    expect(tema.colorScheme.onSurface, CoresApp.texto);
    // sem as cores padrão do Material (verde-água) em secondary
    expect(tema.colorScheme.secondary, CoresApp.acao);
    expect(tema.colorScheme.onSecondary, CoresApp.textoSobreAcao);
    expect(tema.scaffoldBackgroundColor, CoresApp.fundo);
    expect(tema.textTheme.bodyLarge!.fontFamily, 'Figtree');
    expect(tema.textTheme.headlineMedium!.fontFamily, 'Gabarito');
  });

  test('checkbox marcado usa a cor de sucesso', () {
    final cor = temaApp().checkboxTheme.fillColor!.resolve({
      WidgetState.selected,
    });

    expect(cor, CoresApp.sucesso);
  });
}
