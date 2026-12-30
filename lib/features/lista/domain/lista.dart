import 'package:lista_mercado/features/lista/domain/catalogo.dart';
import 'package:lista_mercado/features/lista/domain/item.dart';
import 'package:lista_mercado/features/lista/domain/nome_lista.dart';
import 'package:meta/meta.dart';

/// Um item da lista com o produto do catálogo.
typedef ItemDoGrupo = ({Produto produto, Item item});

/// Itens da lista de uma categoria.
typedef GrupoDaLista = ({Categoria categoria, List<ItemDoGrupo> itens});

/// Uma lista de compras com seus itens. Decide o próprio resumo
/// ([totalItens], [situacao]).
@immutable
class Lista {
  new({
    required this.id,
    required this.nome,
    DateTime? dataPrevista,
    List<Item> itens = const [],
    this.concluida = false,
  }) : dataPrevista = dataPrevista == null
           ? null
           : DateTime(dataPrevista.year, dataPrevista.month, dataPrevista.day),
       itens = List.unmodifiable(itens);

  final int id;
  final NomeLista nome;

  /// Data prevista da compra, só a data (sem hora).
  final DateTime? dataPrevista;
  final List<Item> itens;

  /// Compra encerrada: só se vê o detalhe.
  final bool concluida;

  /// Soma das quantidades.
  int get totalItens => itens.fold(0, (soma, i) => soma + i.quantidade.valor);

  /// Produtos comprados (não quantidades).
  int get marcados => itens.where((i) => i.comprado).length;

  /// Fração de produtos comprados; 0 numa lista sem itens.
  double get progresso => itens.isEmpty ? 0 : marcados / itens.length;

  /// Tem itens e todos estão comprados.
  bool get tudoNoCarrinho => itens.isNotEmpty && marcados == itens.length;

  /// Só se conclui com tudo no carrinho, e uma vez.
  bool get podeConcluir => !concluida && tudoNoCarrinho;

  /// Cópia concluída. Lança [ListaNaoPodeSerConcluida] se não [podeConcluir].
  Lista concluir() {
    if (!podeConcluir) throw const ListaNaoPodeSerConcluida();
    return Lista(
      id: id,
      nome: nome,
      dataPrevista: dataPrevista,
      itens: itens,
      concluida: true,
    );
  }

  /// Concluída vence tudo; depois, algum item comprado vence a data; sem
  /// nenhum dos dois, "sem data". "No carrinho" conta produtos.
  SituacaoLista get situacao {
    if (concluida) return const Concluida();
    if (marcados > 0) return NoCarrinho(marcados, itens.length);
    final data = dataPrevista;
    if (data != null) return ComData(data);
    return const SemData();
  }

  /// Itens agrupados por categoria, categorias e produtos na ordem do
  /// catálogo. Itens fora do catálogo ficam de fora.
  List<GrupoDaLista> grupos(Catalogo catalogo) {
    final porProduto = {for (final item in itens) item.produtoId: item};
    return [
      for (final categoria in catalogo.categorias)
        if (categoria.produtos.any((p) => porProduto.containsKey(p.id)))
          (
            categoria: categoria,
            itens: [
              for (final produto in categoria.produtos)
                if (porProduto[produto.id] case final item?)
                  (produto: produto, item: item),
            ],
          ),
    ];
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
      other.concluida == concluida &&
      _mesmosItens(other.itens, itens);

  @override
  int get hashCode =>
      Object.hash(id, nome, dataPrevista, concluida, Object.hashAll(itens));

  static bool _mesmosItens(List<Item> a, List<Item> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

class ListaNaoPodeSerConcluida implements Exception {
  const new();

  @override
  String toString() =>
      'ListaNaoPodeSerConcluida: só se conclui com todos os itens comprados';
}

/// Ordem da tela inicial: abertas primeiro, depois concluídas; dentro de
/// cada grupo, a ordem recebida (a mais recente primeiro).
List<Lista> ordenarParaInicio(List<Lista> listas) => [
  ...listas.where((l) => !l.concluida),
  ...listas.where((l) => l.concluida),
];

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

/// Compra encerrada.
final class Concluida extends SituacaoLista {
  const new();

  @override
  bool operator ==(Object other) => other is Concluida;

  @override
  int get hashCode => 1;
}

/// Nada comprado e sem data prevista.
final class SemData extends SituacaoLista {
  const new();

  @override
  bool operator ==(Object other) => other is SemData;

  @override
  int get hashCode => 0;
}
