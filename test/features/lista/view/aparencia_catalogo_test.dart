import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/features/lista/domain/catalogo_gerado.dart';
import 'package:lista_mercado/features/lista/view/aparencia_catalogo_gerado.dart';
import 'package:lista_mercado/ui/tema/cores_app.dart';

void main() {
  final produtos = [for (final c in catalogoPadrao.categorias) ...c.produtos];

  test('16 categorias e ids únicos', () {
    expect(catalogoPadrao.categorias, hasLength(16));
    final ids = [
      ...catalogoPadrao.categorias.map((c) => c.id),
      ...produtos.map((p) => p.id),
    ];
    expect(ids.toSet(), hasLength(ids.length));
  });

  test('toda categoria e todo produto têm ilustração', () {
    for (final c in catalogoPadrao.categorias) {
      expect(
        File(ilustracaoDaCategoria(c.id)).existsSync(),
        isTrue,
        reason: c.id,
      );
    }
    for (final p in produtos) {
      expect(
        File(ilustracaoDoProduto(p.id)).existsSync(),
        isTrue,
        reason: p.id,
      );
    }
  });

  test('toda categoria tem cor própria', () {
    for (final c in catalogoPadrao.categorias) {
      expect(corDaCategoria(c.id), isNot(CoresApp.divisorClaro), reason: c.id);
    }
  });

  test('ilustrações não usam rgba nem transparent', () {
    final svgs = Directory('assets/ilustracoes')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.svg'));
    expect(svgs, isNotEmpty);
    for (final svg in svgs) {
      final conteudo = svg.readAsStringSync();
      expect(conteudo, isNot(contains('rgba(')), reason: svg.path);
      expect(conteudo, isNot(contains('transparent')), reason: svg.path);
    }
  });
}
