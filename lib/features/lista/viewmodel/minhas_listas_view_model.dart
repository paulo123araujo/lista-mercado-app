import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_mercado/app/providers.dart';
import 'package:lista_mercado/core/log/log_5ws.dart';
import 'package:lista_mercado/features/lista/domain/lista.dart';
import 'package:lista_mercado/features/lista/domain/nome_lista.dart';

final minhasListasViewModelProvider =
    StreamNotifierProvider<MinhasListasViewModel, List<Lista>>(
      MinhasListasViewModel.new,
    );

/// Listas da tela inicial, da mais recente para a mais antiga.
class MinhasListasViewModel extends StreamNotifier<List<Lista>> {
  var _criando = false;

  @override
  Stream<List<Lista>> build() =>
      ref.watch(listaRepositoryProvider).observarListas();

  /// Retorna `false` quando [nome] não forma um [NomeLista] válido, quando
  /// o repositório falha ou quando outra criação ainda está em andamento
  /// (toque duplo em "Salvar").
  Future<bool> criar(String nome, DateTime? dataPrevista) async {
    if (_criando) {
      _log(NivelLog.debug, 'criacao_ignorada', 'criar', 'em_andamento');
      return false;
    }
    final NomeLista valido;
    try {
      valido = NomeLista(nome);
    } on NomeListaInvalido {
      _log(NivelLog.debug, 'nome_lista_recusado', 'criar', 'nome_vazio');
      return false;
    }
    _criando = true;
    try {
      await ref.read(listaRepositoryProvider).criar(valido, dataPrevista);
    } on Object catch (erro, stack) {
      _log(
        NivelLog.erro,
        'falha_ao_criar_lista',
        'criar',
        'erro_repositorio',
        erro: erro,
        stack: stack,
      );
      return false;
    } finally {
      _criando = false;
    }
    _log(NivelLog.info, 'lista_criada', 'criar', 'acao_usuario');
    return true;
  }

  void _log(
    NivelLog nivel,
    String oQue,
    String metodo,
    String porQue, {
    Object? erro,
    StackTrace? stack,
  }) {
    ref
        .read(logger5WsProvider)
        .registrar(
          nivel,
          Evento5Ws(
            quem: 'usuario',
            oQue: oQue,
            onde: 'MinhasListasViewModel.$metodo',
            porQue: porQue,
            como: 'ui',
          ),
          erro: erro,
          stack: stack,
        );
  }
}
