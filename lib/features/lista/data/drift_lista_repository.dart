import 'package:drift/drift.dart';
import 'package:lista_mercado/features/lista/data/app_database.dart';
import 'package:lista_mercado/features/lista/domain/catalogo.dart';
import 'package:lista_mercado/features/lista/domain/item.dart';
import 'package:lista_mercado/features/lista/domain/lista.dart';
import 'package:lista_mercado/features/lista/domain/lista_repository.dart';
import 'package:lista_mercado/features/lista/domain/nome_lista.dart';
import 'package:lista_mercado/features/lista/domain/quantidade.dart';
import 'package:lista_mercado/features/lista/domain/rascunho.dart';

class DriftListaRepository implements ListaRepository {
  /// [_catalogo] filtra itens de produtos que saíram do catálogo.
  new(this._db, this._catalogo);

  final AppDatabase _db;
  final Catalogo _catalogo;

  @override
  Stream<List<Lista>> observarListas() =>
      _listasComItens().watch().map(_agrupar);

  @override
  Stream<Lista?> observarLista(int id) {
    final query = _listasComItens()..where(_db.listas.id.equals(id));
    return query.watch().map((linhas) {
      final listas = _agrupar(linhas);
      return listas.isEmpty ? null : listas.single;
    });
  }

  @override
  Future<Lista> criar(
    NomeLista nome,
    DateTime? dataPrevista,
    Rascunho itens,
  ) async {
    final id = await _db.transaction(() async {
      final lista = await _db
          .into(_db.listas)
          .insertReturning(
            ListasCompanion.insert(
              nome: nome.valor,
              dataPrevista: Value(_dataParaTexto(dataPrevista)),
            ),
          );
      await _inserirItens(lista.id, itens.itens);
      return lista.id;
    });
    return (await observarLista(id).first)!;
  }

  @override
  Future<void> editar(
    int id,
    NomeLista nome,
    DateTime? dataPrevista,
    Rascunho itens,
  ) => _db.transaction(() async {
    await (_db.update(_db.listas)..where((t) => t.id.equals(id))).write(
      ListasCompanion(
        nome: Value(nome.valor),
        dataPrevista: Value(_dataParaTexto(dataPrevista)),
      ),
    );
    final atuais = await (_db.select(
      _db.itens,
    )..where((t) => t.listaId.equals(id))).get();
    final ficam = itens.itens;
    for (final atual in atuais) {
      final quantidade = ficam[atual.produtoId];
      if (quantidade == null) {
        await (_db.delete(_db.itens)..where((t) => t.id.equals(atual.id))).go();
      } else if (quantidade != atual.quantidade) {
        // o "comprado" de quem fica não muda
        await (_db.update(_db.itens)..where((t) => t.id.equals(atual.id)))
            .write(ItensCompanion(quantidade: Value(quantidade)));
      }
    }
    final jaTem = {for (final a in atuais) a.produtoId};
    await _inserirItens(id, {
      for (final e in ficam.entries)
        if (!jaTem.contains(e.key)) e.key: e.value,
    });
  });

  @override
  Future<void> atualizarItem(Item item) async {
    await (_db.update(_db.itens)..where((t) => t.id.equals(item.id))).write(
      ItensCompanion(
        quantidade: Value(item.quantidade.valor),
        comprado: Value(item.comprado),
      ),
    );
  }

  @override
  Future<void> concluir(int id) async {
    await (_db.update(_db.listas)..where((t) => t.id.equals(id))).write(
      const ListasCompanion(concluida: Value(true)),
    );
  }

  @override
  Future<Rascunho> carregarRascunho() async {
    final linhas = await _db.select(_db.itensDoRascunho).get();
    return Rascunho({
      for (final linha in linhas)
        if (_catalogo.produto(linha.produtoId) != null)
          linha.produtoId: linha.quantidade,
    });
  }

  @override
  Future<void> guardarRascunho(Rascunho rascunho) => _db.transaction(() async {
    await _db.delete(_db.itensDoRascunho).go();
    await _db.batch(
      (lote) => lote.insertAll(_db.itensDoRascunho, [
        for (final MapEntry(key: produtoId, value: quantidade)
            in rascunho.itens.entries)
          ItensDoRascunhoCompanion.insert(
            produtoId: produtoId,
            quantidade: quantidade,
          ),
      ]),
    );
  });

  Future<void> _inserirItens(int listaId, Map<String, int> itens) async {
    for (final MapEntry(key: produtoId, value: quantidade) in itens.entries) {
      await _db
          .into(_db.itens)
          .insert(
            ItensCompanion.insert(
              listaId: listaId,
              produtoId: produtoId,
              quantidade: quantidade,
            ),
          );
    }
  }

  /// Listas com seus itens num join, que reage a mudanças nas duas
  /// tabelas. Ordem: lista mais recente primeiro; itens por inserção.
  JoinedSelectStatement<HasResultSet, dynamic> _listasComItens() =>
      _db.select(_db.listas).join([
        leftOuterJoin(_db.itens, _db.itens.listaId.equalsExp(_db.listas.id)),
      ])..orderBy([
        OrderingTerm.desc(_db.listas.id),
        OrderingTerm.asc(_db.itens.id),
      ]);

  List<Lista> _agrupar(List<TypedResult> linhas) {
    final listas = <int, ListaRow>{};
    final itens = <int, List<Item>>{};
    for (final linha in linhas) {
      final lista = linha.readTable(_db.listas);
      listas.putIfAbsent(lista.id, () => lista);
      final itensDaLista = itens.putIfAbsent(lista.id, () => []);
      final item = linha.readTableOrNull(_db.itens);
      if (item != null && _catalogo.produto(item.produtoId) != null) {
        itensDaLista.add(_toItem(item));
      }
    }
    return [
      for (final MapEntry(key: id, value: row) in listas.entries)
        _toLista(row, itens[id]!),
    ];
  }

  Lista _toLista(ListaRow row, List<Item> itens) => Lista(
    id: row.id,
    nome: NomeLista(row.nome),
    dataPrevista: switch (row.dataPrevista) {
      final texto? => DateTime.parse(texto),
      null => null,
    },
    itens: itens,
    concluida: row.concluida,
  );

  Item _toItem(ItemRow row) => Item(
    id: row.id,
    produtoId: row.produtoId,
    quantidade: Quantidade(row.quantidade),
    comprado: row.comprado,
  );

  /// Só a data, `AAAA-MM-DD`, para não mudar de dia com o fuso.
  static String? _dataParaTexto(DateTime? data) => data == null
      ? null
      : '${data.year.toString().padLeft(4, '0')}-'
            '${data.month.toString().padLeft(2, '0')}-'
            '${data.day.toString().padLeft(2, '0')}';
}
