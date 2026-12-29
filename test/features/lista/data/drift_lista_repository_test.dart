import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/features/lista/data/app_database.dart';
import 'package:lista_mercado/features/lista/data/drift_lista_repository.dart';
import 'package:lista_mercado/features/lista/domain/nome_item.dart';
import 'package:lista_mercado/features/lista/domain/nome_lista.dart';

void main() {
  late AppDatabase db;
  late DriftListaRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = DriftListaRepository(db);
  });

  tearDown(() => db.close());

  test('criar devolve a lista com nome e data, sem itens', () async {
    final lista = await repo.criar(NomeLista('Feira'), DateTime(2026, 12, 30));

    expect(lista.nome, NomeLista('Feira'));
    expect(lista.dataPrevista, DateTime(2026, 12, 30));
    expect(lista.itens, isEmpty);
    expect(await repo.observarLista(lista.id).first, lista);
  });

  test('observarListas emite da mais recente para a mais antiga', () async {
    await repo.criar(NomeLista('A'), null);
    await repo.criar(NomeLista('B'), null);

    final listas = await repo.observarListas().first;

    expect(listas.map((l) => l.nome.valor), ['B', 'A']);
  });

  test('itens ficam só na própria lista', () async {
    final a = await repo.criar(NomeLista('A'), null);
    final b = await repo.criar(NomeLista('B'), null);

    final leite = await repo.adicionarItem(a.id, NomeItem('Leite'));

    expect((await repo.observarLista(a.id).first)!.itens, [leite]);
    expect((await repo.observarLista(b.id).first)!.itens, isEmpty);
    final listas = await repo.observarListas().first;
    expect(listas.firstWhere((l) => l.id == a.id).itens, [leite]);
    expect(listas.firstWhere((l) => l.id == b.id).itens, isEmpty);
  });

  test('itens da lista em ordem de inserção', () async {
    final a = await repo.criar(NomeLista('A'), null);
    await repo.adicionarItem(a.id, NomeItem('Leite'));
    await repo.adicionarItem(a.id, NomeItem('Pão'));

    final itens = (await repo.observarLista(a.id).first)!.itens;

    expect(itens.map((i) => i.nome.valor), ['Leite', 'Pão']);
    expect(itens.every((i) => !i.comprado), isTrue);
  });

  test('atualizarItem persiste o estado do item', () async {
    final a = await repo.criar(NomeLista('A'), null);
    final item = await repo.adicionarItem(a.id, NomeItem('Leite'));

    await repo.atualizarItem(item.alternarComprado());

    expect(
      (await repo.observarLista(a.id).first)!.itens.single.comprado,
      isTrue,
    );
  });

  test('removerItem tira o item', () async {
    final a = await repo.criar(NomeLista('A'), null);
    final item = await repo.adicionarItem(a.id, NomeItem('Leite'));

    await repo.removerItem(item.id);

    expect((await repo.observarLista(a.id).first)!.itens, isEmpty);
  });

  test('observarLista de id inexistente emite null', () async {
    expect(await repo.observarLista(999).first, isNull);
  });

  test('data prevista volta no mesmo dia, sem hora', () async {
    final a = await repo.criar(NomeLista('A'), DateTime(2026, 12, 31, 23, 30));

    expect(
      (await repo.observarLista(a.id).first)!.dataPrevista,
      DateTime(2026, 12, 31),
    );
  });

  test('banco da versão 1 abre vazio e funciona', () async {
    await db.close();
    db = AppDatabase.forTesting(
      NativeDatabase.memory(
        setup: (raw) {
          raw
            ..execute(
              'CREATE TABLE itens (id INTEGER PRIMARY KEY AUTOINCREMENT, '
              'nome TEXT NOT NULL, comprado INTEGER NOT NULL DEFAULT 0)',
            )
            ..execute("INSERT INTO itens (nome) VALUES ('velho')")
            ..execute('PRAGMA user_version = 1');
        },
      ),
    );
    repo = DriftListaRepository(db);

    expect(await repo.observarListas().first, isEmpty);
    final a = await repo.criar(NomeLista('A'), null);
    expect(await repo.adicionarItem(a.id, NomeItem('Leite')), isNotNull);
  });
}
