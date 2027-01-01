import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lista_mercado/app/providers.dart';
import 'package:lista_mercado/core/log/log_5ws.dart';
import 'package:lista_mercado/features/lista/domain/item.dart';
import 'package:lista_mercado/features/lista/domain/lista.dart';
import 'package:lista_mercado/features/lista/viewmodel/resultado_acao.dart';

/// Uma lista e seus itens, por `listaId`. Estado `null`: a lista não existe.
final StreamNotifierProviderFamily<ListaViewModel, Lista?, int>
listaViewModelProvider = StreamNotifierProvider.autoDispose
    .family<ListaViewModel, Lista?, int>(ListaViewModel.new);

class ListaViewModel extends StreamNotifier<Lista?> {
  new(this.listaId);

  final int listaId;

  /// Lido no `build`: as ações podem terminar depois que a tela fechou e o
  /// provider foi descartado, e o log não pode se perder.
  late Logger5Ws _logger;

  /// Conclusão em andamento ou já feita: a trava só é liberada quando a
  /// conclusão não acontece.
  var _concluindo = false;

  /// Marcações ainda sendo gravadas: enquanto houver alguma, o estado
  /// pode estar atrasado e concluir é recusado.
  var _alternacoesPendentes = 0;

  /// Último valor pedido por item enquanto a gravação não termina: um
  /// segundo toque inverte esse pedido, não o item exibido (que pode estar
  /// atrasado).
  final _pedidos = <int, Item>{};

  @override
  Stream<Lista?> build() {
    _logger = ref.read(logger5WsProvider);
    return ref.watch(listaRepositoryProvider).observarLista(listaId);
  }

  /// Tenta carregar de novo depois de um erro, reabrindo o repositório.
  void recarregar() => ref
    ..invalidate(listaRepositoryProvider)
    ..invalidateSelf();

  Future<ResultadoAcao> alternarComprado(Item item) async {
    final pedido = (_pedidos[item.id] ?? item).alternarComprado();
    _pedidos[item.id] = pedido;
    _alternacoesPendentes++;
    try {
      await ref.read(listaRepositoryProvider).atualizarItem(pedido);
    } on Object catch (erro, stack) {
      _logErro('falha_ao_alternar_item', 'alternarComprado', erro, stack);
      return ResultadoAcao.falhou;
    } finally {
      _alternacoesPendentes--;
      if (identical(_pedidos[item.id], pedido)) _pedidos.remove(item.id);
    }
    _log(NivelLog.info, 'item_alternado', 'alternarComprado', 'acao_usuario');
    return ResultadoAcao.feita;
  }

  /// Conclui a lista como ela está agora. É ignorada se ela não pode
  /// ser concluída (algum item desmarcado, já concluída) ou se outra
  /// conclusão está em andamento (toque duplo).
  Future<ResultadoAcao> concluir() async {
    if (_concluindo || _alternacoesPendentes > 0) {
      _log(NivelLog.debug, 'conclusao_recusada', 'concluir', 'em_andamento');
      return ResultadoAcao.ignorada;
    }
    _concluindo = true;
    final repositorio = ref.read(listaRepositoryProvider);
    try {
      // decide com a lista como está no banco agora, não com a última
      // emissão (que pode estar atrasada)
      final lista = await repositorio.observarLista(listaId).first;
      if (lista == null || !lista.podeConcluir || _alternacoesPendentes > 0) {
        _concluindo = false;
        _log(NivelLog.debug, 'conclusao_recusada', 'concluir', 'nao_pode');
        return ResultadoAcao.ignorada;
      }
      await repositorio.concluir(lista.concluir().id);
    } on Object catch (erro, stack) {
      _concluindo = false;
      _logErro('falha_ao_concluir_lista', 'concluir', erro, stack);
      return ResultadoAcao.falhou;
    }
    _log(NivelLog.info, 'lista_concluida', 'concluir', 'acao_usuario');
    return ResultadoAcao.feita;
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
