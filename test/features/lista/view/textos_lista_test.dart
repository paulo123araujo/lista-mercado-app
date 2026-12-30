import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/features/lista/domain/item.dart';
import 'package:lista_mercado/features/lista/domain/lista.dart';
import 'package:lista_mercado/features/lista/domain/nome_lista.dart';
import 'package:lista_mercado/features/lista/domain/quantidade.dart';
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

  Item item(int id, {int quantidade = 1, bool comprado = false}) => Item(
    id: id,
    produtoId: 'p$id',
    quantidade: Quantidade(quantidade),
    comprado: comprado,
  );

  Lista lista({DateTime? data, bool concluida = false, List<Item>? itens}) =>
      Lista(
        id: 1,
        nome: NomeLista('Feira'),
        dataPrevista: data,
        concluida: concluida,
        itens: itens ?? [item(1, quantidade: 6), item(2, quantidade: 2)],
      );

  test('subtítulo dos detalhes', () {
    expect(
      textoSubtitulo(lista(data: DateTime(2026, 12, 30))),
      'Previsão: qua., 30 de dezembro · 8 itens',
    );
    expect(textoSubtitulo(lista(itens: [item(1)])), 'Sem data · 1 item');
    expect(
      textoSubtitulo(lista(data: DateTime(2026, 12, 30), concluida: true)),
      'Concluída · 8 itens',
    );
  });

  test('texto do progresso no mercado', () {
    final parcial = lista(
      itens: [item(1, comprado: true), item(2), item(3), item(4)],
    );
    final completa = lista(
      itens: [item(1, comprado: true), item(2, comprado: true)],
    );

    expect(textoProgresso(parcial), '1 de 4 produtos no carrinho');
    expect(textoProgresso(completa), 'Tudo no carrinho');
  });
}
