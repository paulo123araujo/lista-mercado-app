import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lista_mercado/app/providers.dart';
import 'package:lista_mercado/core/log/log_5ws.dart';
import 'package:lista_mercado/features/lista/domain/catalogo.dart';
import 'package:lista_mercado/features/lista/domain/lista.dart';
import 'package:lista_mercado/features/lista/domain/nome_lista.dart';
import 'package:lista_mercado/features/lista/domain/rascunho.dart';
import 'package:meta/meta.dart';

/// Estado da montagem de uma lista (nova ou em edição).
@immutable
class EstadoMontagem {
  const new({
    required this.rascunho,
    this.buscaCategoria = '',
    this.buscaProduto = '',
    this.editandoListaId,
    this.nome = '',
    this.data,
  });

  final Rascunho rascunho;

  /// Texto da busca na tela de categorias.
  final String buscaCategoria;

  /// Texto da busca na tela de produtos (limpo ao entrar nela).
  final String buscaProduto;

  /// Lista em edição; `null` numa lista nova.
  final int? editandoListaId;

  /// Nome e data da tela final: digitados (ficam ao voltar e avançar) ou,
  /// numa edição, os da lista.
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
    editandoListaId: editandoListaId,
    nome: nome ?? this.nome,
    data: data,
  );

  EstadoMontagem comData(DateTime? novaData) => EstadoMontagem(
    rascunho: rascunho,
    buscaCategoria: buscaCategoria,
    buscaProduto: buscaProduto,
    editandoListaId: editandoListaId,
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
        ref.watch(montagemViewModelProvider).buscaCategoria,
      ),
);

/// Produtos da categoria que combinam com a busca de produto.
final ProviderFamily<List<Produto>, String> produtosVisiveisProvider =
    Provider.family<List<Produto>, String>(
      (ref, categoriaId) => ref
          .watch(catalogoProvider)
          .produtosQueCombinam(
            categoriaId,
            ref.watch(montagemViewModelProvider).buscaProduto,
          ),
    );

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
      state = state.copiar(rascunho: state.rascunho.aumentar(produtoId));

  void diminuir(String produtoId) =>
      state = state.copiar(rascunho: state.rascunho.diminuir(produtoId));

  void buscarCategoria(String texto) =>
      state = state.copiar(buscaCategoria: texto);

  void buscarProduto(String texto) => state = state.copiar(buscaProduto: texto);

  void mudarNome(String nome) => state = state.copiar(nome: nome);

  void mudarData(DateTime? data) => state = state.comData(data);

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
