import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/app/providers.dart';
import 'package:lista_mercado/features/lista/domain/nome_lista.dart';
import 'package:lista_mercado/features/lista/domain/rascunho.dart';
import 'package:lista_mercado/features/lista/view/detalhes_page.dart';
import 'package:lista_mercado/ui/tema/tema_app.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/fake_lista_repository.dart';
import '../../../support/logger_em_memoria.dart';

void main() {
  testWidgets('lista concluída: Comprar novamente fica no pé da tela', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1080, 2340)
      ..devicePixelRatio = 2.75;
    addTearDown(tester.view.reset);
    final repo = FakeListaRepository();
    addTearDown(repo.fechar);
    final lista = await repo.criar(
      NomeLista('Semana'),
      null,
      Rascunho(const {'hortifruti-maca': 1}),
    );
    await repo.atualizarItem(lista.itens.single.alternarComprado());
    await repo.concluir(lista.id);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          listaRepositoryProvider.overrideWithValue(repo),
          logger5WsProvider.overrideWithValue(LoggerEmMemoria()),
        ],
        child: MaterialApp(
          theme: temaApp(),
          home: DetalhesPage(listaId: lista.id),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final altura =
        tester.view.physicalSize.height / tester.view.devicePixelRatio;
    final botao = tester.getRect(find.text('Comprar novamente'));
    expect(botao.bottom, greaterThan(altura - 100));
    expect(find.text('Editar'), findsNothing);
    expect(find.text('Ir às compras'), findsNothing);
  });
}
