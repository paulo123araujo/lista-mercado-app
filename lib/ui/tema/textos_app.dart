import 'package:material_ui/material_ui.dart';

/// Estilos de texto do app, com os nomes do design ("Padrão do app").
/// Sem cor: a cor vem do contexto.
abstract final class TextosApp {
  static const _gabarito = 'Gabarito';
  static const _figtree = 'Figtree';

  /// Tela inicial, salvar e conclusão.
  static const tituloGrande = TextStyle(
    fontFamily: _gabarito,
    fontWeight: FontWeight.w800,
    fontSize: 36,
    height: 1.05,
  );

  /// Topo das outras telas e total de itens.
  static const titulo = TextStyle(
    fontFamily: _gabarito,
    fontWeight: FontWeight.w800,
    fontSize: 28,
    height: 1.1,
  );

  /// Nome da lista e da categoria.
  static const subtitulo = TextStyle(
    fontFamily: _gabarito,
    fontWeight: FontWeight.w700,
    fontSize: 20,
    height: 1.15,
  );

  /// Itens da lista, busca e campos.
  static const corpo = TextStyle(
    fontFamily: _figtree,
    fontWeight: FontWeight.w500,
    fontSize: 18,
    height: 1.35,
  );

  /// Botões e quantidade no produto.
  static const botao = TextStyle(
    fontFamily: _figtree,
    fontWeight: FontWeight.w700,
    fontSize: 18,
    height: 1,
  );

  /// Datas, qtd, rótulos e avisos.
  static const apoio = TextStyle(
    fontFamily: _figtree,
    fontWeight: FontWeight.w500,
    fontSize: 16,
    height: 1.35,
  );

  /// Nomes nas grades e contadores.
  static const legenda = TextStyle(
    fontFamily: _figtree,
    fontWeight: FontWeight.w600,
    fontSize: 14,
    height: 1.2,
  );
}
