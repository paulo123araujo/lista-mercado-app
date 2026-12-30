import 'package:lista_mercado/core/formato/data_curta.dart';
import 'package:lista_mercado/features/lista/domain/lista.dart';

/// `1 item`, `n itens`.
String textoTotal(int total) => total == 1 ? '1 item' : '$total itens';

/// Rótulo ao lado do total no rodapé da montagem: `item na lista` ou
/// `itens na lista`.
String rotuloTotalNaLista(int total) =>
    total == 1 ? 'item na lista' : 'itens na lista';

/// Texto da [SituacaoLista] no cartão da tela inicial.
String textoSituacao(SituacaoLista situacao) => switch (situacao) {
  NoCarrinho(:final marcados, :final total) =>
    '$marcados de $total no carrinho',
  ComData(:final data) => dataCurta(data),
  SemData() => 'Sem data',
  Concluida() => 'Concluída',
};

/// Subtítulo dos detalhes: `Previsão: <data> · n itens`, `Sem data · n itens`
/// ou `Concluída · n itens`.
String textoSubtitulo(Lista lista) {
  final data = lista.dataPrevista;
  final primeiro = lista.concluida
      ? 'Concluída'
      : data == null
      ? 'Sem data'
      : 'Previsão: ${dataCurta(data)}';
  return '$primeiro · ${textoTotal(lista.totalItens)}';
}

/// Andamento no mercado: `m de n produtos no carrinho` ou `Tudo no carrinho`.
String textoProgresso(Lista lista) => lista.tudoNoCarrinho
    ? 'Tudo no carrinho'
    : '${lista.marcados} de ${lista.itens.length} produtos no carrinho';

/// Erro ao carregar uma lista (Detalhes e No mercado).
const textoErroAoCarregarLista = 'Não foi possível carregar a lista';

/// Rótulo do botão de voltar dos cabeçalhos.
const textoVoltar = 'Voltar';
