import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/features/lista/data/app_database.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('banco de versão mais nova (downgrade do app) não abre', () async {
    final db = AppDatabase.forTesting(
      NativeDatabase.memory(
        setup: (bruto) => bruto.execute('PRAGMA user_version = 99'),
      ),
    );
    addTearDown(db.close);

    await expectLater(
      db.customSelect('SELECT 1').get(),
      throwsA(isA<BancoMaisNovoQueOApp>()),
    );
  });
}
