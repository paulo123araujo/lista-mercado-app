import 'package:material_ui/material_ui.dart';

/// Linha com título e caixa de marcação. Com [aoRemover], pode ser
/// arrastada para o lado para remover.
class ItemMarcavel extends StatelessWidget {
  const new({
    required this.titulo,
    required this.marcado,
    required this.aoAlternar,
    this.aoRemover,
    super.key,
  });

  final String titulo;
  final bool marcado;
  final VoidCallback aoAlternar;
  final VoidCallback? aoRemover;

  @override
  Widget build(BuildContext context) {
    final linha = CheckboxListTile(
      title: Text(titulo),
      value: marcado,
      onChanged: (_) => aoAlternar(),
    );
    final remover = aoRemover;
    if (remover == null) return linha;
    return Dismissible(
      key: ValueKey(key ?? titulo),
      onDismissed: (_) => remover(),
      child: linha,
    );
  }
}
