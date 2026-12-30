import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/app/providers.dart';
import 'package:lista_mercado/features/lista/domain/nome_lista.dart';
import 'package:lista_mercado/features/lista/domain/rascunho.dart';
import 'package:lista_mercado/features/lista/viewmodel/minhas_listas_view_model.dart';

import '../../../support/fake_lista_repository.dart';
import '../../../support/logger_em_memoria.dart';

void main() {
  test('estado traz as listas do repositório na ordem dele', () async {
    final repo = FakeListaRepository();
    addTearDown(repo.fechar);
    final container = ProviderContainer(
      overrides: [
        listaRepositoryProvider.overrideWithValue(repo),
        logger5WsProvider.overrideWithValue(LoggerEmMemoria()),
      ],
    )..listen(minhasListasViewModelProvider, (_, _) {});
    addTearDown(container.dispose);
    await repo.criar(NomeLista('A'), null, Rascunho());
    await repo.criar(NomeLista('B'), null, Rascunho());

    await pumpEventQueue();
    final listas = container.read(minhasListasViewModelProvider).value!;

    expect(listas.map((l) => l.nome.valor), ['B', 'A']);
  });

  test('abertas primeiro, depois concluídas', () async {
    final repo = FakeListaRepository();
    addTearDown(repo.fechar);
    final container = ProviderContainer(
      overrides: [
        listaRepositoryProvider.overrideWithValue(repo),
        logger5WsProvider.overrideWithValue(LoggerEmMemoria()),
      ],
    )..listen(minhasListasViewModelProvider, (_, _) {});
    addTearDown(container.dispose);
    await repo.criar(NomeLista('Aberta antiga'), null, Rascunho());
    final concluida = await repo.criar(
      NomeLista('Concluída'),
      null,
      Rascunho(),
    );
    await repo.concluir(concluida.id);
    await repo.criar(NomeLista('Aberta nova'), null, Rascunho());

    await pumpEventQueue();
    final listas = container.read(minhasListasViewModelProvider).value!;

    expect(listas.map((l) => l.nome.valor), [
      'Aberta nova',
      'Aberta antiga',
      'Concluída',
    ]);
  });
}
