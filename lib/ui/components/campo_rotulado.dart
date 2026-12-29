import 'package:lista_mercado/ui/tema/cores_app.dart';
import 'package:lista_mercado/ui/tema/textos_app.dart';
import 'package:material_ui/material_ui.dart';

/// Campo de texto com o [rotulo] escrito acima. A borda vem do tema.
class CampoRotulado extends StatelessWidget {
  const new({
    required this.rotulo,
    required this.aoMudar,
    this.dica,
    this.controller,
    super.key,
  });

  final String rotulo;
  final ValueChanged<String> aoMudar;
  final String? dica;
  final TextEditingController? controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Text(
            rotulo,
            style: TextosApp.apoio.copyWith(color: CoresApp.texto),
          ),
        ),
        const SizedBox(height: 8),
        Semantics(
          label: rotulo,
          child: TextField(
            controller: controller,
            onChanged: aoMudar,
            style: TextosApp.corpo.copyWith(color: CoresApp.texto),
            decoration: InputDecoration(
              hintText: dica,
              hintStyle: TextosApp.corpo.copyWith(color: CoresApp.textoApoio),
              constraints: const BoxConstraints(minHeight: 56),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
