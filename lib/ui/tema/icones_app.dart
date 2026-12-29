import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:lucide_icons_flutter/lucide_icons_500.dart';
import 'package:material_ui/material_ui.dart';

/// Ícones do app (Lucide, traço 2,5 em 24px), com nomes do uso.
/// Único arquivo que importa o pacote de ícones.
abstract final class IconesApp {
  static const double tamanho = 24;

  static const IconData adicionar = LucideIcons500.plus;
  static const IconData diminuir = LucideIcons500.minus;
  static const IconData editar = LucideIcons500.pencil;
  static const IconData compras = LucideIcons500.shoppingCart;
  static const IconData buscar = LucideIcons500.search;
  static const IconData avancar = LucideIcons500.arrowRight;
  static const IconData voltar = LucideIcons500.chevronLeft;
  static const IconData concluir = LucideIcons500.check;
  static const IconData comprarNovamente = LucideIcons500.rotateCw;

  /// Faz o build de release levar só os glifos usados das fontes do
  /// pacote. Chamar uma vez, antes do `runApp`.
  static void prepararIcones() => LucideIcons.forceCompileTimeTreeShaking();
}
