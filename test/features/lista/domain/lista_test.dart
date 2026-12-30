import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/features/lista/domain/catalogo.dart';
import 'package:lista_mercado/features/lista/domain/item.dart';
import 'package:lista_mercado/features/lista/domain/lista.dart';
import 'package:lista_mercado/features/lista/domain/nome_lista.dart';
import 'package:lista_mercado/features/lista/domain/quantidade.dart';

Item _item(
  int id, {
  bool comprado = false,
  int quantidade = 1,
  String? produtoId,
}) => Item(
  id: id,
  produtoId: produtoId ?? 'h-$id',
  quantidade: Quantidade(quantidade),
  comprado: comprado,
);

const _catalogo = Catalogo([
  Categoria(
    id: 'h',
    nome: 'Hortifruti',
    produtos: [
      Produto(id: 'h-maca', nome: 'Maçã', categoriaId: 'h'),
      Produto(id: 'h-banana', nome: 'Banana', categoriaId: 'h'),
    ],
  ),
  Categoria(
    id: 'p',
    nome: 'Padaria',
    produtos: [Produto(id: 'p-pao', nome: 'Pão', categoriaId: 'p')],
  ),
  Categoria(
    id: 'b',
    nome: 'Bebidas',
    produtos: [Produto(id: 'b-agua', nome: 'Água', categoriaId: 'b')],
  ),
]);

Lista _lista({
  DateTime? data,
  List<Item> itens = const [],
  bool concluida = false,
  int id = 1,
}) => Lista(
  id: id,
  nome: NomeLista('Feira'),
  dataPrevista: data,
  itens: itens,
  concluida: concluida,
);

List<Item> _todosComprados() => [
  _item(1, comprado: true),
  _item(2, comprado: true),
];

void main() {
  test('totalItens soma as quantidades', () {
    expect(_lista().totalItens, 0);
    expect(
      _lista(itens: [_item(1, quantidade: 2), _item(2, quantidade: 6)])
          .totalItens,
      8,
    );
  });

  test('categoriasDosItens: distintas, na ordem do catálogo', () {
    final lista = _lista(
      itens: [
        _item(1, produtoId: 'b-agua'),
        _item(2, produtoId: 'h-banana'),
        _item(3, produtoId: 'h-maca'),
        _item(4, produtoId: 'sumiu'),
      ],
    );

    expect(lista.categoriasDosItens(_catalogo), ['h', 'b']);
  });

  group('situacao', () {
    test('algum comprado vence a data: no carrinho, contando produtos', () {
      final lista = _lista(
        data: DateTime(2026, 12, 30),
        itens: [
          _item(1, comprado: true, quantidade: 6),
          _item(2, quantidade: 12),
        ],
      );

      expect(lista.situacao, const NoCarrinho(1, 2));
    });

    test('nenhum comprado e com data: com data', () {
      final lista = _lista(data: DateTime(2026, 12, 30), itens: [_item(1)]);

      expect(lista.situacao, ComData(DateTime(2026, 12, 30)));
    });

    test('nenhum comprado e sem data: sem data', () {
      expect(_lista(itens: [_item(1)]).situacao, const SemData());
    });

    test('lista vazia sem data: sem data', () {
      expect(_lista().situacao, const SemData());
    });
  });

  test('dataPrevista guarda só a data', () {
    final lista = _lista(data: DateTime(2026, 12, 31, 23, 30));

    expect(lista.dataPrevista, DateTime(2026, 12, 31));
  });

  test('igualdade por valor, incluindo os itens', () {
    expect(_lista(itens: [_item(1)]), _lista(itens: [_item(1)]));
    expect(_lista(itens: [_item(1)]), isNot(_lista(itens: [_item(2)])));
  });

  group('conclusão', () {
    test('marcados e progresso', () {
      final lista = _lista(
        itens: [_item(1, comprado: true), _item(2), _item(3), _item(4)],
      );

      expect(lista.marcados, 1);
      expect(lista.progresso, 0.25);
    });

    test('lista sem itens: progresso 0 e não pode concluir', () {
      final lista = _lista();

      expect(lista.marcados, 0);
      expect(lista.progresso, 0.0);
      expect(lista.tudoNoCarrinho, isFalse);
      expect(lista.podeConcluir, isFalse);
    });

    test('tudoNoCarrinho só com todos comprados', () {
      expect(
        _lista(itens: [_item(1, comprado: true), _item(2)]).tudoNoCarrinho,
        isFalse,
      );
      expect(_lista(itens: _todosComprados()).tudoNoCarrinho, isTrue);
    });

    test('já concluída não pode concluir de novo', () {
      expect(
        _lista(itens: _todosComprados(), concluida: true).podeConcluir,
        isFalse,
      );
    });

    test('concluir com item desmarcado é recusado', () {
      final lista = _lista(itens: [_item(1, comprado: true), _item(2)]);

      expect(lista.concluir, throwsA(isA<ListaNaoPodeSerConcluida>()));
    });

    test('concluir com tudo marcado devolve cópia concluída', () {
      final original = _lista(itens: _todosComprados());

      final concluida = original.concluir();

      expect(concluida.concluida, isTrue);
      expect(concluida.itens, original.itens);
      expect(original.concluida, isFalse);
    });

    test('situação de lista concluída vence data e carrinho', () {
      final lista = _lista(
        data: DateTime(2026, 12, 30),
        itens: _todosComprados(),
        concluida: true,
      );

      expect(lista.situacao, const Concluida());
    });

    test('ordenarParaInicio: abertas primeiro, mantendo a ordem', () {
      final c1 = _lista(id: 10, concluida: true);
      final a1 = _lista(id: 2);
      final c2 = _lista(id: 3, concluida: true);
      final a2 = _lista(id: 4);

      expect(ordenarParaInicio([c1, a1, c2, a2]), [a1, a2, c1, c2]);
    });

    test('igualdade considera concluída', () {
      expect(_lista(), isNot(_lista(concluida: true)));
    });
  });

  test('grupos: itens por categoria, na ordem do catálogo', () {
    final agua = _item(1, produtoId: 'b-agua');
    final banana = _item(2, produtoId: 'h-banana', comprado: true);
    final maca = _item(3, produtoId: 'h-maca');
    final lista = _lista(
      itens: [
        agua,
        banana,
        maca,
        _item(4, produtoId: 'sumiu'),
      ],
    );

    final grupos = lista.grupos(_catalogo);

    expect(grupos.map((g) => g.categoria.id), ['h', 'b']);
    expect(grupos.first.itens.map((i) => (i.produto.id, i.item)), [
      ('h-maca', maca),
      ('h-banana', banana),
    ]);
  });
}
