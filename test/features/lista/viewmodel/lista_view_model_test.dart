import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/app/providers.dart';
import 'package:lista_mercado/core/log/log_5ws.dart';
import 'package:lista_mercado/features/lista/domain/nome_item.dart';
import 'package:lista_mercado/features/lista/viewmodel/lista_view_model.dart';

import '../../../support/fake_lista_repository.dart';
import '../../../support/logger_em_memoria.dart';

void main() {
  late FakeListaRepository repo;
  late LoggerEmMemoria logger;
  late ProviderContainer container;

  ListaViewModel vm() => container.read(listaViewModelProvider.notifier);

  setUp(() async {
    repo = FakeListaRepository();
    logger = LoggerEmMemoria();
    container = ProviderContainer(
      overrides: [
        listaRepositoryProvider.overrideWithValue(repo),
        logger5WsProvider.overrideWithValue(logger),
      ],
    )..listen(listaViewModelProvider, (_, _) {});
    await container.read(listaViewModelProvider.future);
  });

  tearDown(() async {
    container.dispose();
    await repo.fechar();
  });

  test('adicionar com texto válido salva e retorna true', () async {
    expect(await vm().adicionar('Leite'), isTrue);

    expect(repo.itens.single.nome, NomeItem('Leite'));
  });

  test(
    'adicionar com texto vazio retorna false, não salva e não loga o texto',
    () async {
      expect(await vm().adicionar('   '), isFalse);

      expect(repo.itens, isEmpty);
      final (nivel, evento) = logger.registros.single;
      expect(nivel, NivelLog.debug);
      expect(evento.oQue, 'nome_item_recusado');
      expect(evento.porQue, 'nome_vazio');
    },
  );

  test(
    'adicionar registra item_adicionado com quem=usuario e como=ui',
    () async {
      await vm().adicionar('Leite');

      final (nivel, evento) = logger.registros.single;
      expect(nivel, NivelLog.info);
      expect(evento.oQue, 'item_adicionado');
      expect(evento.quem, 'usuario');
      expect(evento.como, 'ui');
      expect(evento.formatar(), isNot(contains('Leite')));
    },
  );

  test('alternarComprado persiste o item invertido', () async {
    await vm().adicionar('Leite');

    await vm().alternarComprado(repo.itens.single);

    expect(repo.itens.single.comprado, isTrue);
  });

  test(
    'remover tira o item do estado antes do repositório confirmar',
    () async {
      await vm().adicionar('Leite');
      await pumpEventQueue();
      final item = container.read(listaViewModelProvider).value!.single;
      repo.bloqueioRemocao = Completer<void>();

      final remocao = vm().remover(item);

      expect(container.read(listaViewModelProvider).value, isEmpty);
      expect(repo.itens, isNotEmpty);
      repo.bloqueioRemocao!.complete();
      await remocao;
      expect(repo.itens, isEmpty);
    },
  );

  group('quando o repositório falha', () {
    final erro = StateError('banco indisponível');

    void esperarErroLogado(String oQue) {
      final (nivel, evento) = logger.registros.last;
      expect(nivel, NivelLog.erro);
      expect(evento.oQue, oQue);
    }

    test('adicionar retorna false e registra erro', () async {
      repo.falha = erro;

      expect(await vm().adicionar('Leite'), isFalse);
      esperarErroLogado('falha_ao_adicionar_item');
    });

    test('alternarComprado registra erro', () async {
      await vm().adicionar('Leite');
      repo.falha = erro;

      await vm().alternarComprado(repo.itens.single);

      esperarErroLogado('falha_ao_alternar_item');
    });

    test('remover devolve o item ao estado e registra erro', () async {
      await vm().adicionar('Leite');
      await pumpEventQueue();
      final item = container.read(listaViewModelProvider).value!.single;
      repo.falha = erro;

      await vm().remover(item);

      expect(container.read(listaViewModelProvider).value, [item]);
      esperarErroLogado('falha_ao_remover_item');
    });
  });
}
