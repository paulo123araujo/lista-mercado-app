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
    this.ocuparLargura = false,
    super.key,
  });

  final String texto;
  final VoidCallback aoDiminuir;
  final VoidCallback aoAumentar;
  final String rotuloDiminuir;
  final String rotuloAumentar;
  final TextStyle estilo;

  /// Divide a largura dada entre os dois botões, com o texto no meio
  /// encolhendo se preciso (cartões estreitos da grade de produtos).
  final bool ocuparLargura;

  @override
  Widget build(BuildContext context) {
    final texto = Text(
      this.texto,
      textAlign: TextAlign.center,
      maxLines: 1,
      style: estilo.copyWith(color: CoresApp.texto),
    );
    final menos = BotaoIcone(
      icone: IconesApp.diminuir,
      rotulo: rotuloDiminuir,
      aoTocar: aoDiminuir,
      cor: CoresApp.acao,
      largura: ocuparLargura ? double.infinity : BotaoIcone.lado,
    );
    final mais = BotaoIcone(
      icone: IconesApp.adicionar,
      rotulo: rotuloAumentar,
      aoTocar: aoAumentar,
      cor: CoresApp.acao,
      largura: ocuparLargura ? double.infinity : BotaoIcone.lado,
    );
    if (ocuparLargura) {
      return Row(
        children: [
          Expanded(child: menos),
          Flexible(
            child: FittedBox(fit: BoxFit.scaleDown, child: texto),
          ),
          Expanded(child: mais),
        ],
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        menos,
        ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 52),
          child: texto,
        ),
        mais,
      ],
    );
  }
}
