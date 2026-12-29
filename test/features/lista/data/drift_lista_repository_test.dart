import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/features/lista/data/app_database.dart';
import 'package:lista_mercado/features/lista/data/drift_lista_repository.dart';
import 'package:lista_mercado/features/lista/domain/nome_item.dart';

void main() {
  late AppDatabase db;
  late DriftListaRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = DriftListaRepository(db);
  });

  tearDown(() => db.close());

  test('adicionar persiste item não comprado', () async {
    final item = await repo.adicionar(NomeItem('Leite'));

    expect(await repo.observarItens().first, [item]);
    expect(item.comprado, isFalse);
  });

  test('observarItens emite itens em ordem de inserção', () async {
    await repo.adicionar(NomeItem('Leite'));
    await repo.adicionar(NomeItem('Pão'));

    final itens = await repo.observarItens().first;

    expect(itens.map((i) => i.nome.valor), ['Leite', 'Pão']);
  });

  test('atualizar persiste o estado do item', () async {
    final item = await repo.adicionar(NomeItem('Leite'));

    await repo.atualizar(item.alternarComprado());

    expect((await repo.observarItens().first).single.comprado, isTrue);
  });

  test('remover tira o item', () async {
    final item = await repo.adicionar(NomeItem('Leite'));

    await repo.remover(item.id);

    expect(await repo.observarItens().first, isEmpty);
  });
}
