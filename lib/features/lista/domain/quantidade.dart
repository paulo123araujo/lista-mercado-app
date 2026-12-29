import 'package:meta/meta.dart';

class QuantidadeInvalida implements Exception {
  const new();

  @override
  String toString() => 'QuantidadeInvalida: a quantidade mínima é 1';
}

/// Quantidade de um item na lista: inteiro, no mínimo 1.
@immutable
class Quantidade {
  factory(int valor) {
    if (valor < 1) throw const QuantidadeInvalida();
    return Quantidade._(valor);
  }

  const new _(this.valor);

  final int valor;

  @override
  bool operator ==(Object other) => other is Quantidade && other.valor == valor;

  @override
  int get hashCode => valor.hashCode;

  @override
  String toString() => '$valor';
}
