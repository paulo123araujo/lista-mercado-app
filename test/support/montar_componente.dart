import 'package:lista_mercado/ui/tema/tema_app.dart';
import 'package:material_ui/material_ui.dart';

/// Ilustração real usada nos testes de componentes.
const ilustracaoDeTeste = 'assets/ilustracoes/hortifruti-maca.svg';

/// Monta [filho] com o tema do app, centralizado e com [largura] fixa.
Widget montarComponente(Widget filho, {double largura = 390}) => MaterialApp(
  theme: temaApp(),
  home: Scaffold(
    body: Center(
      child: SizedBox(width: largura, child: filho),
    ),
  ),
);
