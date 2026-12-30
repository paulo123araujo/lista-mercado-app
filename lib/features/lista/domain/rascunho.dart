import 'package:lista_mercado/features/lista/domain/catalogo.dart';
import 'package:lista_mercado/features/lista/domain/lista.dart';
import 'package:lista_mercado/features/lista/domain/quantidade.dart';
import 'package:meta/meta.dart';

/// Um produto do rascunho com sua quantidade.
typedef ItemDoRascunho = ({Produto produto, int quantidade});

/// Itens do rascunho de uma categoria.
typedef GrupoDoRascunho = ({Categoria categoria, List<ItemDoRascunho> itens});

/// Lista em montagem: quantidade por produto (`produtoId → quantidade`).
/// Produto com quantidade 0 sai do rascunho.
@immutable
class Rascunho {
  /// Lança [QuantidadeInvalida] se alguma quantidade for menor que 1.
  new([Map<String, int> itens = const {}])
    : itens = Map.unmodifiable(_validos(itens));

  /// Rascunho com os produtos e quantidades de [lista] (para editar).
  factory daLista(Lista lista) => Rascunho({
    for (final item in lista.itens) item.produtoId: item.quantidade.valor,
  });

  final Map<String, int> itens;

  static Map<String, int> _validos(Map<String, int> itens) {
    if (itens.values.any((q) => q < 1)) throw const QuantidadeInvalida();
    return itens;
  }

  int quantidadeDe(String produtoId) => itens[produtoId] ?? 0;

  Rascunho aumentar(String produtoId) =>
      Rascunho({...itens, produtoId: quantidadeDe(produtoId) + 1});

  Rascunho diminuir(String produtoId) {
    final atual = quantidadeDe(produtoId);
    if (atual == 0) return this;
    final novos = {...itens};
    if (atual == 1) {
      novos.remove(produtoId);
    } else {
      novos[produtoId] = atual - 1;
    }
    return Rascunho(novos);
  }

  bool get vazio => itens.isEmpty;

  /// Soma das quantidades.
  int get totalItens => itens.values.fold(0, (soma, q) => soma + q);

  /// Soma das quantidades dos produtos da categoria.
  int totalNaCategoria(Catalogo catalogo, String categoriaId) => itens.entries
      .where((e) => catalogo.produto(e.key)?.categoriaId == categoriaId)
      .fold(0, (soma, e) => soma + e.value);

  /// Itens agrupados por categoria, na ordem do catálogo. Ids fora do
  /// catálogo ficam de fora.
  List<GrupoDoRascunho> grupos(Catalogo catalogo) => [
    for (final categoria in catalogo.categorias)
      if (categoria.produtos.any((p) => itens.containsKey(p.id)))
        (
          categoria: categoria,
          itens: [
            for (final produto in categoria.produtos)
              if (itens[produto.id] case final quantidade?)
                (produto: produto, quantidade: quantidade),
          ],
        ),
  ];

  @override
  bool operator ==(Object other) =>
      other is Rascunho &&
      other.itens.length == itens.length &&
      itens.entries.every((e) => other.itens[e.key] == e.value);

  @override
  int get hashCode => Object.hashAllUnordered(
    itens.entries.map((e) => Object.hash(e.key, e.value)),
  );
}
