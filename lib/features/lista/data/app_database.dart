import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:lista_mercado/features/lista/data/app_database.steps.dart';

part 'app_database.g.dart';

@DataClassName('ListaRow')
class Listas extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nome => text()();

  /// Só a data, `AAAA-MM-DD`, para não mudar de dia com o fuso.
  TextColumn get dataPrevista => text().nullable()();

  BoolColumn get concluida => boolean().withDefault(const Constant(false))();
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
  int get schemaVersion => 4;

  /// Da versão 3 em diante, migra passo a passo preservando os dados
  /// (passos e fotos do esquema gerados por `make migracoes`; ver
  /// docs/arquitetura.md). As versões 1 e 2 só tinham dados de teste e não
  /// têm foto: recriam o banco do zero. Banco de versão mais nova que a do
  /// app (app voltou para uma versão anterior) não abre: recriar apagaria
  /// os dados, e o esquema novo pode não servir para este app.
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, de, para) async {
      if (de > para) throw BancoMaisNovoQueOApp(de, para);
      if (de < 3) {
        for (final tabela in allTables.toList().reversed) {
          await m.deleteTable(tabela.actualTableName);
        }
        await m.createAll();
        return;
      }
      await _passoAPasso(m, de, para);
    },
  );

  static final OnUpgrade _passoAPasso = stepByStep(
    from3To4: (m, schema) async {
      await m.addColumn(schema.listas, schema.listas.concluida);
    },
  );
}

/// O banco no aparelho é de uma versão do app mais nova que esta.
class BancoMaisNovoQueOApp implements Exception {
  const new(this.versaoDoBanco, this.versaoDoApp);

  final int versaoDoBanco;
  final int versaoDoApp;

  @override
  String toString() =>
      'BancoMaisNovoQueOApp: banco na versão $versaoDoBanco, app na '
      '$versaoDoApp; instale a versão mais nova do app';
}
