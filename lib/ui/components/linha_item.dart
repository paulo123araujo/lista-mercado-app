import 'package:lista_mercado/ui/components/ilustracao.dart';
import 'package:lista_mercado/ui/tema/cores_app.dart';
import 'package:lista_mercado/ui/tema/textos_app.dart';
import 'package:material_ui/material_ui.dart';

/// Linha de um item: quadradinho com a ilustração, nome e um widget no
/// [fim] (quantidade, controle etc.).
class LinhaItem extends StatelessWidget {
  const new({
    required this.fundo,
    required this.ilustracao,
    required this.nome,
    this.fim,
    super.key,
  });

  final Color fundo;
  final String ilustracao;
  final String nome;
  final Widget? fim;

  @override
  Widget build(BuildContext context) {
    final final_ = fim;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Row(
        spacing: 12,
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: fundo,
              borderRadius: const BorderRadius.all(Radius.circular(13)),
            ),
            child: Ilustracao(caminho: ilustracao, tamanho: 35),
          ),
          Expanded(
            child: Text(
              nome,
              style: TextosApp.corpo.copyWith(color: CoresApp.texto),
            ),
          ),
          ?final_,
        ],
      ),
    );
  }
}
