import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/app/providers.dart';
import 'package:lista_mercado/core/log/log_5ws.dart';
import 'package:lista_mercado/features/lista/domain/nome_lista.dart';
import 'package:lista_mercado/features/lista/viewmodel/minhas_listas_view_model.dart';

import '../../../support/fake_lista_repository.dart';
import '../../../support/logger_em_memoria.dart';

void main() {
  late FakeListaRepository repo;
  late LoggerEmMemoria logger;
  late ProviderContainer container;

  MinhasListasViewModel vm() =>
      container.read(minhasListasViewModelProvider.notifier);

  setUp(() {
    repo = FakeListaRepository();
    logger = LoggerEmMemoria();
    container = ProviderContainer(
      overrides: [
        listaRepositoryProvider.overrideWithValue(repo),
        logger5WsProvider.overrideWithValue(logger),
      ],
    )..listen(minhasListasViewModelProvider, (_, _) {});
  });

  tearDown(() async {
    container.dispose();
    await repo.fechar();
  });

  test('estado traz as listas do repositório na ordem dele', () async {
    await repo.criar(NomeLista('A'), null);
    await repo.criar(NomeLista('B'), null);

    await pumpEventQueue();
    final listas = container.read(minhasListasViewModelProvider).value!;

    expect(listas.map((l) => l.nome.valor), ['B', 'A']);
  });

  test('criar com nome válido salva e retorna true', () async {
    expect(await vm().criar('Feira', DateTime(2026, 12, 30)), isTrue);

    final lista = repo.listas.single;
    expect(lista.nome, NomeLista('Feira'));
    expect(lista.dataPrevista, DateTime(2026, 12, 30));
    final (nivel, evento) = logger.registros.single;
    expect(nivel, NivelLog.info);
    expect(evento.oQue, 'lista_criada');
    expect(evento.formatar(), isNot(contains('Feira')));
  });

  test(
    'criar com nome vazio retorna false, não salva e não loga o texto',
    () async {
      expect(await vm().criar('   ', null), isFalse);

      expect(repo.listas, isEmpty);
      final (nivel, evento) = logger.registros.single;
      expect(nivel, NivelLog.debug);
      expect(evento.oQue, 'nome_lista_recusado');
    },
  );

  test('falha do repositório retorna false e loga erro', () async {
    repo.falha = StateError('banco indisponível');

    expect(await vm().criar('Feira', null), isFalse);

    final (nivel, evento) = logger.registros.single;
    expect(nivel, NivelLog.erro);
    expect(evento.oQue, 'falha_ao_criar_lista');
  });

  test('toque duplo cria uma lista só', () async {
    repo.bloqueioCriacao = Completer<void>();

    final primeira = vm().criar('Feira', null);
    final segunda = vm().criar('Feira', null);
    repo.bloqueioCriacao!.complete();

    expect(await primeira, isTrue);
    expect(await segunda, isFalse);
    expect(repo.listas, hasLength(1));
  });
}
