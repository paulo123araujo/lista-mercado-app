import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/core/formato/data_curta.dart';

void main() {
  test('dia da semana abreviado, dia e mês por extenso', () {
    expect(dataCurta(DateTime(2026, 12, 30)), 'qua., 30 de dezembro');
  });

  test('domingo e janeiro', () {
    expect(dataCurta(DateTime(2027, 1, 3)), 'dom., 3 de janeiro');
  });

  test('ignora a hora', () {
    expect(dataCurta(DateTime(2026, 3, 7, 23, 59)), 'sáb., 7 de março');
  });
}
