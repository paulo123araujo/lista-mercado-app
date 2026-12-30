import 'package:lista_mercado/ui/components/botao_icone.dart';
import 'package:lista_mercado/ui/tema/cores_app.dart';
import 'package:lista_mercado/ui/tema/icones_app.dart';
import 'package:lista_mercado/ui/tema/textos_app.dart';
import 'package:material_ui/material_ui.dart';

/// Faixa colorida no topo da tela, com título, voltar opcional,
/// subtítulo opcional e um [rodape] opcional (ex.: busca ou progresso).
/// O voltar fica ao lado do título; no [grande], numa linha acima.
class Cabecalho extends StatelessWidget {
  const new({
    required this.titulo,
    this.grande = false,
    this.subtitulo,
    this.aoVoltar,
    this.rodape,
    this.fundo = CoresApp.cabecalho,
    this.corTexto = CoresApp.texto,
    super.key,
  });

  final String titulo;
  final bool grande;
  final String? subtitulo;
  final VoidCallback? aoVoltar;
  final Widget? rodape;
  final Color fundo;
  final Color corTexto;

  @override
  Widget build(BuildContext context) {
    final voltar = aoVoltar;
    final sub = subtitulo;
    final extra = rodape;
    final estilo = (grande ? TextosApp.tituloGrande : TextosApp.titulo)
        .copyWith(color: corTexto);
    final botaoVoltar = voltar == null
        ? null
        : Transform.translate(
            // alinha o ícone à margem, como no design
            offset: const Offset(-12, 0),
            child: BotaoIcone(
              icone: IconesApp.voltar,
              rotulo: 'Voltar',
              aoTocar: voltar,
              cor: corTexto,
            ),
          );

    return ColoredBox(
      color: fundo,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              // no grande, o voltar fica numa linha acima do título
              if (grande && botaoVoltar != null)
                Align(alignment: Alignment.centerLeft, child: botaoVoltar),
              Row(
                children: [
                  if (!grande && botaoVoltar != null) botaoVoltar,
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(titulo, style: estilo),
                    ),
                  ),
                ],
              ),
              if (sub != null)
                Text(sub, style: TextosApp.apoio.copyWith(color: corTexto)),
              if (extra != null) ...[const SizedBox(height: 12), extra],
            ],
          ),
        ),
      ),
    );
  }
}
