import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// Ilustração decorativa (asset SVG), fora da leitura de tela: o nome do
/// que ela mostra já está escrito ao lado.
class Ilustracao extends StatelessWidget {
  const new({required this.caminho, required this.tamanho, super.key});

  final String caminho;
  final double tamanho;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SvgPicture.asset(caminho, width: tamanho, height: tamanho),
    );
  }
}
