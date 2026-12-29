import 'package:meta/meta.dart';

class NomeListaInvalido implements Exception {
  const new();

  @override
  String toString() => 'NomeListaInvalido: o nome da lista não pode ser vazio';
}

@immutable
/// Nome de uma lista: sem espaços nas pontas e nunca vazio.
class NomeLista {
  factory(String valor) {
    final aparado = valor.trim();
    if (aparado.isEmpty) throw const NomeListaInvalido();
    return NomeLista._(aparado);
  }

  const new _(this.valor);

  final String valor;

  @override
  bool operator ==(Object other) => other is NomeLista && other.valor == valor;

  @override
  int get hashCode => valor.hashCode;

  @override
  String toString() => valor;
}
