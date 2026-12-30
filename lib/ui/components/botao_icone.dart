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
    this.largura = lado,
    super.key,
  });

  static const double lado = 48;

  final IconData icone;
  final String rotulo;
  final VoidCallback aoTocar;
  final Color cor;

  /// Largura da área de toque; a altura é sempre [lado]. Use
  /// `double.infinity` para ocupar o espaço dado pelo pai.
  final double largura;

  @override
  Widget build(BuildContext context) {
    // um só nó para o leitor de tela: rótulo + botão + ação de toque
    return MergeSemantics(
      child: Semantics(
        label: rotulo,
        child: IconButton(
          onPressed: aoTocar,
          icon: Icon(icone, size: IconesApp.tamanho, color: cor),
          padding: EdgeInsets.zero,
          constraints: BoxConstraints.tightFor(width: largura, height: lado),
          style: const ButtonStyle(
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
        ),
      ),
    );
  }
}
