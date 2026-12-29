import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_mercado/app/providers.dart';
import 'package:lista_mercado/core/log/log_5ws.dart';
import 'package:lista_mercado/features/lista/domain/item.dart';
import 'package:lista_mercado/features/lista/domain/nome_item.dart';

final listaViewModelProvider =
    StreamNotifierProvider<ListaViewModel, List<Item>>(ListaViewModel.new);

class ListaViewModel extends StreamNotifier<List<Item>> {
  @override
  Stream<List<Item>> build() =>
      ref.watch(listaRepositoryProvider).observarItens();

  /// Retorna `false` quando [texto] não forma um [NomeItem] válido.
  Future<bool> adicionar(String texto) async {
    final NomeItem nome;
    try {
      nome = NomeItem(texto);
    } on NomeItemInvalido {
      _log(NivelLog.debug, 'nome_item_recusado', 'adicionar', 'nome_vazio');
      return false;
    }
    await ref.read(listaRepositoryProvider).adicionar(nome);
    _log(NivelLog.info, 'item_adicionado', 'adicionar', 'acao_usuario');
    return true;
  }

  Future<void> alternarComprado(Item item) async {
    await ref.read(listaRepositoryProvider).atualizar(item.alternarComprado());
    _log(NivelLog.info, 'item_alternado', 'alternarComprado', 'acao_usuario');
  }

  /// Remove do estado na hora (otimista) e depois do repositório.
  Future<void> remover(Item item) async {
    final atual = state.value;
    if (atual != null) {
      state = AsyncData(atual.where((i) => i.id != item.id).toList());
    }
    await ref.read(listaRepositoryProvider).remover(item.id);
    _log(NivelLog.info, 'item_removido', 'remover', 'acao_usuario');
  }

  void _log(NivelLog nivel, String oQue, String metodo, String porQue) {
    ref
        .read(logger5WsProvider)
        .registrar(
          nivel,
          Evento5Ws(
            quem: 'usuario',
            oQue: oQue,
            onde: 'ListaViewModel.$metodo',
            porQue: porQue,
            como: 'ui',
          ),
        );
  }
}
