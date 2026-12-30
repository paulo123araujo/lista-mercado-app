import 'package:lista_mercado/ui/tema/cores_app.dart';
import 'package:material_ui/material_ui.dart';

/// Barra horizontal que preenche a fração [valor] (0 a 1). Com [rotulo],
/// o leitor de tela anuncia o rótulo e a porcentagem.
class BarraProgresso extends StatelessWidget {
  const new({
    required this.valor,
    this.rotulo,
    this.trilho = CoresApp.acaoEscura,
    this.preenchimento = CoresApp.cabecalho,
    super.key,
  });

  final double valor;
  final String? rotulo;
  final Color trilho;
  final Color preenchimento;

  /// [valor] limitado a 0–1; valor inválido (`nan`) conta como 0.
  double get valorLimitado => valor.isNaN ? 0 : valor.clamp(0, 1).toDouble();

  @override
  Widget build(BuildContext context) {
    const raio = BorderRadius.all(Radius.circular(5));

    final barra = ClipRRect(
      borderRadius: raio,
      child: Container(
        height: 10,
        color: trilho,
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          key: const Key('preenchimento'),
          widthFactor: valorLimitado,
          heightFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(color: preenchimento, borderRadius: raio),
          ),
        ),
      ),
    );
    final texto = rotulo;
    if (texto == null) return barra;
    return Semantics(
      label: texto,
      value: '${(valorLimitado * 100).round()}%',
      child: barra,
    );
  }
}
