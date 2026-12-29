import 'package:lista_mercado/features/lista/domain/nome_item.dart';
import 'package:meta/meta.dart';

@immutable
class Item {
  const new({required this.id, required this.nome, required this.comprado});

  final int id;
  final NomeItem nome;
  final bool comprado;

  Item alternarComprado() => Item(id: id, nome: nome, comprado: !comprado);

  @override
  bool operator ==(Object other) =>
      other is Item &&
      other.id == id &&
      other.nome == nome &&
      other.comprado == comprado;

  @override
  int get hashCode => Object.hash(id, nome, comprado);
}
