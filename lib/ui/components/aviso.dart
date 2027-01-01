import 'package:lista_mercado/ui/tema/cores_app.dart';
import 'package:lista_mercado/ui/tema/textos_app.dart';
import 'package:material_ui/material_ui.dart';

/// Mostra [texto] por alguns segundos, no lugar do aviso anterior. Fica
/// acima dos botões do fim da tela, para dar para tentar de novo.
void mostrarAviso(BuildContext context, String texto) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 112),
        backgroundColor: CoresApp.texto,
        content: Text(
          texto,
          style: TextosApp.apoio.copyWith(color: CoresApp.textoSobreAcao),
        ),
      ),
    );
}
