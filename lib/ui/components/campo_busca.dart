import 'package:lista_mercado/ui/tema/cores_app.dart';
import 'package:lista_mercado/ui/tema/icones_app.dart';
import 'package:lista_mercado/ui/tema/textos_app.dart';
import 'package:material_ui/material_ui.dart';

/// Campo de busca claro, com ícone de lupa; a [dica] também é o rótulo
/// acessível. Nasce com o texto [inicial].
class CampoBusca extends StatelessWidget {
  const new({
    required this.dica,
    required this.aoMudar,
    this.inicial = '',
    super.key,
  });

  final String dica;
  final ValueChanged<String> aoMudar;
  final String inicial;

  @override
  Widget build(BuildContext context) {
    const semBorda = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(16)),
      borderSide: BorderSide.none,
    );

    return Semantics(
      label: dica,
      child: TextFormField(
        initialValue: inicial,
        onChanged: aoMudar,
        textInputAction: TextInputAction.search,
        style: TextosApp.corpo.copyWith(color: CoresApp.texto),
        decoration: InputDecoration(
          // a dica já é o rótulo acessível; não ler duas vezes
          hint: ExcludeSemantics(
            child: Text(
              dica,
              style: TextosApp.corpo.copyWith(color: CoresApp.textoApoio),
            ),
          ),
          filled: true,
          fillColor: CoresApp.fundo,
          prefixIcon: const Icon(
            IconesApp.buscar,
            size: IconesApp.tamanho,
            color: CoresApp.texto,
          ),
          constraints: const BoxConstraints(minHeight: 52),
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
          border: semBorda,
          enabledBorder: semBorda,
          focusedBorder: semBorda,
        ),
      ),
    );
  }
}
