import 'package:lista_mercado/ui/tema/cores_app.dart';
import 'package:lista_mercado/ui/tema/textos_app.dart';
import 'package:material_ui/material_ui.dart';

/// Campo somente leitura com o [rotulo] acima, que mostra uma data já
/// formatada ([texto]) ou a [dica]. Quem abre o seletor é a View, em
/// [aoTocar].
class CampoData extends StatelessWidget {
  const new({
    required this.rotulo,
    required this.dica,
    required this.aoTocar,
    this.texto,
    super.key,
  });

  final String rotulo;
  final String dica;
  final VoidCallback aoTocar;
  final String? texto;

  @override
  Widget build(BuildContext context) {
    final valor = texto;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        ExcludeSemantics(
          child: Text(
            rotulo,
            style: TextosApp.apoio.copyWith(color: CoresApp.texto),
          ),
        ),
        Semantics(
          button: true,
          label: rotulo,
          child: Material(
            color: CoresApp.fundo,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(16)),
              side: BorderSide(color: CoresApp.bordaCampo, width: 2),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: aoTocar,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      valor ?? dica,
                      style: TextosApp.corpo.copyWith(
                        color: valor == null
                            ? CoresApp.textoApoio
                            : CoresApp.texto,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
