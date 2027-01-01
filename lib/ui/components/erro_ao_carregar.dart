import 'package:lista_mercado/ui/components/botao_principal.dart';
import 'package:lista_mercado/ui/tema/cores_app.dart';
import 'package:lista_mercado/ui/tema/textos_app.dart';
import 'package:material_ui/material_ui.dart';

/// Conteúdo que não carregou: o que houve ([texto]) e o botão para tentar
/// de novo.
class ErroAoCarregar extends StatelessWidget {
  const new({
    required this.texto,
    required this.rotuloAcao,
    required this.aoTentar,
    super.key,
  });

  final String texto;
  final String rotuloAcao;
  final VoidCallback aoTentar;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 20,
          children: [
            Text(
              texto,
              textAlign: TextAlign.center,
              style: TextosApp.apoio.copyWith(color: CoresApp.textoApoio),
            ),
            BotaoPrincipal(rotulo: rotuloAcao, aoTocar: aoTentar),
          ],
        ),
      ),
    );
  }
}
