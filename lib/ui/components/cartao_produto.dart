import 'package:lista_mercado/ui/components/controle_quantidade.dart';
import 'package:lista_mercado/ui/components/ilustracao.dart';
import 'package:lista_mercado/ui/tema/cores_app.dart';
import 'package:lista_mercado/ui/tema/textos_app.dart';
import 'package:material_ui/material_ui.dart';

/// Cartão de um produto na grade: ilustração, nome e "Adicionar" ou o
/// controle de quantidade. Tocar no quadro também aumenta.
class CartaoProduto extends StatelessWidget {
  const new({
    required this.nome,
    required this.fundo,
    required this.ilustracao,
    required this.quantidade,
    required this.aoAumentar,
    required this.aoDiminuir,
    required this.rotuloAumentar,
    required this.rotuloDiminuir,
    super.key,
  });

  final String nome;
  final Color fundo;
  final String ilustracao;
  final int quantidade;
  final VoidCallback aoAumentar;
  final VoidCallback aoDiminuir;
  final String rotuloAumentar;
  final String rotuloDiminuir;

  @override
  Widget build(BuildContext context) {
    final temQuantidade = quantidade > 0;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: CoresApp.fundo,
        borderRadius: const BorderRadius.all(Radius.circular(20)),
        border: Border.all(
          color: temQuantidade ? CoresApp.acao : CoresApp.divisorClaro,
          width: temQuantidade ? 3 : 2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // anunciado pelo nome; o toque aumenta, como o "+"
          Semantics(
            button: true,
            child: GestureDetector(
              onTap: aoAumentar,
              behavior: HitTestBehavior.opaque,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    height: 88,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: fundo,
                      borderRadius: const BorderRadius.all(Radius.circular(17)),
                    ),
                    child: Ilustracao(caminho: ilustracao, tamanho: 68),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(4, 7, 4, 0),
                    child: Text(
                      nome,
                      textAlign: TextAlign.center,
                      style: TextosApp.legenda.copyWith(color: CoresApp.texto),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (temQuantidade)
            ControleQuantidade(
              texto: '$quantidade',
              aoDiminuir: aoDiminuir,
              aoAumentar: aoAumentar,
              rotuloDiminuir: rotuloDiminuir,
              rotuloAumentar: rotuloAumentar,
              estilo: TextosApp.botao,
              ocuparLargura: true,
            )
          else
            // lido como "Aumentar <produto>", não um "Adicionar" anônimo
            Semantics(
              button: true,
              label: rotuloAumentar,
              excludeSemantics: true,
              onTap: aoAumentar,
              child: TextButton(
                onPressed: aoAumentar,
                style: TextButton.styleFrom(
                  minimumSize: const Size.fromHeight(44),
                  foregroundColor: CoresApp.textoApoio,
                  textStyle: TextosApp.legenda,
                ),
                child: const Text('Adicionar'),
              ),
            ),
        ],
      ),
    );
  }
}
