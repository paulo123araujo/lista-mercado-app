import 'package:meta/meta.dart';

class NomeItemInvalido implements Exception {
  const new();

  @override
  String toString() => 'NomeItemInvalido: o nome do item não pode ser vazio';
}

@immutable
/// Nome de um item da lista: sem espaços nas pontas e nunca vazio.
class NomeItem {
  factory(String valor) {
    final aparado = valor.trim();
    if (aparado.isEmpty) throw const NomeItemInvalido();
    return NomeItem._(aparado);
  }

  const new _(this.valor);

  final String valor;

  @override
  bool operator ==(Object other) => other is NomeItem && other.valor == valor;

  @override
  int get hashCode => valor.hashCode;

  @override
  String toString() => valor;
}
