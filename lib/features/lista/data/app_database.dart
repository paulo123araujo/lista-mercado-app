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
  TextColumn get nome => text()();
  BoolColumn get comprado => boolean().withDefault(const Constant(false))();
}

@DriftDatabase(tables: [Listas, Itens])
class AppDatabase extends _$AppDatabase {
  new() : super(driftDatabase(name: 'lista_mercado'));

  new forTesting(super.e);

  @override
  int get schemaVersion => 2;

  /// A versão 1 só tinha dados de teste: recria o banco do zero.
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
