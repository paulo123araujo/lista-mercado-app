import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/app/providers.dart';
import 'package:lista_mercado/core/log/log_5ws.dart';
import 'package:lista_mercado/features/lista/domain/lista.dart';
import 'package:lista_mercado/features/lista/domain/nome_lista.dart';
import 'package:lista_mercado/features/lista/domain/rascunho.dart';
import 'package:lista_mercado/features/lista/viewmodel/montagem_view_model.dart';

import '../../../support/fake_lista_repository.dart';
import '../../../support/logger_em_memoria.dart';

const _maca = 'hortifruti-maca';
const _pao = 'padaria-pao-frances';

void main() {
  late FakeListaRepository repo;
  late LoggerEmMemoria logger;
  late ProviderContainer container;

  MontagemViewModel vm() => container.read(montagemViewModelProvider.notifier);
  EstadoMontagem estado() => container.read(montagemViewModelProvider);

  setUp(() {
    repo = FakeListaRepository();
    logger = LoggerEmMemoria();
    container = ProviderContainer(
      overrides: [
        listaRepositoryProvider.overrideWithValue(repo),
        logger5WsProvider.overrideWithValue(logger),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await repo.fechar();
  });

  test('iniciarNova começa vazio; aumentar e diminuir mudam o rascunho', () {
    vm()
      ..iniciarNova()
      ..aumentar(_maca)
      ..aumentar(_maca)
      ..aumentar(_pao)
      ..diminuir(_pao);

    expect(estado().rascunho, Rascunho(const {_maca: 2}));
    expect(estado().modo, const ModoNova());
  });

  test('categorias visíveis seguem a busca de categoria', () {
    vm().buscarCategoria('padaria');

    expect(container.read(categoriasVisiveisProvider).map((c) => c.id), [
      'padaria',
    ]);
  });

  test('produtos visíveis seguem a busca de produto, por categoria', () {
    vm().buscarProduto('MAÇÃ');

    expect(
      container.read(produtosVisiveisProvider('hortifruti')).map((p) => p.id),
      [_maca],
    );
  });

  test('abrir categoria leva a busca de categoria para a de produto', () {
    vm()
      ..buscarProduto('pao')
      ..buscarCategoria('maçã')
      ..abrirCategoria('hortifruti');

    expect(estado().buscaProduto, 'maçã');
  });

  test('mudar quantidade não recalcula categorias nem produtos visíveis', () {
    var avisos = 0;
    container
      ..listen(categoriasVisiveisProvider, (_, _) => avisos++)
      ..listen(produtosVisiveisProvider('hortifruti'), (_, _) => avisos++);

    vm()
      ..aumentar(_maca)
      ..diminuir(_maca);
    container
      ..read(categoriasVisiveisProvider)
      ..read(produtosVisiveisProvider('hortifruti'));

    expect(avisos, 0);
  });

  test('nome e data digitados ficam guardados ao voltar e avançar', () {
    vm()
      ..iniciarNova()
      ..mudarNome('Feira')
      ..mudarData(DateTime(2026, 12, 30));

    expect(estado().nome, 'Feira');
    expect(estado().data, DateTime(2026, 12, 30));

    vm()
      ..aumentar(_maca)
      ..iniciarNova();
    expect(estado().nome, isEmpty);
    expect(estado().data, isNull);
  });

  test('iniciarNova limpa as buscas', () {
    vm()
      ..buscarCategoria('pad')
      ..buscarProduto('maca')
      ..iniciarNova();

    expect(estado().buscaCategoria, isEmpty);
    expect(estado().buscaProduto, isEmpty);
  });

  test('sair sem salvar de uma lista nova guarda o rascunho', () {
    vm()
      ..iniciarNova()
      ..aumentar(_maca)
      ..sairSemSalvar()
      ..iniciarNova();

    expect(estado().rascunho, Rascunho(const {_maca: 1}));
  });

  test('editar e sair não mexe no rascunho guardado', () async {
    final lista = await repo.criar(
      NomeLista('Feira'),
      DateTime(2026, 12, 30),
      Rascunho(const {_pao: 12}),
    );
    vm()
      ..iniciarNova()
      ..aumentar(_maca)
      ..sairSemSalvar()
      ..iniciarEdicao(lista);

    expect(estado().rascunho, Rascunho(const {_pao: 12}));
    expect(estado().modo, ModoEditar(lista.id));
    expect(estado().nome, 'Feira');
    expect(estado().data, DateTime(2026, 12, 30));

    vm()
      ..aumentar(_pao)
      ..sairSemSalvar()
      ..iniciarNova();

    expect(estado().rascunho, Rascunho(const {_maca: 1}));
    expect(repo.listas.single.itens.single.quantidade.valor, 12);
  });

  test(
    'salvar lista nova cria, limpa o rascunho e o guardado e loga',
    () async {
      vm()
        ..iniciarNova()
        ..aumentar(_maca);

      expect(await vm().salvar('Feira', DateTime(2026, 12, 30)), isTrue);

      final lista = repo.listas.single;
      expect(lista.nome, NomeLista('Feira'));
      expect(lista.itens.single.produtoId, _maca);
      vm().iniciarNova();
      expect(estado().rascunho.vazio, isTrue);
      final (nivel, evento) = logger.registros.single;
      expect(nivel, NivelLog.info);
      expect(evento.oQue, 'lista_criada');
      expect(evento.formatar(), isNot(contains('Feira')));
    },
  );

  test('salvar na edição edita a lista e loga', () async {
    final lista = await repo.criar(NomeLista('Feira'), null, Rascunho());
    vm()
      ..iniciarEdicao(lista)
      ..aumentar(_maca);

    expect(await vm().salvar('Feira 2', null), isTrue);

    expect(repo.edicoes, [lista.id]);
    expect(repo.listas.single.nome, NomeLista('Feira 2'));
    expect(logger.registros.single.$2.oQue, 'lista_editada');
  });

  test('nome vazio retorna false, não salva e não loga o texto', () async {
    vm()
      ..iniciarNova()
      ..aumentar(_maca);

    expect(await vm().salvar('   ', null), isFalse);

    expect(repo.listas, isEmpty);
    final (nivel, evento) = logger.registros.single;
    expect(nivel, NivelLog.debug);
    expect(evento.oQue, 'nome_lista_recusado');
  });

  test('falha do repositório retorna false e loga erro', () async {
    vm().iniciarNova();
    repo.falha = StateError('banco indisponível');

    expect(await vm().salvar('Feira', null), isFalse);

    final (nivel, evento) = logger.registros.single;
    expect(nivel, NivelLog.erro);
    expect(evento.oQue, 'falha_ao_salvar_lista');
  });

  test('toque duplo cria uma lista só', () async {
    vm().iniciarNova();
    repo.bloqueioGravacao = Completer<void>();

    final primeira = vm().salvar('Feira', null);
    final segunda = vm().salvar('Feira', null);
    repo.bloqueioGravacao!.complete();

    expect(await primeira, isTrue);
    expect(await segunda, isFalse);
    expect(repo.listas, hasLength(1));
  });

  group('repetir (comprar novamente)', () {
    Future<Lista> concluidaTodaMarcada() async {
      final lista = await repo.criar(
        NomeLista('Feira'),
        DateTime(2026, 12, 30),
        Rascunho(const {_maca: 6, _pao: 12}),
      );
      for (final item in lista.itens) {
        await repo.atualizarItem(item.alternarComprado());
      }
      await repo.concluir(lista.id);
      return repo.listas.single;
    }

    test('iniciarRepeticao parte dos itens e do nome, sem data', () async {
      final concluida = await concluidaTodaMarcada();

      vm().iniciarRepeticao(concluida);

      expect(estado().modo, const ModoRepetir());
      expect(estado().rascunho, Rascunho(const {_maca: 6, _pao: 12}));
      expect(estado().nome, 'Feira');
      expect(estado().data, isNull);
    });

    test('salvar cria lista nova desmarcada, sem mexer na concluída nem no '
        'rascunho guardado', () async {
      final concluida = await concluidaTodaMarcada();
      vm()
        ..iniciarNova()
        ..aumentar(_maca)
        ..sairSemSalvar()
        ..iniciarRepeticao(concluida);
      logger.registros.clear();

      expect(await vm().salvar('Feira', null), isTrue);

      expect(repo.listas, hasLength(2));
      final nova = repo.listas.first;
      expect(nova.id, isNot(concluida.id));
      expect(nova.concluida, isFalse);
      expect(
        {for (final i in nova.itens) i.produtoId: i.quantidade.valor},
        {_maca: 6, _pao: 12},
      );
      expect(nova.itens.every((i) => !i.comprado), isTrue);
      final antiga = repo.listas.last;
      expect(antiga.concluida, isTrue);
      expect(antiga.itens.every((i) => i.comprado), isTrue);
      expect(logger.registros.single.$2.oQue, 'lista_recomprada');
      vm().iniciarNova();
      expect(estado().rascunho, Rascunho(const {_maca: 1}));
    });

    test('sair sem salvar não cria nada e mantém o guardado', () async {
      final concluida = await concluidaTodaMarcada();
      vm()
        ..iniciarNova()
        ..aumentar(_pao)
        ..sairSemSalvar()
        ..iniciarRepeticao(concluida)
        ..sairSemSalvar()
        ..iniciarNova();

      expect(repo.listas, hasLength(1));
      expect(estado().rascunho, Rascunho(const {_pao: 1}));
    });

    test('toque duplo cria uma lista só', () async {
      final concluida = await concluidaTodaMarcada();
      vm().iniciarRepeticao(concluida);
      repo.bloqueioGravacao = Completer<void>();

      final primeira = vm().salvar('Feira', null);
      final segunda = vm().salvar('Feira', null);
      repo.bloqueioGravacao!.complete();

      expect(await primeira, isTrue);
      expect(await segunda, isFalse);
      expect(repo.listas, hasLength(2));
    });
  });
}
