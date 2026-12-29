import 'package:lista_mercado/features/lista/domain/item.dart';
import 'package:lista_mercado/features/lista/domain/lista.dart';
import 'package:lista_mercado/features/lista/domain/nome_item.dart';
import 'package:lista_mercado/features/lista/domain/nome_lista.dart';

/// Persistência das listas e de seus itens. Implementações guardam o que
/// as entidades decidiram; as regras ficam em [Lista], [Item] e nos nomes.
abstract interface class ListaRepository {
  /// Todas as listas com seus itens, da mais recente para a mais antiga.
  Stream<List<Lista>> observarListas();

  /// A lista [id] com seus itens, ou `null` se ela não existir.
  Stream<Lista?> observarLista(int id);

  Future<Lista> criar(NomeLista nome, DateTime? dataPrevista);

  Future<Item> adicionarItem(int listaId, NomeItem nome);

  Future<void> atualizarItem(Item item);

  Future<void> removerItem(int id);
}
