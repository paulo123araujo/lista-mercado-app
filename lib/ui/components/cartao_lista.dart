import 'package:lista_mercado/ui/tema/cores_app.dart';
import 'package:lista_mercado/ui/tema/textos_app.dart';
import 'package:material_ui/material_ui.dart';

/// Cartão de uma lista na tela inicial: título e total na primeira linha,
/// situação na segunda. Os textos chegam prontos.
class CartaoLista extends StatelessWidget {
  const new({
    required this.titulo,
    required this.total,
    required this.situacao,
    required this.aoTocar,
    this.miniaturas = const [],
    this.esmaecido = false,
    super.key,
  });

  final String titulo;
  final String total;
  final String situacao;
  final VoidCallback aoTocar;

  /// Até 3 miniaturas das categorias, ao lado da situação.
  final List<Widget> miniaturas;

  /// Cartão apagado (lista concluída): fundo cinza e opacidade 0,65.
  final bool esmaecido;

  @override
  Widget build(BuildContext context) {
    final cartao = Material(
      color: esmaecido ? CoresApp.concluidaFundo : CoresApp.fundo,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(20)),
        side: BorderSide(
          color: esmaecido ? CoresApp.concluidaFundo : CoresApp.texto,
          width: 2,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: aoTocar,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  spacing: 12,
                  children: [
                    Expanded(
                      child: Text(
                        titulo,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextosApp.subtitulo.copyWith(
                          color: CoresApp.texto,
                        ),
                      ),
                    ),
                    Text(
                      total,
                      style: TextosApp.legenda.copyWith(color: CoresApp.texto),
                    ),
                  ],
                ),
                Row(
                  spacing: 12,
                  children: [
                    Expanded(
                      child: Text(
                        situacao,
                        style: TextosApp.apoio.copyWith(color: CoresApp.texto),
                      ),
                    ),
                    if (miniaturas.isNotEmpty)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 6,
                        children: miniaturas,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return esmaecido ? Opacity(opacity: 0.65, child: cartao) : cartao;
  }
}
