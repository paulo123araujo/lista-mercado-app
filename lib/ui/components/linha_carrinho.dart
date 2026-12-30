import 'package:lista_mercado/ui/tema/cores_app.dart';
import 'package:lista_mercado/ui/tema/textos_app.dart';
import 'package:material_ui/material_ui.dart';

/// Linha da tela "No mercado": caixa de marcar, nome e quantidade. A linha
/// inteira alterna; marcado, o texto fica riscado e cinza.
class LinhaCarrinho extends StatelessWidget {
  const new({
    required this.nome,
    required this.quantidade,
    required this.marcado,
    required this.aoAlternar,
    super.key,
  });

  final String nome;
  final String quantidade;
  final bool marcado;
  final VoidCallback aoAlternar;

  @override
  Widget build(BuildContext context) {
    final cor = marcado ? CoresApp.textoApoio : CoresApp.texto;
    return MergeSemantics(
      child: InkWell(
        onTap: aoAlternar,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Row(
            spacing: 14,
            children: [
              SizedBox.square(
                dimension: 28,
                child: Transform.scale(
                  scale: 28 / 18,
                  child: Checkbox(
                    value: marcado,
                    onChanged: (_) => aoAlternar(),
                    activeColor: CoresApp.sucesso,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  nome,
                  style: TextosApp.corpo.copyWith(
                    color: cor,
                    decoration: marcado ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
              Text(quantidade, style: TextosApp.apoio.copyWith(color: cor)),
            ],
          ),
        ),
      ),
    );
  }
}
