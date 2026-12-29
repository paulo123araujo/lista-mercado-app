import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Iterable<String> _importsDe(String camada) sync* {
  for (final feature in Directory(
    'lib/features',
  ).listSync().whereType<Directory>()) {
    final dir = Directory('${feature.path}/$camada');
    if (!dir.existsSync()) continue;
    for (final arquivo in dir.listSync(recursive: true).whereType<File>()) {
      for (final linha in arquivo.readAsLinesSync()) {
        if (linha.startsWith('import ')) yield '${arquivo.path}: $linha';
      }
    }
  }
}

void main() {
  test('view não importa app/ nem data/', () {
    final proibidos = _importsDe('view')
        .where((i) => i.contains('lista_mercado/app/') || i.contains('/data/'));

    expect(proibidos, isEmpty);
  });

  test('domain importa só Dart, meta e o próprio domain', () {
    final proibidos = _importsDe('domain').where(
      (i) =>
          !i.contains("'dart:") &&
          !i.contains('package:meta/') &&
          !RegExp(r'lista_mercado/features/\w+/domain/').hasMatch(i),
    );

    expect(proibidos, isEmpty);
  });

  test('só lib/ui/tema/icones_app.dart importa o Lucide', () {
    final arquivos = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .where(
          (f) => f.readAsStringSync().contains('package:lucide_icons_flutter'),
        )
        .map((f) => f.path.replaceAll(r'\', '/'))
        .toList();

    expect(arquivos, isNotEmpty);
    expect(arquivos, everyElement('lib/ui/tema/icones_app.dart'));
  });

  test('componentes não escrevem cor solta (usam CoresApp)', () {
    final soltas = Directory('lib/ui/components')
        .listSync()
        .whereType<File>()
        .expand(
          (f) => f
              .readAsLinesSync()
              .where((l) => l.contains('Colors.') || l.contains('Color(0x'))
              .map((l) => '${f.path}: ${l.trim()}'),
        )
        .toList();

    expect(soltas, isEmpty);
  });
}
