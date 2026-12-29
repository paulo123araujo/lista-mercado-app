import 'package:lista_mercado/features/lista/domain/item.dart';
import 'package:lista_mercado/features/lista/domain/nome_item.dart';

/// Persistência dos itens. Implementações guardam o que as entidades
/// decidiram; as regras ficam em [Item] e [NomeItem].
abstract interface class ListaRepository {
  Stream<List<Item>> observarItens();

  Future<Item> adicionar(NomeItem nome);

  Future<void> atualizar(Item item);

  Future<void> remover(int id);
}
