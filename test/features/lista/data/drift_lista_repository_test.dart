import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/features/lista/data/app_database.dart';
import 'package:lista_mercado/features/lista/data/drift_lista_repository.dart';

void main() {
  late AppDatabase db;
  late DriftListaRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = DriftListaRepository(db);
  });

  tearDown(() => db.close());

  test('adicionar retorna item com nome aparado e comprado=false', () async {
    final item = await repo.adicionar('  Leite ');

    expect(item.nome, 'Leite');
    expect(item.comprado, isFalse);
  });

  test('observarItens emite itens em ordem de inserção', () async {
    await repo.adicionar('Leite');
    await repo.adicionar('Pão');

    final itens = await repo.observarItens().first;

    expect(itens.map((i) => i.nome), ['Leite', 'Pão']);
  });

  test('alternarComprado inverte o estado', () async {
    final item = await repo.adicionar('Leite');

    await repo.alternarComprado(item.id);
    expect((await repo.observarItens().first).single.comprado, isTrue);

    await repo.alternarComprado(item.id);
    expect((await repo.observarItens().first).single.comprado, isFalse);
  });

  test('remover tira o item', () async {
    final item = await repo.adicionar('Leite');

    await repo.remover(item.id);

    expect(await repo.observarItens().first, isEmpty);
  });

  test('adicionar rejeita nome vazio', () async {
    await expectLater(repo.adicionar('   '), throwsArgumentError);

    expect(await repo.observarItens().first, isEmpty);
  });
}
