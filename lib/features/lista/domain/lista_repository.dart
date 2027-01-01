import 'package:lista_mercado/features/lista/domain/item.dart';
import 'package:lista_mercado/features/lista/domain/lista.dart';
import 'package:lista_mercado/features/lista/domain/nome_lista.dart';
import 'package:lista_mercado/features/lista/domain/rascunho.dart';

/// Persistência das listas e de seus itens. Implementações guardam o que
/// as entidades decidiram; as regras ficam em [Lista], [Item] e [Rascunho].
abstract interface class ListaRepository {
  /// Todas as listas com seus itens, da mais recente para a mais antiga.
  /// Itens de produtos que não estão mais no catálogo ficam de fora.
  Stream<List<Lista>> observarListas();

  /// A lista [id] com seus itens, ou `null` se ela não existir.
  Stream<Lista?> observarLista(int id);

  Future<Lista> criar(NomeLista nome, DateTime? dataPrevista, Rascunho itens);

  /// Troca nome, data e itens. Produto que continua na lista mantém o
  /// "comprado".
  Future<void> editar(
    int id,
    NomeLista nome,
    DateTime? dataPrevista,
    Rascunho itens,
  );

  Future<void> atualizarItem(Item item);

  /// Grava a lista como concluída. Quem decide se pode é [Lista.concluir].
  Future<void> concluir(int id);

  /// O rascunho guardado da lista nova; vazio se não houver. Produtos que
  /// não estão mais no catálogo ficam de fora.
  Future<Rascunho> carregarRascunho();

  /// Guarda [rascunho] no lugar do anterior; vazio apaga o guardado.
  Future<void> guardarRascunho(Rascunho rascunho);
}
