import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_mercado/app/providers.dart';
import 'package:lista_mercado/features/lista/viewmodel/lista_view_model.dart';
import 'package:lista_mercado/ui/components/campo_com_acao.dart';
import 'package:lista_mercado/ui/components/item_marcavel.dart';
import 'package:material_ui/material_ui.dart';

class ListaPage extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itens = ref.watch(listaViewModelProvider);
    final vm = ref.read(listaViewModelProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(ref.watch(flavorProvider).titulo)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: CampoComAcao(
              rotulo: 'Novo item',
              icone: Icons.add,
              chaveAcao: const Key('adicionar'),
              aoConfirmar: vm.adicionar,
            ),
          ),
          Expanded(
            child: itens.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => const Center(
                child: Text('Não foi possível carregar a lista'),
              ),
              data: (lista) => ListView(
                children: [
                  for (final item in lista)
                    ItemMarcavel(
                      key: ValueKey(item.id),
                      titulo: item.nome.valor,
                      marcado: item.comprado,
                      aoAlternar: () => vm.alternarComprado(item),
                      aoRemover: () => vm.remover(item),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
