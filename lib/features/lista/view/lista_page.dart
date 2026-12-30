import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_mercado/features/lista/viewmodel/catalogo_view_model.dart';
import 'package:lista_mercado/features/lista/viewmodel/lista_view_model.dart';
import 'package:lista_mercado/ui/components/cabecalho.dart';
import 'package:lista_mercado/ui/components/item_marcavel.dart';
import 'package:material_ui/material_ui.dart';

/// Itens de uma lista (provisória até a tela de detalhes): marcar como
/// comprado.
class ListaPage extends ConsumerWidget {
  const new({required this.listaId, super.key});

  final int listaId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estado = ref.watch(listaViewModelProvider(listaId));
    final vm = ref.read(listaViewModelProvider(listaId).notifier);
    final catalogo = ref.watch(catalogoViewModelProvider);
    final navegador = Navigator.of(context);

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Cabecalho(
            titulo: estado.value?.nome.valor ?? '',
            aoVoltar: navegador.maybePop,
          ),
          Expanded(
            child: estado.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => const Center(
                child: Text('Não foi possível carregar a lista'),
              ),
              data: (lista) {
                if (lista == null) {
                  // a lista não existe mais: volta para o início
                  WidgetsBinding.instance.addPostFrameCallback(
                    (_) => navegador.maybePop(),
                  );
                  return const SizedBox.shrink();
                }
                return ListView(
                  padding: const EdgeInsets.only(bottom: 116),
                  children: [
                    for (final item in lista.itens)
                      ItemMarcavel(
                        key: ValueKey(item.id),
                        titulo:
                            '${catalogo.produto(item.produtoId)?.nome} · '
                            'qtd: ${item.quantidade}',
                        marcado: item.comprado,
                        aoAlternar: () => vm.alternarComprado(item),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
