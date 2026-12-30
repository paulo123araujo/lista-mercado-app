import 'package:lista_mercado/ui/tema/cores_app.dart';
import 'package:lista_mercado/ui/tema/textos_app.dart';
import 'package:material_ui/material_ui.dart';

/// Selo redondo com um número curto (ex.: itens escolhidos na categoria).
/// Alarga com o texto.
class SeloContador extends StatelessWidget {
  const new({required this.texto, super.key});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
      padding: const EdgeInsets.symmetric(horizontal: 6),
      // pílula em qualquer altura (a fonte ampliada aumenta o selo)
      decoration: const ShapeDecoration(
        color: CoresApp.acao,
        shape: StadiumBorder(),
      ),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Text(
          texto,
          textAlign: TextAlign.center,
          style: TextosApp.legenda.copyWith(color: CoresApp.textoSobreAcao),
        ),
      ),
    );
  }
}
