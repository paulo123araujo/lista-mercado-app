import 'package:flutter/foundation.dart';

@immutable
class Item {
  const new({required this.id, required this.nome, required this.comprado});

  final int id;
  final String nome;
  final bool comprado;

  @override
  bool operator ==(Object other) =>
      other is Item &&
      other.id == id &&
      other.nome == nome &&
      other.comprado == comprado;

  @override
  int get hashCode => Object.hash(id, nome, comprado);
}
