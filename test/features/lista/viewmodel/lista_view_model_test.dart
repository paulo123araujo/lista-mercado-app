import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/app/providers.dart';
import 'package:lista_mercado/core/log/log_5ws.dart';
import 'package:lista_mercado/features/lista/domain/lista.dart';
import 'package:lista_mercado/features/lista/domain/nome_lista.dart';
import 'package:lista_mercado/features/lista/domain/rascunho.dart';
import 'package:lista_mercado/features/lista/viewmodel/lista_view_model.dart';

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
      Rascunho(const {'hortifruti-maca': 6}),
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
    await vm().alternarComprado(lista.itens.single);

    expect(repo.listas.single.itens.single.comprado, isTrue);
    final (nivel, evento) = logger.registros.single;
    expect(nivel, NivelLog.info);
    expect(evento.oQue, 'item_alternado');
  });

  test('falha do repositório registra erro', () async {
    repo.falha = StateError('banco indisponível');

    await vm().alternarComprado(lista.itens.single);

    final (nivel, evento) = logger.registros.last;
    expect(nivel, NivelLog.erro);
    expect(evento.oQue, 'falha_ao_alternar_item');
  });

  test('sair da tela antes do banco responder não gera erro', () async {
    final viewModel = vm();
    repo.bloqueioAtualizacao = Completer<void>();

    final marcacao = viewModel.alternarComprado(lista.itens.single);
    assinatura.close();
    await pumpEventQueue();
    repo.bloqueioAtualizacao!.complete();

    await expectLater(marcacao, completes);
    expect(logger.registros.last.$2.oQue, 'item_alternado');
  });
}
