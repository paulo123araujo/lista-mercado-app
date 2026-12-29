import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/features/lista/domain/quantidade.dart';

void main() {
  test('aceita 1 ou mais', () {
    expect(Quantidade(1).valor, 1);
    expect(Quantidade(12).valor, 12);
  });

  test('rejeita menos que 1', () {
    expect(() => Quantidade(0), throwsA(isA<QuantidadeInvalida>()));
    expect(() => Quantidade(-1), throwsA(isA<QuantidadeInvalida>()));
  });

  test('igualdade por valor', () {
    expect(Quantidade(3), Quantidade(3));
  });
}
