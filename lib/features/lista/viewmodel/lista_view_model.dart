import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lista_mercado/app/providers.dart';
import 'package:lista_mercado/core/log/log_5ws.dart';
import 'package:lista_mercado/features/lista/domain/item.dart';
import 'package:lista_mercado/features/lista/domain/lista.dart';
import 'package:lista_mercado/features/lista/domain/nome_item.dart';

/// Itens de uma lista, por `listaId`. Estado `null`: a lista não existe.
final StreamNotifierProviderFamily<ListaViewModel, Lista?, int>
listaViewModelProvider = StreamNotifierProvider.autoDispose
    .family<ListaViewModel, Lista?, int>(ListaViewModel.new);

class ListaViewModel extends StreamNotifier<Lista?> {
  new(this.listaId);

  final int listaId;

  /// Lido no `build`: as ações podem terminar depois que a tela fechou e o
  /// provider foi descartado, e o log não pode se perder.
  late Logger5Ws _logger;

  @override
  Stream<Lista?> build() {
    _logger = ref.read(logger5WsProvider);
    return ref.watch(listaRepositoryProvider).observarLista(listaId);
  }

  /// Retorna `false` quando [texto] não forma um [NomeItem] válido.
  Future<bool> adicionar(String texto) async {
    final NomeItem nome;
    try {
      nome = NomeItem(texto);
    } on NomeItemInvalido {
      _log(NivelLog.debug, 'nome_item_recusado', 'adicionar', 'nome_vazio');
      return false;
    }
    try {
      await ref.read(listaRepositoryProvider).adicionarItem(listaId, nome);
    } on Object catch (erro, stack) {
      _logErro('falha_ao_adicionar_item', 'adicionar', erro, stack);
      return false;
    }
    _log(NivelLog.info, 'item_adicionado', 'adicionar', 'acao_usuario');
    return true;
  }

  Future<void> alternarComprado(Item item) async {
    try {
      await ref
          .read(listaRepositoryProvider)
          .atualizarItem(item.alternarComprado());
    } on Object catch (erro, stack) {
      _logErro('falha_ao_alternar_item', 'alternarComprado', erro, stack);
      return;
    }
    _log(NivelLog.info, 'item_alternado', 'alternarComprado', 'acao_usuario');
  }

  /// Remove do estado na hora (otimista) e depois do repositório.
  Future<void> remover(Item item) async {
    final atual = state.value;
    if (atual != null) state = AsyncData(atual.removerItem(item.id));
    try {
      await ref.read(listaRepositoryProvider).removerItem(item.id);
    } on Object catch (erro, stack) {
      if (atual != null && ref.mounted) state = AsyncData(atual);
      _logErro('falha_ao_remover_item', 'remover', erro, stack);
      return;
    }
    _log(NivelLog.info, 'item_removido', 'remover', 'acao_usuario');
  }

  void _log(
    NivelLog nivel,
    String oQue,
    String metodo,
    String porQue, {
    Object? erro,
    StackTrace? stack,
  }) {
    _logger.registrar(
      nivel,
      Evento5Ws(
        quem: 'usuario',
        oQue: oQue,
        onde: 'ListaViewModel.$metodo',
        porQue: porQue,
        como: 'ui',
      ),
      erro: erro,
      stack: stack,
    );
  }

  void _logErro(String oQue, String metodo, Object erro, StackTrace stack) =>
      _log(
        NivelLog.erro,
        oQue,
        metodo,
        'erro_repositorio',
        erro: erro,
        stack: stack,
      );
}
