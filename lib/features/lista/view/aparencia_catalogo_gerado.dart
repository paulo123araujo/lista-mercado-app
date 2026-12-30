// Gerado por tool/catalogo/gerar.mjs — não editar.
import 'package:lista_mercado/ui/tema/cores_app.dart';
import 'package:material_ui/material_ui.dart';

const _cores = <String, Color>{
  'hortifruti': Color(0xFFCFE8AE),
  'padaria': Color(0xFFFFDF9E),
  'acougue': Color(0xFFFFC8BD),
  'frios-e-laticinios': Color(0xFFC9E1FF),
  'mercearia': Color(0xFFF7D3A8),
  'matinais': Color(0xFFFFF0A8),
  'temperos-e-molhos': Color(0xFFE3EFB0),
  'enlatados-e-conservas': Color(0xFFD4E6E1),
  'doces-e-salgadinhos': Color(0xFFF3C6DC),
  'bebidas': Color(0xFFFFCF7A),
  'congelados': Color(0xFFBDEAF0),
  'limpeza': Color(0xFFD6D2FA),
  'higiene': Color(0xFFBFEED8),
  'pet-shop': Color(0xFFECD3BA),
  'bebe': Color(0xFFFFD6E4),
  'casa-e-cozinha': Color(0xFFDCDFE3),
};

/// Cor de fundo dos quadros da categoria e de seus produtos.
Color corDaCategoria(String categoriaId) =>
    _cores[categoriaId] ?? CoresApp.divisorClaro;

/// Ilustração (asset SVG) do produto.
String ilustracaoDoProduto(String produtoId) =>
    'assets/ilustracoes/$produtoId.svg';

/// Ilustração (asset SVG) da categoria.
String ilustracaoDaCategoria(String categoriaId) =>
    'assets/ilustracoes/categoria-$categoriaId.svg';
