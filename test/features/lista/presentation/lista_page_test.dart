import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/app/app.dart';
import 'package:lista_mercado/app/flavor.dart';
import 'package:lista_mercado/app/providers.dart';
import 'package:lista_mercado/features/lista/domain/item.dart';
import 'package:lista_mercado/features/lista/domain/lista_repository.dart';
import 'package:material_ui/material_ui.dart';

class _FakeRepo implements ListaRepository {
  final _itens = <Item>[];
  final _controller = StreamController<List<Item>>.broadcast();
  var _nextId = 1;

  void _emit() => _controller.add(List.unmodifiable(_itens));

  @override
  Stream<List<Item>> observarItens() async* {
    yield List.unmodifiable(_itens);
    yield* _controller.stream;
  }

  @override
  Future<Item> adicionar(String nome) async {
    final item = Item(id: _nextId++, nome: nome.trim(), comprado: false);
    _itens.add(item);
    _emit();
    return item;
  }

  @override
  Future<void> alternarComprado(int id) async {
    final i = _itens.indexWhere((e) => e.id == id);
    final it = _itens[i];
    _itens[i] = Item(id: it.id, nome: it.nome, comprado: !it.comprado);
    _emit();
  }

  @override
  Future<void> remover(int id) async {
    _itens.removeWhere((e) => e.id == id);
    _emit();
  }
}

Widget _app() => ProviderScope(
  overrides: [
    flavorProvider.overrideWithValue(Flavor.dev),
    listaRepositoryProvider.overrideWithValue(_FakeRepo()),
  ],
  child: const ListaMercadoApp(),
);

void main() {
  testWidgets('mostra título do flavor', (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.text('Lista (dev)'), findsOneWidget);
  });

  testWidgets('adicionar item aparece na lista', (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Arroz');
    await tester.tap(find.byKey(const Key('adicionar')));
    await tester.pumpAndSettle();

    expect(find.text('Arroz'), findsOneWidget);
  });

  testWidgets('tocar no item marca como comprado', (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Arroz');
    await tester.tap(find.byKey(const Key('adicionar')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Arroz'));
    await tester.pumpAndSettle();

    final tile = tester.widget<CheckboxListTile>(find.byType(CheckboxListTile));
    expect(tile.value, isTrue);
  });
}
