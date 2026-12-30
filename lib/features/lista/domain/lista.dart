import 'package:lista_mercado/features/lista/domain/catalogo.dart';
import 'package:lista_mercado/features/lista/domain/item.dart';
import 'package:lista_mercado/features/lista/domain/nome_lista.dart';
import 'package:meta/meta.dart';

/// Uma lista de compras com seus itens. Decide o próprio resumo
/// ([totalItens], [situacao]).
@immutable
class Lista {
  new({
    required this.id,
    required this.nome,
    DateTime? dataPrevista,
    List<Item> itens = const [],
  }) : dataPrevista = dataPrevista == null
           ? null
           : DateTime(dataPrevista.year, dataPrevista.month, dataPrevista.day),
       itens = List.unmodifiable(itens);

  final int id;
  final NomeLista nome;

  /// Data prevista da compra, só a data (sem hora).
  final DateTime? dataPrevista;
  final List<Item> itens;

  /// Soma das quantidades.
  int get totalItens => itens.fold(0, (soma, i) => soma + i.quantidade.valor);

  /// Algum item comprado vence a data; sem nenhum dos dois, "sem data".
  /// "No carrinho" conta produtos, não quantidades.
  SituacaoLista get situacao {
    final marcados = itens.where((i) => i.comprado).length;
    if (marcados > 0) return NoCarrinho(marcados, itens.length);
    final data = dataPrevista;
    if (data != null) return ComData(data);
    return const SemData();
  }

  /// Categorias dos itens, sem repetir, na ordem do catálogo.
  List<String> categoriasDosItens(Catalogo catalogo) {
    final ids = {
      for (final item in itens) ?catalogo.produto(item.produtoId)?.categoriaId,
    };
    return [
      for (final categoria in catalogo.categorias)
        if (ids.contains(categoria.id)) categoria.id,
    ];
  }

  @override
  bool operator ==(Object other) =>
      other is Lista &&
      other.id == id &&
      other.nome == nome &&
      other.dataPrevista == dataPrevista &&
      _mesmosItens(other.itens, itens);

  @override
  int get hashCode =>
      Object.hash(id, nome, dataPrevista, Object.hashAll(itens));

  static bool _mesmosItens(List<Item> a, List<Item> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// Resumo do andamento de uma [Lista], para a tela inicial.
@immutable
sealed class SituacaoLista {
  const new();
}

/// Há itens comprados: [marcados] de [total].
final class NoCarrinho extends SituacaoLista {
  const new(this.marcados, this.total);

  final int marcados;
  final int total;

  @override
  bool operator ==(Object other) =>
      other is NoCarrinho && other.marcados == marcados && other.total == total;

  @override
  int get hashCode => Object.hash(marcados, total);
}

/// Nada comprado e com data prevista.
final class ComData extends SituacaoLista {
  const new(this.data);

  final DateTime data;

  @override
  bool operator ==(Object other) => other is ComData && other.data == data;

  @override
  int get hashCode => data.hashCode;
}

/// Nada comprado e sem data prevista.
final class SemData extends SituacaoLista {
  const new();

  @override
  bool operator ==(Object other) => other is SemData;

  @override
  int get hashCode => 0;
}
