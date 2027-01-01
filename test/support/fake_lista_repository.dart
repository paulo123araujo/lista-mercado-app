import 'dart:async';

import 'package:lista_mercado/features/lista/domain/item.dart';
import 'package:lista_mercado/features/lista/domain/lista.dart';
import 'package:lista_mercado/features/lista/domain/lista_repository.dart';
import 'package:lista_mercado/features/lista/domain/nome_lista.dart';
import 'package:lista_mercado/features/lista/domain/quantidade.dart';
import 'package:lista_mercado/features/lista/domain/rascunho.dart';

/// Repositório em memória para testes.
class FakeListaRepository implements ListaRepository {
  /// Listas em ordem de criação.
  final _listas = <Lista>[];

  /// Quando definido, `criar` e `editar` só concluem após este completer.
  Completer<void>? bloqueioGravacao;

  /// Quando definido, `concluir` só termina após este completer.
  Completer<void>? bloqueioConclusao;

  /// Quando definido, `atualizarItem` só conclui após este completer.
  Completer<void>? bloqueioAtualizacao;

  /// Quando definido, as operações de escrita lançam este erro.
  Error? falha;

  /// Rascunho guardado da lista nova.
  Rascunho rascunho = Rascunho();

  /// Chamadas a `editar`, na ordem.
  final edicoes = <int>[];

  final _mudancas = StreamController<void>.broadcast();
  var _proximoId = 1;

  /// Listas da mais recente para a mais antiga.
  List<Lista> get listas => _listas.reversed.toList();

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

  List<Item> _itens(Rascunho rascunho, [List<Item> atuais = const []]) => [
    for (final MapEntry(key: produtoId, value: q) in rascunho.itens.entries)
      Item(
        id: _proximoId++,
        produtoId: produtoId,
        quantidade: Quantidade(q),
        comprado: atuais.any((i) => i.produtoId == produtoId && i.comprado),
      ),
  ];

  @override
  Stream<List<Lista>> observarListas() => _observar(() => listas);

  @override
  Stream<Lista?> observarLista(int id) =>
      _observar(() => _listas.where((l) => l.id == id).firstOrNull);

  @override
  Future<Lista> criar(
    NomeLista nome,
    DateTime? dataPrevista,
    Rascunho itens,
  ) async {
    await bloqueioGravacao?.future;
    if (falha case final f?) throw f;
    final lista = Lista(
      id: _proximoId++,
      nome: nome,
      dataPrevista: dataPrevista,
      itens: _itens(itens),
    );
    _listas.add(lista);
    _mudancas.add(null);
    return lista;
  }

  @override
  Future<void> editar(
    int id,
    NomeLista nome,
    DateTime? dataPrevista,
    Rascunho itens,
  ) async {
    await bloqueioGravacao?.future;
    if (falha case final f?) throw f;
    edicoes.add(id);
    final i = _listas.indexWhere((l) => l.id == id);
    _listas[i] = Lista(
      id: id,
      nome: nome,
      dataPrevista: dataPrevista,
      itens: _itens(itens, _listas[i].itens),
    );
    _mudancas.add(null);
  }

  @override
  Future<void> atualizarItem(Item item) async {
    await bloqueioAtualizacao?.future;
    if (falha case final f?) throw f;
    final i = _listas.indexWhere((l) => l.itens.any((e) => e.id == item.id));
    final lista = _listas[i];
    _listas[i] = Lista(
      id: lista.id,
      nome: lista.nome,
      dataPrevista: lista.dataPrevista,
      itens: [
        for (final e in lista.itens)
          if (e.id == item.id) item else e,
      ],
      concluida: lista.concluida,
    );
    _mudancas.add(null);
  }

  @override
  Future<void> concluir(int id) async {
    await bloqueioConclusao?.future;
    if (falha case final f?) throw f;
    final i = _listas.indexWhere((l) => l.id == id);
    final lista = _listas[i];
    _listas[i] = Lista(
      id: lista.id,
      nome: lista.nome,
      dataPrevista: lista.dataPrevista,
      itens: lista.itens,
      concluida: true,
    );
    _mudancas.add(null);
  }

  @override
  Future<Rascunho> carregarRascunho() async {
    if (falha case final f?) throw f;
    return rascunho;
  }

  @override
  Future<void> guardarRascunho(Rascunho rascunho) async {
    if (falha case final f?) throw f;
    this.rascunho = rascunho;
  }

  Future<void> fechar() => _mudancas.close();
}
