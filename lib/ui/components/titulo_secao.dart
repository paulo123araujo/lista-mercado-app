import 'package:lista_mercado/ui/tema/cores_app.dart';
import 'package:lista_mercado/ui/tema/textos_app.dart';
import 'package:material_ui/material_ui.dart';

/// Título de seção centralizado entre duas linhas.
class TituloSecao extends StatelessWidget {
  const new({required this.texto, super.key});

  final String texto;

  @override
  Widget build(BuildContext context) {
    const linha = Expanded(
      child: Divider(thickness: 2, height: 2, color: CoresApp.divisor),
    );

    return Semantics(
      header: true,
      child: LayoutBuilder(
        builder: (context, limites) => Row(
          children: [
            linha,
            const SizedBox(width: 12),
            // texto longo quebra a linha em vez de empurrar as linhas
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: limites.maxWidth * 0.7),
              child: Text(
                texto,
                textAlign: TextAlign.center,
                style: TextosApp.subtitulo.copyWith(color: CoresApp.texto),
              ),
            ),
            const SizedBox(width: 12),
            linha,
          ],
        ),
      ),
    );
  }
}
