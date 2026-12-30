import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

@DataClassName('ListaRow')
class Listas extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nome => text()();

  /// Só a data, `AAAA-MM-DD`, para não mudar de dia com o fuso.
  TextColumn get dataPrevista => text().nullable()();
}

@DataClassName('ItemRow')
class Itens extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get listaId => integer().references(Listas, #id)();

  /// Id do produto no catálogo.
  TextColumn get produtoId => text()();
  IntColumn get quantidade => integer()();
  BoolColumn get comprado => boolean().withDefault(const Constant(false))();

  @override
  List<Set<Column>> get uniqueKeys => [
    {listaId, produtoId},
  ];
}

@DriftDatabase(tables: [Listas, Itens])
class AppDatabase extends _$AppDatabase {
  new() : super(driftDatabase(name: 'lista_mercado'));

  new forTesting(super.e);

  @override
  int get schemaVersion => 3;

  /// As versões 1 e 2 só tinham dados de teste: recria o banco do zero.
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, de, para) async {
      for (final tabela in allTables.toList().reversed) {
        await m.deleteTable(tabela.actualTableName);
      }
      await m.createAll();
    },
  );
}
