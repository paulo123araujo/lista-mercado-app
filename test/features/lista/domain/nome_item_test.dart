import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/features/lista/domain/nome_item.dart';

void main() {
  test('apara espaços do valor', () {
    expect(NomeItem('  Leite ').valor, 'Leite');
  });

  test('rejeita valor vazio ou só com espaços', () {
    expect(() => NomeItem(''), throwsA(isA<NomeItemInvalido>()));
    expect(() => NomeItem('   '), throwsA(isA<NomeItemInvalido>()));
  });

  test('igualdade por valor aparado', () {
    expect(NomeItem('Leite'), NomeItem(' Leite'));
  });
}
