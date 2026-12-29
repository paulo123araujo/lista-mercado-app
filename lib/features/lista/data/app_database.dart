import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

@DataClassName('ItemRow')
class Itens extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nome => text()();
  BoolColumn get comprado => boolean().withDefault(const Constant(false))();
}

@DriftDatabase(tables: [Itens])
class AppDatabase extends _$AppDatabase {
  new() : super(driftDatabase(name: 'lista_mercado'));

  new forTesting(super.e);

  @override
  int get schemaVersion => 1;
}
