import 'package:lista_mercado/ui/tema/cores_app.dart';
import 'package:lista_mercado/ui/tema/icones_app.dart';
import 'package:lista_mercado/ui/tema/textos_app.dart';
import 'package:material_ui/material_ui.dart';

/// Rodapé escuro com o total da lista e o botão de avançar.
/// Com [aoAvancar] nulo, o botão fica desabilitado e esmaecido.
class BarraTotal extends StatelessWidget {
  const new({
    required this.total,
    required this.rotulo,
    required this.rotuloAcao,
    required this.aoAvancar,
    super.key,
  });

  final String total;
  final String rotulo;
  final String rotuloAcao;
  final VoidCallback? aoAvancar;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: CoresApp.texto,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 16, 28),
          child: Row(
            children: [
              Expanded(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.end,
                  spacing: 8,
                  children: [
                    Text(
                      total,
                      style: TextosApp.titulo.copyWith(
                        color: CoresApp.textoSobreAcao,
                        height: 1,
                      ),
                    ),
                    Text(
                      rotulo,
                      style: TextosApp.apoio.copyWith(
                        color: CoresApp.textoSobreAcao,
                      ),
                    ),
                  ],
                ),
              ),
              Opacity(
                opacity: aoAvancar == null ? 0.45 : 1,
                child: Semantics(
                  button: true,
                  enabled: aoAvancar != null,
                  label: rotuloAcao,
                  excludeSemantics: true,
                  onTap: aoAvancar,
                  child: Material(
                    color: CoresApp.cabecalho,
                    shape: const StadiumBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: aoAvancar,
                      child: const SizedBox(
                        width: 72,
                        height: 52,
                        child: Icon(
                          IconesApp.avancar,
                          size: IconesApp.tamanho,
                          color: CoresApp.texto,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
