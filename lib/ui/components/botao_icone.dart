import 'package:lista_mercado/ui/tema/cores_app.dart';
import 'package:lista_mercado/ui/tema/icones_app.dart';
import 'package:material_ui/material_ui.dart';

/// Botão só de ícone, com área de toque de 48×48 e rótulo acessível.
class BotaoIcone extends StatelessWidget {
  const new({
    required this.icone,
    required this.rotulo,
    required this.aoTocar,
    this.cor = CoresApp.texto,
    super.key,
  });

  static const double lado = 48;

  final IconData icone;
  final String rotulo;
  final VoidCallback aoTocar;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: rotulo,
      excludeSemantics: true,
      child: Tooltip(
        message: rotulo,
        child: InkResponse(
          onTap: aoTocar,
          radius: lado / 2,
          child: SizedBox.square(
            dimension: lado,
            child: Icon(icone, size: IconesApp.tamanho, color: cor),
          ),
        ),
      ),
    );
  }
}
