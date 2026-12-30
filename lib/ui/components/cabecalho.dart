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
    this.voltar,
    this.rodape,
    this.fundo = CoresApp.cabecalho,
    this.corTexto = CoresApp.texto,
    super.key,
  });

  final String titulo;
  final bool grande;
  final String? subtitulo;

  /// Botão de voltar: rótulo para o leitor de tela e ação.
  final ({String rotulo, VoidCallback aoTocar})? voltar;
  final Widget? rodape;
  final Color fundo;
  final Color corTexto;

  @override
  Widget build(BuildContext context) {
    final sub = subtitulo;
    final extra = rodape;
    final estilo = (grande ? TextosApp.tituloGrande : TextosApp.titulo)
        .copyWith(color: corTexto);
    final botaoVoltar = switch (voltar) {
      null => null,
      (:final rotulo, :final aoTocar) => Transform.translate(
        // alinha o ícone à margem, como no design
        offset: const Offset(-12, 0),
        child: BotaoIcone(
          icone: IconesApp.voltar,
          rotulo: rotulo,
          aoTocar: aoTocar,
          cor: corTexto,
        ),
      ),
    };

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
                      // no máximo 2 linhas: com fonte ampliada, um título
                      // longo não ocupa a tela (o leitor lê o texto todo)
                      child: Text(
                        titulo,
                        style: estilo,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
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
