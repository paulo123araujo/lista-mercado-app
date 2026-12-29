import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/features/lista/domain/nome_lista.dart';

void main() {
  test('apara espaços do valor', () {
    expect(NomeLista('  Feira ').valor, 'Feira');
  });

  test('rejeita valor vazio ou só com espaços', () {
    expect(() => NomeLista(''), throwsA(isA<NomeListaInvalido>()));
    expect(() => NomeLista('   '), throwsA(isA<NomeListaInvalido>()));
  });

  test('igualdade por valor aparado', () {
    expect(NomeLista('Feira'), NomeLista(' Feira'));
  });
}
