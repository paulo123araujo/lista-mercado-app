import 'package:lista_mercado/ui/components/ilustracao.dart';
import 'package:material_ui/material_ui.dart';

/// Quadradinho com a ilustração de uma categoria (cartão da tela inicial).
class MiniaturaCategoria extends StatelessWidget {
  const new({required this.fundo, required this.ilustracao, super.key});

  final Color fundo;
  final String ilustracao;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fundo,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
      ),
      child: Ilustracao(caminho: ilustracao, tamanho: 30),
    );
  }
}
