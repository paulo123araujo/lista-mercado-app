import 'package:lista_mercado/ui/components/ilustracao.dart';
import 'package:lista_mercado/ui/components/selo_contador.dart';
import 'package:lista_mercado/ui/tema/cores_app.dart';
import 'package:lista_mercado/ui/tema/textos_app.dart';
import 'package:material_ui/material_ui.dart';

/// Quadro de uma categoria na grade, com selo de contador opcional.
class QuadroCategoria extends StatelessWidget {
  const new({
    required this.nome,
    required this.fundo,
    required this.ilustracao,
    required this.aoTocar,
    this.contador,
    super.key,
  });

  final String nome;
  final Color fundo;
  final String ilustracao;
  final VoidCallback aoTocar;
  final String? contador;

  @override
  Widget build(BuildContext context) {
    final selo = contador;
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: aoTocar,
        behavior: HitTestBehavior.opaque,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 7,
              children: [
                Container(
                  height: 104,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: fundo,
                    borderRadius: const BorderRadius.all(Radius.circular(22)),
                  ),
                  child: Ilustracao(caminho: ilustracao, tamanho: 78),
                ),
                Text(
                  nome,
                  textAlign: TextAlign.center,
                  style: TextosApp.legenda.copyWith(color: CoresApp.texto),
                ),
              ],
            ),
            if (selo != null)
              Positioned(top: -5, right: -4, child: SeloContador(texto: selo)),
          ],
        ),
      ),
    );
  }
}
