import 'package:meta/meta.dart';

/// Produto do catálogo. O [id] é gravado nos itens das listas.
@immutable
class Produto {
  const new({required this.id, required this.nome, required this.categoriaId});

  final String id;
  final String nome;
  final String categoriaId;

  @override
  bool operator ==(Object other) => other is Produto && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => nome;
}

/// Categoria do catálogo, com seus produtos na ordem do design.
@immutable
class Categoria {
  const new({required this.id, required this.nome, required this.produtos});

  final String id;
  final String nome;
  final List<Produto> produtos;

  @override
  bool operator ==(Object other) => other is Categoria && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => nome;
}

/// Catálogo fixo de produtos, por categoria. Decide a busca.
@immutable
class Catalogo {
  const new(this.categorias);

  final List<Categoria> categorias;

  Produto? produto(String id) {
    for (final categoria in categorias) {
      for (final produto in categoria.produtos) {
        if (produto.id == id) return produto;
      }
    }
    return null;
  }

  Categoria? categoria(String id) {
    for (final categoria in categorias) {
      if (categoria.id == id) return categoria;
    }
    return null;
  }

  /// Categorias cujo nome, ou o de algum produto, contém [texto], sem
  /// acento e sem maiúscula; texto vazio devolve todas.
  List<Categoria> categoriasQueCombinam(String texto) {
    final busca = normalizarBusca(texto);
    return [
      for (final c in categorias)
        if (normalizarBusca(c.nome).contains(busca) ||
            c.produtos.any((p) => normalizarBusca(p.nome).contains(busca)))
          c,
    ];
  }

  /// Busca com que a tela de produtos de [categoriaId] abre, vinda da
  /// busca de categorias [texto]: o próprio texto, se algum produto dela
  /// combina; vazio, se só o nome da categoria combinou (filtrar ali
  /// esconderia todos os produtos).
  String buscaDeProdutoAoAbrir(String categoriaId, String texto) =>
      normalizarBusca(texto).isNotEmpty &&
          produtosQueCombinam(categoriaId, texto).isNotEmpty
      ? texto
      : '';

  /// Produtos da categoria cujo nome contém [texto], como em
  /// [categoriasQueCombinam].
  List<Produto> produtosQueCombinam(String categoriaId, String texto) {
    final busca = normalizarBusca(texto);
    return [
      for (final p in categoria(categoriaId)?.produtos ?? const <Produto>[])
        if (normalizarBusca(p.nome).contains(busca)) p,
    ];
  }
}

const _semAcento = {
  'á': 'a', 'à': 'a', 'â': 'a', 'ã': 'a', 'ä': 'a', //
  'é': 'e', 'ê': 'e', 'è': 'e', 'ë': 'e', //
  'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i', //
  'ó': 'o', 'ò': 'o', 'ô': 'o', 'õ': 'o', 'ö': 'o', //
  'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u', //
  'ç': 'c', 'ñ': 'n',
};

/// Texto para comparar na busca: aparado, minúsculo e sem acentos.
String normalizarBusca(String texto) => texto
    .trim()
    .toLowerCase()
    .split('')
    .map((letra) => _semAcento[letra] ?? letra)
    .join();
