import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/features/lista/domain/lista.dart';
import 'package:lista_mercado/features/lista/view/textos_lista.dart';

void main() {
  test('total no singular e no plural', () {
    expect(textoTotal(0), '0 itens');
    expect(textoTotal(1), '1 item');
    expect(textoTotal(22), '22 itens');
  });

  test('situação em texto', () {
    expect(textoSituacao(const NoCarrinho(3, 22)), '3 de 22 no carrinho');
    expect(
      textoSituacao(ComData(DateTime(2026, 12, 30))),
      'qua., 30 de dezembro',
    );
    expect(textoSituacao(const SemData()), 'Sem data');
    expect(textoSituacao(const Concluida()), 'Concluída');
  });

  test('rótulo do total na lista, no singular e no plural', () {
    expect(rotuloTotalNaLista(0), 'itens na lista');
    expect(rotuloTotalNaLista(1), 'item na lista');
    expect(rotuloTotalNaLista(7), 'itens na lista');
  });
}
