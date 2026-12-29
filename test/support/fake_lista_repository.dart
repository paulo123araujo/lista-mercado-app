import 'dart:async';

import 'package:lista_mercado/features/lista/domain/item.dart';
import 'package:lista_mercado/features/lista/domain/lista.dart';
import 'package:lista_mercado/features/lista/domain/lista_repository.dart';
import 'package:lista_mercado/features/lista/domain/nome_item.dart';
import 'package:lista_mercado/features/lista/domain/nome_lista.dart';

/// Repositório em memória para testes.
class FakeListaRepository implements ListaRepository {
  /// Listas sem os itens (id, nome, data), em ordem de criação.
  final _listas = <Lista>[];

  /// Itens com a lista a que pertencem.
  final itens = <({int listaId, Item item})>[];

  /// Quando definido, `removerItem` só conclui após este completer.
  Completer<void>? bloqueioRemocao;

  /// Quando definido, `criar` só conclui após este completer.
  Completer<void>? bloqueioCriacao;

  /// Quando definido, as operações de escrita lançam este erro.
  Error? falha;

  final _mudancas = StreamController<void>.broadcast();
  var _proximoId = 1;

  /// Listas com seus itens, da mais recente para a mais antiga.
  List<Lista> get listas => [
    for (final l in _listas.reversed)
      Lista(
        id: l.id,
        nome: l.nome,
        dataPrevista: l.dataPrevista,
        itens: [
          for (final e in itens)
            if (e.listaId == l.id) e.item,
        ],
      ),
  ];

  Stream<T> _observar<T>(T Function() ler) {
    late final StreamController<T> saida;
    StreamSubscription<void>? origem;
    saida = StreamController<T>(
      onListen: () {
        saida.add(ler());
        origem = _mudancas.stream.listen((_) => saida.add(ler()));
      },
      onCancel: () => origem?.cancel(),
    );
    return saida.stream;
  }

  @override
  Stream<List<Lista>> observarListas() => _observar(() => listas);

  @override
  Stream<Lista?> observarLista(int id) =>
      _observar(() => listas.where((l) => l.id == id).firstOrNull);

  @override
  Future<Lista> criar(NomeLista nome, DateTime? dataPrevista) async {
    await bloqueioCriacao?.future;
    if (falha case final f?) throw f;
    final lista = Lista(
      id: _proximoId++,
      nome: nome,
      dataPrevista: dataPrevista,
    );
    _listas.add(lista);
    _mudancas.add(null);
    return lista;
  }

  @override
  Future<Item> adicionarItem(int listaId, NomeItem nome) async {
    if (falha case final f?) throw f;
    final item = Item(id: _proximoId++, nome: nome, comprado: false);
    itens.add((listaId: listaId, item: item));
    _mudancas.add(null);
    return item;
  }

  @override
  Future<void> atualizarItem(Item item) async {
    if (falha case final f?) throw f;
    final i = itens.indexWhere((e) => e.item.id == item.id);
    itens[i] = (listaId: itens[i].listaId, item: item);
    _mudancas.add(null);
  }

  @override
  Future<void> removerItem(int id) async {
    await bloqueioRemocao?.future;
    if (falha case final f?) throw f;
    itens.removeWhere((e) => e.item.id == id);
    _mudancas.add(null);
  }

  Future<void> fechar() => _mudancas.close();
}
