import 'package:lista_mercado/ui/components/botao_icone.dart';
import 'package:lista_mercado/ui/tema/cores_app.dart';
import 'package:lista_mercado/ui/tema/icones_app.dart';
import 'package:lista_mercado/ui/tema/textos_app.dart';
import 'package:material_ui/material_ui.dart';

/// Botões − e + em volta de um texto de quantidade já formatado pela view
/// (ex.: `qtd: 2` ou `2`).
class ControleQuantidade extends StatelessWidget {
  const new({
    required this.texto,
    required this.aoDiminuir,
    required this.aoAumentar,
    required this.rotuloDiminuir,
    required this.rotuloAumentar,
    this.estilo = TextosApp.apoio,
    super.key,
  });

  final String texto;
  final VoidCallback aoDiminuir;
  final VoidCallback aoAumentar;
  final String rotuloDiminuir;
  final String rotuloAumentar;
  final TextStyle estilo;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        BotaoIcone(
          icone: IconesApp.diminuir,
          rotulo: rotuloDiminuir,
          aoTocar: aoDiminuir,
          cor: CoresApp.acao,
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 52),
          child: Text(
            texto,
            textAlign: TextAlign.center,
            style: estilo.copyWith(color: CoresApp.texto),
          ),
        ),
        BotaoIcone(
          icone: IconesApp.adicionar,
          rotulo: rotuloAumentar,
          aoTocar: aoAumentar,
          cor: CoresApp.acao,
        ),
      ],
    );
  }
}
