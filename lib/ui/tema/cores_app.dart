import 'package:material_ui/material_ui.dart';

/// Cores do app, com os nomes do design ("Padrão do app").
abstract final class CoresApp {
  /// Fundo do cabeçalho e preenchimento da barra de progresso.
  static const cabecalho = Color(0xFFFFD23F);

  /// Botões principais, +/−, selo e cabeçalho do carrinho.
  static const acao = Color(0xFFC92A17);

  /// Trilho da barra de progresso.
  static const acaoEscura = Color(0xFF8F1A0B);

  /// Texto e botão flutuante escuro.
  static const texto = Color(0xFF231A16);

  /// Textos de apoio e avisos.
  static const textoApoio = Color(0xFF6B5F58);

  /// Checkbox marcado e concluir lista.
  static const sucesso = Color(0xFF1C7C3C);

  /// Borda dos campos.
  static const bordaCampo = Color(0xFF8A7D75);

  /// Linhas do título de seção.
  static const divisor = Color(0xFFE6DFD8);

  /// Linhas entre áreas.
  static const divisorClaro = Color(0xFFEFE9E3);

  /// Texto e ícones sobre `acao`, `sucesso` e `texto` (botões, selo).
  static const textoSobreAcao = Color(0xFFFFFFFF);

  /// Fundo e borda do cartão de lista concluída.
  static const concluidaFundo = Color(0xFFECECEC);

  /// Fundo das telas e da busca.
  static const fundo = Color(0xFFFFFFFF);

  /// Sombra do botão flutuante (texto a 32%).
  static const sombra = Color(0x52231A16);
}
