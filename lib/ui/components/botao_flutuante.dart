import 'package:lista_mercado/ui/tema/cores_app.dart';
import 'package:lista_mercado/ui/tema/icones_app.dart';
import 'package:lista_mercado/ui/tema/textos_app.dart';
import 'package:material_ui/material_ui.dart';

/// Pílula com ícone e rótulo, com sombra, que flutua sobre a tela.
/// Onde ela fica na tela é decisão da view.
class BotaoFlutuante extends StatelessWidget {
  const new({
    required this.icone,
    required this.rotulo,
    required this.aoTocar,
    this.fundo = CoresApp.acao,
    super.key,
  });

  final IconData icone;
  final String rotulo;
  final VoidCallback aoTocar;
  final Color fundo;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const ShapeDecoration(
        shape: StadiumBorder(),
        shadows: [
          BoxShadow(
            color: CoresApp.sombra,
            offset: Offset(0, 8),
            blurRadius: 20,
          ),
        ],
      ),
      child: Material(
        color: fundo,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: Semantics(
          button: true,
          enabled: true,
          child: InkWell(
            onTap: aoTocar,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 62),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 24, 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      icone,
                      size: IconesApp.tamanho,
                      color: CoresApp.textoSobreAcao,
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        rotulo,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextosApp.botao.copyWith(
                          color: CoresApp.textoSobreAcao,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
