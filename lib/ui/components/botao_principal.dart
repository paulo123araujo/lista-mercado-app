import 'package:lista_mercado/ui/tema/cores_app.dart';
import 'package:lista_mercado/ui/tema/textos_app.dart';
import 'package:material_ui/material_ui.dart';

/// Botão de largura total para a ação principal da tela.
/// Com [aoTocar] nulo, fica desabilitado e esmaecido.
class BotaoPrincipal extends StatelessWidget {
  const new({required this.rotulo, required this.aoTocar, super.key});

  final String rotulo;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: aoTocar == null ? 0.45 : 1,
      child: SizedBox(
        width: double.infinity,
        child: Material(
          color: CoresApp.acao,
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: Semantics(
            button: true,
            enabled: aoTocar != null,
            child: InkWell(
              onTap: aoTocar,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 58),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  child: Center(
                    widthFactor: 1,
                    child: Text(
                      rotulo,
                      textAlign: TextAlign.center,
                      style: TextosApp.botao.copyWith(
                        color: CoresApp.textoSobreAcao,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
