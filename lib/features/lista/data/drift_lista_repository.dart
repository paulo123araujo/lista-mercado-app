import 'package:drift/drift.dart';
import 'package:lista_mercado/features/lista/data/app_database.dart';
import 'package:lista_mercado/features/lista/domain/item.dart';
import 'package:lista_mercado/features/lista/domain/lista.dart';
import 'package:lista_mercado/features/lista/domain/lista_repository.dart';
import 'package:lista_mercado/features/lista/domain/nome_item.dart';
import 'package:lista_mercado/features/lista/domain/nome_lista.dart';

class DriftListaRepository implements ListaRepository {
  new(this._db);

  final AppDatabase _db;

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
  Future<Lista> criar(NomeLista nome, DateTime? dataPrevista) async {
    final row = await _db
        .into(_db.listas)
        .insertReturning(
          ListasCompanion.insert(
            nome: nome.valor,
            dataPrevista: Value(
              dataPrevista == null ? null : _paraTexto(dataPrevista),
            ),
          ),
        );
    return _toLista(row, const []);
  }

  @override
  Future<Item> adicionarItem(int listaId, NomeItem nome) async {
    final row = await _db
        .into(_db.itens)
        .insertReturning(
          ItensCompanion.insert(listaId: listaId, nome: nome.valor),
        );
    return _toItem(row);
  }

  @override
  Future<void> atualizarItem(Item item) async {
    await (_db.update(_db.itens)..where((t) => t.id.equals(item.id))).write(
      ItensCompanion(
        nome: Value(item.nome.valor),
        comprado: Value(item.comprado),
      ),
    );
  }

  @override
  Future<void> removerItem(int id) async {
    await (_db.delete(_db.itens)..where((t) => t.id.equals(id))).go();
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
      if (item != null) itensDaLista.add(_toItem(item));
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
  );

  Item _toItem(ItemRow row) =>
      Item(id: row.id, nome: NomeItem(row.nome), comprado: row.comprado);

  static String _paraTexto(DateTime data) =>
      '${data.year.toString().padLeft(4, '0')}-'
      '${data.month.toString().padLeft(2, '0')}-'
      '${data.day.toString().padLeft(2, '0')}';
}
