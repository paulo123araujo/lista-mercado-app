import 'package:lista_mercado/features/lista/domain/quantidade.dart';
import 'package:meta/meta.dart';

/// Item de uma lista: um produto do catálogo, com quantidade.
@immutable
class Item {
  const new({
    required this.id,
    required this.produtoId,
    required this.quantidade,
    required this.comprado,
  });

  final int id;
  final String produtoId;
  final Quantidade quantidade;
  final bool comprado;

  Item alternarComprado() => Item(
    id: id,
    produtoId: produtoId,
    quantidade: quantidade,
    comprado: !comprado,
  );

  @override
  bool operator ==(Object other) =>
      other is Item &&
      other.id == id &&
      other.produtoId == produtoId &&
      other.quantidade == quantidade &&
      other.comprado == comprado;

  @override
  int get hashCode => Object.hash(id, produtoId, quantidade, comprado);
}
