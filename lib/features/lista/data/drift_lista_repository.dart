import 'package:drift/drift.dart';
import 'package:lista_mercado/features/lista/data/app_database.dart';
import 'package:lista_mercado/features/lista/domain/item.dart';
import 'package:lista_mercado/features/lista/domain/lista_repository.dart';
import 'package:lista_mercado/features/lista/domain/nome_item.dart';

class DriftListaRepository implements ListaRepository {
  new(this._db);

  final AppDatabase _db;

  @override
  Stream<List<Item>> observarItens() {
    final query = _db.select(_db.itens)
      ..orderBy([(t) => OrderingTerm.asc(t.id)]);
    return query.watch().map((rows) => rows.map(_toItem).toList());
  }

  @override
  Future<Item> adicionar(NomeItem nome) async {
    final row = await _db
        .into(_db.itens)
        .insertReturning(ItensCompanion.insert(nome: nome.valor));
    return _toItem(row);
  }

  @override
  Future<void> atualizar(Item item) async {
    await (_db.update(_db.itens)..where((t) => t.id.equals(item.id))).write(
      ItensCompanion(
        nome: Value(item.nome.valor),
        comprado: Value(item.comprado),
      ),
    );
  }

  @override
  Future<void> remover(int id) async {
    await (_db.delete(_db.itens)..where((t) => t.id.equals(id))).go();
  }

  Item _toItem(ItemRow row) =>
      Item(id: row.id, nome: NomeItem(row.nome), comprado: row.comprado);
}
