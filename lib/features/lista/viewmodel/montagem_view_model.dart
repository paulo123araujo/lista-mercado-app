import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lista_mercado/app/providers.dart';
import 'package:lista_mercado/core/log/log_5ws.dart';
import 'package:lista_mercado/features/lista/domain/catalogo.dart';
import 'package:lista_mercado/features/lista/domain/lista.dart';
import 'package:lista_mercado/features/lista/domain/nome_lista.dart';
import 'package:lista_mercado/features/lista/domain/rascunho.dart';
import 'package:lista_mercado/features/lista/viewmodel/resultado_acao.dart';
import 'package:meta/meta.dart';

/// De onde vem a montagem e o que "Salvar" faz.
@immutable
sealed class ModoMontagem {
  const new();
}

/// Lista nova: salvar cria; sair guarda o rascunho para a próxima.
final class ModoNova extends ModoMontagem {
  const new();

  @override
  bool operator ==(Object other) => other is ModoNova;

  @override
  int get hashCode => (ModoNova).hashCode;
}

/// Edição da lista [listaId]: salvar troca os itens; sair descarta.
final class ModoEditar extends ModoMontagem {
  const new(this.listaId);

  final int listaId;

  @override
  bool operator ==(Object other) =>
      other is ModoEditar && other.listaId == listaId;

  @override
  int get hashCode => listaId.hashCode;
}

/// Comprar novamente: salvar cria uma lista nova; sair descarta.
final class ModoRepetir extends ModoMontagem {
  const new();

  @override
  bool operator ==(Object other) => other is ModoRepetir;

  @override
  int get hashCode => (ModoRepetir).hashCode;
}

/// Estado da montagem de uma lista (nova, em edição ou recompra).
@immutable
class EstadoMontagem {
  const new({
    required this.rascunho,
    this.buscaCategoria = '',
    this.buscaProduto = '',
    this.modo = const ModoNova(),
    this.nome = '',
    this.data,
  });

  final Rascunho rascunho;

  /// Texto da busca na tela de categorias.
  final String buscaCategoria;

  /// Texto da busca na tela de produtos (definido ao entrar nela, por
  /// [MontagemViewModel.abrirCategoria]).
  final String buscaProduto;

  /// De onde veio a montagem (nova, edição ou recompra): decide o que
  /// "Salvar" e "sair" fazem.
  final ModoMontagem modo;

  /// Nome e data da tela final: digitados (ficam ao voltar e avançar) ou,
  /// numa edição ou recompra, os da lista (a recompra vem sem data).
  final String nome;
  final DateTime? data;

  EstadoMontagem copiar({
    Rascunho? rascunho,
    String? buscaCategoria,
    String? buscaProduto,
    String? nome,
  }) => EstadoMontagem(
    rascunho: rascunho ?? this.rascunho,
    buscaCategoria: buscaCategoria ?? this.buscaCategoria,
    buscaProduto: buscaProduto ?? this.buscaProduto,
    modo: modo,
    nome: nome ?? this.nome,
    data: data,
  );

  EstadoMontagem comData(DateTime? novaData) => EstadoMontagem(
    rascunho: rascunho,
    buscaCategoria: buscaCategoria,
    buscaProduto: buscaProduto,
    modo: modo,
    nome: nome,
    data: novaData,
  );
}

final montagemViewModelProvider =
    NotifierProvider<MontagemViewModel, EstadoMontagem>(MontagemViewModel.new);

/// Categorias que combinam com a busca de categoria.
final categoriasVisiveisProvider = Provider<List<Categoria>>(
  (ref) => ref
      .watch(catalogoProvider)
      .categoriasQueCombinam(
        ref.watch(montagemViewModelProvider.select((e) => e.buscaCategoria)),
      ),
);

/// Produtos da categoria que combinam com a busca de produto.
final ProviderFamily<List<Produto>, String> produtosVisiveisProvider =
    Provider.family<List<Produto>, String>(
      (ref, categoriaId) => ref
          .watch(catalogoProvider)
          .produtosQueCombinam(
            categoriaId,
            ref.watch(montagemViewModelProvider.select((e) => e.buscaProduto)),
          ),
    );

/// Montagem de uma lista pelo catálogo. O rascunho de uma lista nova é
/// guardado no repositório a cada mudança: abandonar a montagem ou fechar o
/// app não o perde.
class MontagemViewModel extends Notifier<EstadoMontagem> {
  var _iniciando = false;
  var _salvando = false;

  @override
  EstadoMontagem build() => EstadoMontagem(rascunho: Rascunho());

  /// Começa uma lista nova com o rascunho guardado (vazia, se não der para
  /// lê-lo). Retorna `false` se outro início está em andamento (toque
  /// duplo).
  Future<bool> iniciarNova() async {
    if (_iniciando) return false;
    _iniciando = true;
    var guardado = Rascunho();
    try {
      guardado = await ref.read(listaRepositoryProvider).carregarRascunho();
    } on Object catch (erro, stack) {
      _logErro('falha_ao_carregar_rascunho', 'iniciarNova', erro, stack);
    } finally {
      _iniciando = false;
    }
    state = EstadoMontagem(rascunho: guardado);
    return true;
  }

