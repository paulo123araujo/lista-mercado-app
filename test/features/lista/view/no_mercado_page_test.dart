import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/app/providers.dart';
import 'package:lista_mercado/features/lista/domain/lista.dart';
import 'package:lista_mercado/features/lista/domain/nome_lista.dart';
import 'package:lista_mercado/features/lista/domain/rascunho.dart';
import 'package:lista_mercado/features/lista/view/no_mercado_page.dart';
import 'package:lista_mercado/features/lista/view/textos_lista.dart';
import 'package:lista_mercado/ui/tema/tema_app.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/fake_lista_repository.dart';
import '../../../support/logger_em_memoria.dart';

/// Abre a tela com uma lista de maçã (comprada) e pão (não comprado).
Future<FakeListaRepository> _montar(
  WidgetTester tester, {
  bool semAnimacao = false,
}) async {
  tester.view
    ..physicalSize = const Size(1080, 2340)
    ..devicePixelRatio = 2.75;
  addTearDown(tester.view.reset);
  final repo = FakeListaRepository();
  addTearDown(repo.fechar);
  final lista = await repo.criar(
    NomeLista('Feira'),
    null,
    Rascunho(const {'hortifruti-maca': 6, 'padaria-pao-frances': 2}),
  );
  await repo.atualizarItem(lista.itens.first.alternarComprado());
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        listaRepositoryProvider.overrideWithValue(repo),
        logger5WsProvider.overrideWithValue(LoggerEmMemoria()),
      ],
      child: MaterialApp(
        theme: temaApp(),
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(disableAnimations: semAnimacao),
            child: NoMercadoPage(listaId: lista.id),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repo;
}

void main() {
  testWidgets('Concluir lista só aparece com tudo marcado', (tester) async {
    await _montar(tester);

    expect(find.text('1 de 2 produtos no carrinho'), findsOneWidget);
    expect(find.text('Concluir lista'), findsNothing);

    await tester.tap(find.text('Pão francês'));
    await tester.pumpAndSettle();

    expect(find.text('Tudo no carrinho'), findsOneWidget);
    expect(find.text('Concluir lista'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  Future<(Rect, Rect)> posicoesDoBotao(
    WidgetTester tester, {
    required bool semAnimacao,
  }) async {
    await _montar(tester, semAnimacao: semAnimacao);
    await tester.tap(find.text('Pão francês'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    final logo = tester.getRect(find.text('Concluir lista'));
    await tester.pumpAndSettle();
    return (logo, tester.getRect(find.text('Concluir lista')));
  }

  testWidgets('com reduzir movimento, o botão já surge no lugar', (
    tester,
  ) async {
    final (logo, final_) = await posicoesDoBotao(tester, semAnimacao: true);

    expect(logo, final_);
  });

  testWidgets('sem reduzir movimento, o botão sobe de baixo', (tester) async {
    final (logo, final_) = await posicoesDoBotao(tester, semAnimacao: false);

    expect(logo.top, greaterThan(final_.top));
  });

  testWidgets('falha ao marcar e ao concluir avisa na tela', (tester) async {
    final repo = await _montar(tester);
    repo.falha = StateError('banco');
    await tester.tap(find.text('Pão francês'));
    await tester.pumpAndSettle();
    expect(find.text(textoErroAoMarcar), findsOneWidget);
    expect(find.text('1 de 2 produtos no carrinho'), findsOneWidget);

    repo.falha = null;
    await tester.tap(find.text('Pão francês'));
    await tester.pumpAndSettle();
    repo.falha = StateError('banco');
    await tester.tap(find.text('Concluir lista'));
    // concluir lê a lista por um stream, que só termina fora do relógio falso
    await tester.runAsync(pumpEventQueue);
    await tester.pumpAndSettle();
    expect(find.text(textoErroAoConcluir), findsOneWidget);

    // o aviso não cobre o botão: dá para tentar de novo na hora
    repo.falha = null;
    await tester.tap(find.text('Concluir lista'));
    await tester.runAsync(pumpEventQueue);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Lista concluída!'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 2));
  });

  group('sem lista para mostrar', () {
    /// Abre a tela da lista 1 por cima de um início, com [lista] no lugar
    /// do que o repositório emitiria.
    Future<void> abrir(WidgetTester tester, Stream<Lista?> lista) async {
      final repo = _RepoComLista(lista);
      addTearDown(repo.fechar);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            listaRepositoryProvider.overrideWithValue(repo),
            logger5WsProvider.overrideWithValue(LoggerEmMemoria()),
          ],
          child: MaterialApp(
            theme: temaApp(),
            home: Builder(
              builder: (context) => TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const NoMercadoPage(listaId: 1),
                  ),
                ),
                child: const Text('início'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('início'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }

    testWidgets('carregando mostra o indicador', (tester) async {
      await abrir(tester, StreamController<Lista?>().stream);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('erro mostra a mensagem', (tester) async {
      await abrir(tester, Stream.error(StateError('banco')));

      expect(find.text('Não foi possível carregar a lista'), findsOneWidget);
    });

    testWidgets('tentar de novo carrega a lista', (tester) async {
      var leituras = 0;
      await abrir(
        tester,
        Stream.multi((saida) {
          if (++leituras == 1) {
            saida.addError(StateError('banco'));
          } else {
            saida.add(Lista(id: 1, nome: NomeLista('Feira')));
          }
        }),
      );

      await tester.tap(find.text('Tentar de novo'));
      await tester.pumpAndSettle();

      expect(find.text('Feira'), findsOneWidget);
      expect(find.text('Não foi possível carregar a lista'), findsNothing);
    });

    testWidgets('lista apagada volta para a tela anterior', (tester) async {
      await abrir(tester, Stream.value(null));
      await tester.pumpAndSettle();

      expect(find.byType(NoMercadoPage), findsNothing);
      expect(find.text('início'), findsOneWidget);
    });
  });
}

/// Repositório cuja lista observada é [lista].
class _RepoComLista extends FakeListaRepository {
  new(this.lista);

  final Stream<Lista?> lista;

  @override
  Stream<Lista?> observarLista(int id) => lista;
}
