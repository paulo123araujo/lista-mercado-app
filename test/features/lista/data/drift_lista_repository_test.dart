import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/features/lista/data/app_database.dart';
import 'package:lista_mercado/features/lista/data/drift_lista_repository.dart';
import 'package:lista_mercado/features/lista/domain/catalogo_gerado.dart';
import 'package:lista_mercado/features/lista/domain/nome_lista.dart';
import 'package:lista_mercado/features/lista/domain/quantidade.dart';
import 'package:lista_mercado/features/lista/domain/rascunho.dart';

const _maca = 'hortifruti-maca';
const _pao = 'padaria-pao-frances';
const _agua = 'bebidas-agua';

void main() {
  late AppDatabase db;
  late DriftListaRepository repo;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = DriftListaRepository(db, catalogoPadrao);
  });

  tearDown(() => db.close());

  test('criar grava nome, data e itens com quantidade', () async {
    final lista = await repo.criar(
      NomeLista('Feira'),
      DateTime(2026, 12, 30),
      Rascunho(const {_maca: 6, _pao: 12}),
    );

    final lida = (await repo.observarLista(lista.id).first)!;
    expect(lida, lista);
    expect(lida.nome, NomeLista('Feira'));
    expect(lida.dataPrevista, DateTime(2026, 12, 30));
    expect(
      {for (final i in lida.itens) i.produtoId: i.quantidade},
      {_maca: Quantidade(6), _pao: Quantidade(12)},
    );
    expect(lida.itens.every((i) => !i.comprado), isTrue);
  });

  test('observarListas emite da mais recente para a mais antiga', () async {
    await repo.criar(NomeLista('A'), null, Rascunho());
    await repo.criar(NomeLista('B'), null, Rascunho());

    final listas = await repo.observarListas().first;

    expect(listas.map((l) => l.nome.valor), ['B', 'A']);
  });

  test('itens ficam só na própria lista', () async {
    final a = await repo.criar(
      NomeLista('A'),
      null,
      Rascunho(const {_maca: 1}),
    );
    final b = await repo.criar(NomeLista('B'), null, Rascunho());

    expect((await repo.observarLista(b.id).first)!.itens, isEmpty);
    final listas = await repo.observarListas().first;
    expect(listas.firstWhere((l) => l.id == a.id).itens, hasLength(1));
  });

  test('atualizarItem persiste o comprado', () async {
    final a = await repo.criar(
      NomeLista('A'),
      null,
      Rascunho(const {_maca: 1}),
    );

    await repo.atualizarItem(a.itens.single.alternarComprado());

    expect(
      (await repo.observarLista(a.id).first)!.itens.single.comprado,
      isTrue,
    );
  });

  test(
    'editar troca nome, data e itens e mantém o comprado de quem fica',
    () async {
      final a = await repo.criar(
        NomeLista('A'),
        null,
        Rascunho(const {_maca: 6, _pao: 12}),
      );
      final maca = a.itens.firstWhere((i) => i.produtoId == _maca);
      await repo.atualizarItem(maca.alternarComprado());

      await repo.editar(
        a.id,
        NomeLista('A2'),
        DateTime(2027, 1, 3),
        Rascunho(const {_maca: 3, _agua: 1}),
      );

      final lida = (await repo.observarLista(a.id).first)!;
      expect(lida.nome, NomeLista('A2'));
      expect(lida.dataPrevista, DateTime(2027, 1, 3));
      final porProduto = {for (final i in lida.itens) i.produtoId: i};
      expect(porProduto.keys, unorderedEquals([_maca, _agua]));
      expect(porProduto[_maca]!.quantidade, Quantidade(3));
      expect(porProduto[_maca]!.comprado, isTrue);
      expect(porProduto[_agua]!.comprado, isFalse);
    },
  );

  test('item de produto fora do catálogo fica de fora', () async {
    final a = await repo.criar(
      NomeLista('A'),
      null,
      Rascunho(const {_maca: 1}),
    );
    await db.customStatement(
      'INSERT INTO itens (lista_id, produto_id, quantidade, comprado) '
      "VALUES (${a.id}, 'sumiu-do-catalogo', 2, 0)",
    );

    final lida = (await repo.observarLista(a.id).first)!;

    expect(lida.itens.map((i) => i.produtoId), [_maca]);
  });

  test('concluir grava e as listas trazem o estado', () async {
    final a = await repo.criar(
      NomeLista('A'),
      null,
      Rascunho(const {_maca: 1}),
    );
    expect(a.concluida, isFalse);

    await repo.concluir(a.id);

    expect((await repo.observarLista(a.id).first)!.concluida, isTrue);
    expect((await repo.observarListas().first).single.concluida, isTrue);
  });

  test('observarLista de id inexistente emite null', () async {
    expect(await repo.observarLista(999).first, isNull);
  });

  test('data prevista volta no mesmo dia, sem hora', () async {
    final a = await repo.criar(
      NomeLista('A'),
      DateTime(2026, 12, 31, 23, 30),
      Rascunho(),
    );

    expect(
      (await repo.observarLista(a.id).first)!.dataPrevista,
      DateTime(2026, 12, 31),
    );
  });

  test('banco da versão 2 abre vazio e funciona', () async {
    await db.close();
    db = AppDatabase.forTesting(
      NativeDatabase.memory(
        setup: (raw) {
          raw
            ..execute(
              'CREATE TABLE listas (id INTEGER PRIMARY KEY AUTOINCREMENT, '
              'nome TEXT NOT NULL, data_prevista TEXT NULL)',
            )
            ..execute(
              'CREATE TABLE itens (id INTEGER PRIMARY KEY AUTOINCREMENT, '
              'lista_id INTEGER NOT NULL, nome TEXT NOT NULL, '
              'comprado INTEGER NOT NULL DEFAULT 0)',
            )
            ..execute("INSERT INTO listas (nome) VALUES ('velha')")
            ..execute(
              "INSERT INTO itens (lista_id, nome) VALUES (1, 'texto livre')",
            )
            ..execute('PRAGMA user_version = 2');
        },
      ),
    );
    repo = DriftListaRepository(db, catalogoPadrao);

    expect(await repo.observarListas().first, isEmpty);
    final a = await repo.criar(
      NomeLista('A'),
      null,
      Rascunho(const {_maca: 1}),
    );
    expect((await repo.observarLista(a.id).first)!.itens, hasLength(1));
  });

  test('guardarRascunho troca o anterior; vazio apaga', () async {
    expect(await repo.carregarRascunho(), Rascunho());

    await repo.guardarRascunho(Rascunho(const {_maca: 6, _pao: 2}));
    await repo.guardarRascunho(Rascunho(const {_maca: 1, _agua: 3}));
    expect(await repo.carregarRascunho(), Rascunho(const {_maca: 1, _agua: 3}));

    await repo.guardarRascunho(Rascunho());
    expect(await repo.carregarRascunho(), Rascunho());
  });

  test('rascunho lido não traz produto fora do catálogo', () async {
    await repo.guardarRascunho(
      Rascunho(const {_maca: 1, 'hortifruti-sumiu': 2}),
    );

    expect(await repo.carregarRascunho(), Rascunho(const {_maca: 1}));
  });

  test('editar lista que não existe falha e não deixa itens soltos', () async {
    await expectLater(
      repo.editar(99, NomeLista('X'), null, Rascunho(const {_maca: 1})),
      throwsA(isA<SqliteException>()),
    );

    expect(await db.select(db.itens).get(), isEmpty);
  });
}
