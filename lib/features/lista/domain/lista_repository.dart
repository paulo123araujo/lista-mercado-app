import 'package:lista_mercado/features/lista/domain/item.dart';

/// Fonte dos itens da lista. A UI depende só desta interface, para que a
/// implementação local possa ser trocada por uma sincronizada no futuro.
abstract interface class ListaRepository {
  Stream<List<Item>> observarItens();

  /// Lança [ArgumentError] se [nome] estiver vazio após aparar espaços.
  Future<Item> adicionar(String nome);

  Future<void> alternarComprado(int id);

  Future<void> remover(int id);
}