  void iniciarEdicao(Lista lista) => state = EstadoMontagem(
    rascunho: Rascunho.daLista(lista),
    modo: ModoEditar(lista.id),
    nome: lista.nome.valor,
    data: lista.dataPrevista,
  );

  /// Comprar novamente: os itens e o nome de [lista], sem data.
  void iniciarRepeticao(Lista lista) => state = EstadoMontagem(
    rascunho: Rascunho.daLista(lista),
    modo: const ModoRepetir(),
    nome: lista.nome.valor,
  );

  void aumentar(String produtoId) =>
      _mudarRascunho(state.rascunho.aumentar(produtoId));

  void diminuir(String produtoId) =>
      _mudarRascunho(state.rascunho.diminuir(produtoId));

  void _mudarRascunho(Rascunho rascunho) {
    state = state.copiar(rascunho: rascunho);
    if (state.modo is ModoNova) unawaited(_guardarRascunho(rascunho));
  }

  /// Falhar aqui não atrapalha a montagem, que segue na memória: só loga.
  Future<void> _guardarRascunho(Rascunho rascunho) async {
    try {
      await ref.read(listaRepositoryProvider).guardarRascunho(rascunho);
    } on Object catch (erro, stack) {
      _logErro('falha_ao_guardar_rascunho', 'guardarRascunho', erro, stack);
    }
  }

  void buscarCategoria(String texto) =>
      state = state.copiar(buscaCategoria: texto);

  void buscarProduto(String texto) => state = state.copiar(buscaProduto: texto);

  /// Antes de abrir a tela de produtos de [categoriaId]: ela nasce
  /// filtrada pela busca de categorias, quando esta achou produtos ali.
  void abrirCategoria(String categoriaId) => state = state.copiar(
    buscaProduto: ref
        .read(catalogoProvider)
        .buscaDeProdutoAoAbrir(categoriaId, state.buscaCategoria),
  );

  void mudarNome(String nome) => state = state.copiar(nome: nome);

  void mudarData(DateTime? data) => state = state.comData(data);

  /// Esvazia a montagem. O rascunho de uma lista nova já está guardado para
  /// a próxima; o de uma edição ou recompra é descartado.
  ///
  /// A recompra começa na tela de nome, e voltar dela não chama este
  /// método, de propósito: chamar durante a saída redesenharia a tela com
  /// o título de lista nova, e toda entrada já reinicia o estado
  /// (`iniciarNova`, `iniciarEdicao`, `iniciarRepeticao`).
  void sairSemSalvar() => state = EstadoMontagem(rascunho: Rascunho());

  /// Cria a lista (nova ou recompra) ou salva a edição. É ignorada
  /// quando [nome] não forma um [NomeLista] válido ou quando outro
  /// salvamento ainda está em andamento (toque duplo).
  Future<ResultadoAcao> salvar(String nome, DateTime? data) async {
    if (_salvando) {
      _log(NivelLog.debug, 'salvamento_ignorado', 'em_andamento');
      return ResultadoAcao.ignorada;
    }
    final NomeLista valido;
    try {
      valido = NomeLista(nome);
    } on NomeListaInvalido {
      _log(NivelLog.debug, 'nome_lista_recusado', 'nome_vazio');
      return ResultadoAcao.ignorada;
    }
    final repositorio = ref.read(listaRepositoryProvider);
    final modo = state.modo;
    final rascunho = state.rascunho;
    _salvando = true;
    try {
      switch (modo) {
        case ModoEditar(:final listaId):
          await repositorio.editar(listaId, valido, data, rascunho);
        case ModoNova() || ModoRepetir():
          await repositorio.criar(valido, data, rascunho);
      }
      if (modo is ModoNova) await _guardarRascunho(Rascunho());
    } on Object catch (erro, stack) {
      _logErro('falha_ao_salvar_lista', 'salvar', erro, stack);
      return ResultadoAcao.falhou;
    } finally {
      _salvando = false;
    }
    state = EstadoMontagem(rascunho: Rascunho());
    _log(NivelLog.info, switch (modo) {
      ModoNova() => 'lista_criada',
      ModoEditar() => 'lista_editada',
      ModoRepetir() => 'lista_recomprada',
    }, 'acao_usuario');
    return ResultadoAcao.feita;
  }

  void _logErro(String oQue, String metodo, Object erro, StackTrace stack) =>
      _log(
        NivelLog.erro,
        oQue,
        'erro_repositorio',
        metodo: metodo,
        erro: erro,
        stack: stack,
      );

  void _log(
    NivelLog nivel,
    String oQue,
    String porQue, {
    String metodo = 'salvar',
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
            onde: 'MontagemViewModel.$metodo',
            porQue: porQue,
            como: 'ui',
          ),
          erro: erro,
          stack: stack,
        );
  }
}
