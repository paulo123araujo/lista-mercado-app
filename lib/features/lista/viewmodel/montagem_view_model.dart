import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_mercado/app/providers.dart';
import 'package:lista_mercado/core/log/log_5ws.dart';
import 'package:lista_mercado/features/lista/domain/lista.dart';
import 'package:lista_mercado/features/lista/domain/nome_lista.dart';
import 'package:lista_mercado/features/lista/domain/rascunho.dart';
import 'package:meta/meta.dart';

/// Estado da montagem de uma lista (nova ou em edição).
@immutable
class EstadoMontagem {
  const new({
    required this.rascunho,
    this.busca = '',
    this.editandoListaId,
    this.nome = '',
    this.data,
  });

  final Rascunho rascunho;
  final String busca;

  /// Lista em edição; `null` numa lista nova.
  final int? editandoListaId;

  /// Nome e data atuais da lista em edição, para pré-preencher.
  final String nome;
  final DateTime? data;

  EstadoMontagem comRascunho(Rascunho novo) => EstadoMontagem(
    rascunho: novo,
    busca: busca,
    editandoListaId: editandoListaId,
    nome: nome,
    data: data,
  );

  EstadoMontagem comBusca(String texto) => EstadoMontagem(
    rascunho: rascunho,
    busca: texto,
    editandoListaId: editandoListaId,
    nome: nome,
    data: data,
  );
}

final montagemViewModelProvider =
    NotifierProvider<MontagemViewModel, EstadoMontagem>(MontagemViewModel.new);

/// Montagem de uma lista pelo catálogo. Mantido vivo: o rascunho de uma
/// lista nova abandonada fica guardado (só na memória) para a próxima.
class MontagemViewModel extends Notifier<EstadoMontagem> {
  var _guardado = Rascunho();
  var _salvando = false;

  @override
  EstadoMontagem build() => EstadoMontagem(rascunho: Rascunho());

  void iniciarNova() => state = EstadoMontagem(rascunho: _guardado);

  void iniciarEdicao(Lista lista) => state = EstadoMontagem(
    rascunho: Rascunho.daLista(lista),
    editandoListaId: lista.id,
    nome: lista.nome.valor,
    data: lista.dataPrevista,
  );

  void aumentar(String produtoId) =>
      state = state.comRascunho(state.rascunho.aumentar(produtoId));

  void diminuir(String produtoId) =>
      state = state.comRascunho(state.rascunho.diminuir(produtoId));

  void buscar(String texto) => state = state.comBusca(texto);

  /// Numa lista nova, guarda o rascunho para a próxima; numa edição,
  /// descarta.
  void sairSemSalvar() {
    if (state.editandoListaId == null) _guardado = state.rascunho;
    state = EstadoMontagem(rascunho: Rascunho());
  }

  /// Cria a lista nova ou salva a edição. Retorna `false` quando [nome]
  /// não forma um [NomeLista] válido, quando o repositório falha ou
  /// quando outro salvamento ainda está em andamento (toque duplo).
  Future<bool> salvar(String nome, DateTime? data) async {
    if (_salvando) {
      _log(NivelLog.debug, 'salvamento_ignorado', 'em_andamento');
      return false;
    }
    final NomeLista valido;
    try {
      valido = NomeLista(nome);
    } on NomeListaInvalido {
      _log(NivelLog.debug, 'nome_lista_recusado', 'nome_vazio');
      return false;
    }
    final repositorio = ref.read(listaRepositoryProvider);
    final editando = state.editandoListaId;
    final rascunho = state.rascunho;
    _salvando = true;
    try {
      if (editando == null) {
        await repositorio.criar(valido, data, rascunho);
      } else {
        await repositorio.editar(editando, valido, data, rascunho);
      }
    } on Object catch (erro, stack) {
      _log(
        NivelLog.erro,
        'falha_ao_salvar_lista',
        'erro_repositorio',
        erro: erro,
        stack: stack,
      );
      return false;
    } finally {
      _salvando = false;
    }
    if (editando == null) _guardado = Rascunho();
    state = EstadoMontagem(rascunho: Rascunho());
    _log(
      NivelLog.info,
      editando == null ? 'lista_criada' : 'lista_editada',
      'acao_usuario',
    );
    return true;
  }

  void _log(
    NivelLog nivel,
    String oQue,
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
            onde: 'MontagemViewModel.salvar',
            porQue: porQue,
            como: 'ui',
          ),
          erro: erro,
          stack: stack,
        );
  }
}
