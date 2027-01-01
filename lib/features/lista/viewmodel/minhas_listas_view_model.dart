import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_mercado/app/providers.dart';
import 'package:lista_mercado/features/lista/domain/lista.dart';

final minhasListasViewModelProvider =
    StreamNotifierProvider<MinhasListasViewModel, List<Lista>>(
      MinhasListasViewModel.new,
    );

/// Listas da tela inicial: abertas primeiro, depois concluídas; dentro de
/// cada grupo, da mais recente para a mais antiga.
class MinhasListasViewModel extends StreamNotifier<List<Lista>> {
  @override
  Stream<List<Lista>> build() => ref
      .watch(listaRepositoryProvider)
      .observarListas()
      .map(ordenarParaInicio);

  /// Tenta carregar de novo depois de um erro, reabrindo o repositório.
  void recarregar() => ref
    ..invalidate(listaRepositoryProvider)
    ..invalidateSelf();
}
