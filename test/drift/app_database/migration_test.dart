// dart format width=80
import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/features/lista/data/app_database.dart';

import 'generated/schema.dart';

import 'generated/schema_v3.dart' as v3;
import 'generated/schema_v4.dart' as v4;
import 'generated/schema_v5.dart' as v5;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  group('simple database migrations', () {
    // These simple tests verify all possible schema updates with a simple (no
    // data) migration. This is a quick way to ensure that written database
    // migrations properly alter the schema.
    const versions = GeneratedHelper.versions;
    for (final (i, fromVersion) in versions.indexed) {
      group('from $fromVersion', () {
        for (final toVersion in versions.skip(i + 1)) {
          test('to $toVersion', () async {
            final schema = await verifier.schemaAt(fromVersion);
            final db = AppDatabase.forTesting(schema.newConnection());
            await verifier.migrateAndValidate(db, toVersion);
            await db.close();
          });
        }
      });
    }
  });

  // Listas e itens que já existem no aparelho continuam iguais; todas as
  // listas ficam abertas.
  test('migração da v3 para a v4 preserva listas e itens', () async {
    final oldListasData = <v3.ListasData>[
      const v3.ListasData(id: 1, nome: 'Feira', dataPrevista: '2026-12-30'),
      const v3.ListasData(id: 2, nome: 'Churrasco'),
    ];
    final expectedNewListasData = <v4.ListasData>[
      const v4.ListasData(
        id: 1,
        nome: 'Feira',
        dataPrevista: '2026-12-30',
        concluida: 0,
      ),
      const v4.ListasData(id: 2, nome: 'Churrasco', concluida: 0),
    ];

    // comprado: 1 = sim, 0 = não (inteiro no SQLite)
    const itens = [
      (1, 1, 'hortifruti-maca', 6, 1),
      (2, 1, 'padaria-pao-frances', 12, 0),
    ];
    final oldItensData = <v3.ItensData>[
      for (final (id, listaId, produtoId, quantidade, comprado) in itens)
        v3.ItensData(
          id: id,
          listaId: listaId,
          produtoId: produtoId,
          quantidade: quantidade,
          comprado: comprado,
        ),
    ];
    final expectedNewItensData = <v4.ItensData>[
      for (final (id, listaId, produtoId, quantidade, comprado) in itens)
        v4.ItensData(
          id: id,
          listaId: listaId,
          produtoId: produtoId,
          quantidade: quantidade,
          comprado: comprado,
        ),
    ];

    await verifier.testWithDataIntegrity(
      oldVersion: 3,
      newVersion: 4,
      createOld: v3.DatabaseAtV3.new,
      createNew: v4.DatabaseAtV4.new,
      openTestedDatabase: AppDatabase.forTesting,
      createItems: (batch, oldDb) {
        batch
          ..insertAll(oldDb.listas, oldListasData)
          ..insertAll(oldDb.itens, oldItensData);
      },
      validateItems: (newDb) async {
        expect(expectedNewListasData, await newDb.select(newDb.listas).get());
        expect(expectedNewItensData, await newDb.select(newDb.itens).get());
      },
    );
  });

  test('migração da v4 para a v5 preserva listas e itens', () async {
    await verifier.testWithDataIntegrity(
      oldVersion: 4,
      newVersion: 5,
      createOld: v4.DatabaseAtV4.new,
      createNew: v5.DatabaseAtV5.new,
      openTestedDatabase: AppDatabase.forTesting,
      createItems: (batch, oldDb) {
        batch
          ..insert(
            oldDb.listas,
            const v4.ListasData(
              id: 1,
              nome: 'Feira',
              dataPrevista: '2026-12-30',
              concluida: 1,
            ),
          )
          ..insert(
            oldDb.itens,
            const v4.ItensData(
              id: 1,
              listaId: 1,
              produtoId: 'hortifruti-maca',
              quantidade: 6,
              comprado: 1,
            ),
          );
      },
      validateItems: (newDb) async {
        expect(await newDb.select(newDb.listas).get(), [
          const v5.ListasData(
            id: 1,
            nome: 'Feira',
            dataPrevista: '2026-12-30',
            concluida: 1,
          ),
        ]);
        expect(await newDb.select(newDb.itens).get(), [
          const v5.ItensData(
            id: 1,
            listaId: 1,
            produtoId: 'hortifruti-maca',
            quantidade: 6,
            comprado: 1,
          ),
        ]);
        expect(await newDb.select(newDb.itensDoRascunho).get(), isEmpty);
      },
    );
  });
}
