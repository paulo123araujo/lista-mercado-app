import 'dart:async';

import 'package:lista_mercado/features/lista/domain/item.dart';
import 'package:lista_mercado/features/lista/domain/lista_repository.dart';
import 'package:lista_mercado/features/lista/domain/nome_item.dart';

/// Repositório em memória para testes.
class FakeListaRepository implements ListaRepository {
  final itens = <Item>[];

  /// Quando definido, `remover` só conclui após este completer.
  Completer<void>? bloqueioRemocao;

  /// Quando definido, as operações de escrita lançam este erro.
  Error? falha;

  final _mudancas = StreamController<List<Item>>.broadcast();
  var _proximoId = 1;

  void _emitir() => _mudancas.add(List.unmodifiable(itens));

  @override
  Stream<List<Item>> observarItens() {
    late final StreamController<List<Item>> saida;
    StreamSubscription<List<Item>>? origem;
    saida = StreamController<List<Item>>(
      onListen: () {
        saida.add(List.unmodifiable(itens));
        origem = _mudancas.stream.listen(saida.add);
      },
      onCancel: () => origem?.cancel(),
    );
    return saida.stream;
  }

  @override
  Future<Item> adicionar(NomeItem nome) async {
    if (falha case final f?) throw f;
    final item = Item(id: _proximoId++, nome: nome, comprado: false);
    itens.add(item);
    _emitir();
    return item;
  }

  @override
  Future<void> atualizar(Item item) async {
    if (falha case final f?) throw f;
    itens[itens.indexWhere((e) => e.id == item.id)] = item;
    _emitir();
  }

  @override
  Future<void> remover(int id) async {
    await bloqueioRemocao?.future;
    if (falha case final f?) throw f;
    itens.removeWhere((e) => e.id == id);
    _emitir();
  }

  Future<void> fechar() => _mudancas.close();
}
