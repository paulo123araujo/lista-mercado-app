import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/app/providers.dart';
import 'package:lista_mercado/features/lista/domain/nome_lista.dart';
import 'package:lista_mercado/features/lista/viewmodel/minhas_listas_view_model.dart';

import '../../../support/fake_lista_repository.dart';
import '../../../support/logger_em_memoria.dart';

void main() {
  late FakeListaRepository repo;
  late ProviderContainer container;

  setUp(() {
    repo = FakeListaRepository();
    container = ProviderContainer(
      overrides: [
        listaRepositoryProvider.overrideWithValue(repo),
        logger5WsProvider.overrideWithValue(LoggerEmMemoria()),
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
}
