import 'package:lista_mercado/ui/tema/cores_app.dart';
import 'package:lista_mercado/ui/tema/icones_app.dart';
import 'package:lista_mercado/ui/tema/textos_app.dart';
import 'package:material_ui/material_ui.dart';

/// Tema do Material montado a partir dos valores do app, para que os
/// widgets do Material (texto, campos, checkbox) sigam o design.
ThemeData temaApp() {
  const borda = OutlineInputBorder(
    borderRadius: BorderRadius.all(Radius.circular(16)),
    borderSide: BorderSide(color: CoresApp.bordaCampo, width: 2),
  );

  return ThemeData(
    fontFamily: 'Figtree',
    scaffoldBackgroundColor: CoresApp.fundo,
    colorScheme: const ColorScheme.light(
      primary: CoresApp.acao,
      secondary: CoresApp.acao,
      onSecondary: CoresApp.textoSobreAcao,
      onSurface: CoresApp.texto,
    ),
    textTheme: const TextTheme(
      displaySmall: TextosApp.tituloGrande,
      headlineMedium: TextosApp.titulo,
      titleLarge: TextosApp.subtitulo,
      bodyLarge: TextosApp.corpo,
      labelLarge: TextosApp.botao,
      bodyMedium: TextosApp.apoio,
      labelMedium: TextosApp.legenda,
    ).apply(bodyColor: CoresApp.texto, displayColor: CoresApp.texto),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (estados) =>
            estados.contains(WidgetState.selected) ? CoresApp.sucesso : null,
      ),
    ),
    inputDecorationTheme: const InputDecorationTheme(
      border: borda,
      enabledBorder: borda,
      focusedBorder: borda,
    ),
    iconTheme: const IconThemeData(
      size: IconesApp.tamanho,
      color: CoresApp.texto,
    ),
  );
}
