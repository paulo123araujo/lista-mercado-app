import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/app/providers.dart';
import 'package:lista_mercado/core/log/log_5ws.dart';
import 'package:lista_mercado/features/lista/domain/lista.dart';
import 'package:lista_mercado/features/lista/domain/nome_lista.dart';
import 'package:lista_mercado/features/lista/domain/rascunho.dart';
import 'package:lista_mercado/features/lista/viewmodel/lista_view_model.dart';
import 'package:lista_mercado/features/lista/viewmodel/resultado_acao.dart';

import '../../../support/fake_lista_repository.dart';
import '../../../support/logger_em_memoria.dart';

void main() {
  late FakeListaRepository repo;
  late LoggerEmMemoria logger;
  late ProviderContainer container;
  late Lista lista;
  late ProviderSubscription<AsyncValue<Lista?>> assinatura;

  ListaViewModel vm() =>
      container.read(listaViewModelProvider(lista.id).notifier);

  setUp(() async {
    repo = FakeListaRepository();
    lista = await repo.criar(
      NomeLista('Feira'),
      null,
      Rascunho(const {'hortifruti-maca': 6, 'padaria-pao-frances': 2}),
    );
    logger = LoggerEmMemoria();
    container = ProviderContainer(
      overrides: [
        listaRepositoryProvider.overrideWithValue(repo),
        logger5WsProvider.overrideWithValue(logger),
      ],
    );
    assinatura = container.listen(listaViewModelProvider(lista.id), (_, _) {});
    await container.read(listaViewModelProvider(lista.id).future);
  });

  tearDown(() async {
    container.dispose();
    await repo.fechar();
  });

  test('alternarComprado persiste o item invertido e loga', () async {
    await vm().alternarComprado(lista.itens.first);

    expect(repo.listas.single.itens.first.comprado, isTrue);
    final (nivel, evento) = logger.registros.single;
    expect(nivel, NivelLog.info);
    expect(evento.oQue, 'item_alternado');
  });

  test(
    'dois toques antes do banco responder voltam ao valor inicial',
    () async {
      repo.bloqueioAtualizacao = Completer<void>();
      final exibido = lista.itens.first;

      final primeiro = vm().alternarComprado(exibido);
      final segundo = vm().alternarComprado(exibido);
      repo.bloqueioAtualizacao!.complete();
      await Future.wait([primeiro, segundo]);

      expect(repo.listas.single.itens.first.comprado, isFalse);
    },
  );

  test('falha do repositório registra erro', () async {
    repo.falha = StateError('banco indisponível');

    expect(
      await vm().alternarComprado(lista.itens.first),
      ResultadoAcao.falhou,
    );

    final (nivel, evento) = logger.registros.last;
    expect(nivel, NivelLog.erro);
    expect(evento.oQue, 'falha_ao_alternar_item');
  });

  test('sair da tela antes do banco responder não gera erro', () async {
    final viewModel = vm();
    repo.bloqueioAtualizacao = Completer<void>();

    final marcacao = viewModel.alternarComprado(lista.itens.first);
    assinatura.close();
    await pumpEventQueue();
    repo.bloqueioAtualizacao!.complete();

    await expectLater(marcacao, completes);
    expect(logger.registros.last.$2.oQue, 'item_alternado');
  });

  group('concluir', () {
    Future<void> marcarTudo() async {
      for (final item in lista.itens) {
        await vm().alternarComprado(item);
      }
      await pumpEventQueue();
      logger.registros.clear();
    }

    test('com tudo marcado conclui, grava e loga', () async {
      await marcarTudo();

      expect(await vm().concluir(), ResultadoAcao.feita);

      expect(repo.listas.single.concluida, isTrue);
      final (nivel, evento) = logger.registros.single;
      expect(nivel, NivelLog.info);
      expect(evento.oQue, 'lista_concluida');
    });

    test('com item desmarcado é recusado e nada é gravado', () async {
      await vm().alternarComprado(lista.itens.first);
      await pumpEventQueue();
      logger.registros.clear();

      expect(await vm().concluir(), ResultadoAcao.ignorada);

      expect(repo.listas.single.concluida, isFalse);
      final (nivel, evento) = logger.registros.single;
      expect(nivel, NivelLog.debug);
      expect(evento.oQue, 'conclusao_recusada');
    });

    test('desmarcar e concluir antes do banco responder é recusado', () async {
      await marcarTudo();
      repo.bloqueioAtualizacao = Completer<void>();
      final itemMarcado = repo.listas.single.itens.first;

      final desmarcacao = vm().alternarComprado(itemMarcado);
      final concluiu = await vm().concluir();
      repo.bloqueioAtualizacao!.complete();
      await desmarcacao;

      expect(concluiu, ResultadoAcao.ignorada);
      expect(repo.listas.single.concluida, isFalse);
    });

    test('falha do repositório retorna falhou e loga erro', () async {
      await marcarTudo();
      repo.falha = StateError('banco indisponível');

      expect(await vm().concluir(), ResultadoAcao.falhou);

      expect(logger.registros.single.$2.oQue, 'falha_ao_concluir_lista');
    });

    test(
      'depois de concluir, nova chamada é recusada sem ler o banco',
      () async {
        await marcarTudo();
        expect(await vm().concluir(), ResultadoAcao.feita);
        logger.registros.clear();

        expect(await vm().concluir(), ResultadoAcao.ignorada);

        final (nivel, evento) = logger.registros.single;
        expect(nivel, NivelLog.debug);
        expect(evento.porQue, 'em_andamento');
      },
    );

    test('toque duplo conclui uma vez só', () async {
      await marcarTudo();
      repo.bloqueioConclusao = Completer<void>();

      final primeira = vm().concluir();
      final segunda = vm().concluir();
      repo.bloqueioConclusao!.complete();

      expect(await primeira, ResultadoAcao.feita);
      expect(await segunda, ResultadoAcao.ignorada);
      expect(
        logger.registros.where((r) => r.$2.oQue == 'lista_concluida'),
        hasLength(1),
      );
    });
  });
}
