import 'package:lista_mercado/core/formato/data_curta.dart';
import 'package:lista_mercado/features/lista/domain/lista.dart';

/// `1 item`, `n itens`.
String textoTotal(int total) => total == 1 ? '1 item' : '$total itens';

/// Texto da [SituacaoLista] no cartão da tela inicial.
String textoSituacao(SituacaoLista situacao) => switch (situacao) {
  NoCarrinho(:final marcados, :final total) =>
    '$marcados de $total no carrinho',
  ComData(:final data) => dataCurta(data),
  SemData() => 'Sem data',
};
