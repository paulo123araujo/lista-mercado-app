import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_mercado/features/lista/viewmodel/lista_view_model.dart';
import 'package:lista_mercado/ui/components/cabecalho.dart';
import 'package:lista_mercado/ui/components/campo_com_acao.dart';
import 'package:lista_mercado/ui/components/item_marcavel.dart';
import 'package:lista_mercado/ui/tema/icones_app.dart';
import 'package:material_ui/material_ui.dart';

/// Itens de uma lista (detalhes provisório até as telas de produtos).
class ListaPage extends ConsumerWidget {
  const new({required this.listaId, super.key});

  final int listaId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estado = ref.watch(listaViewModelProvider(listaId));
    final vm = ref.read(listaViewModelProvider(listaId).notifier);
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
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(12),
                      child: CampoComAcao(
                        rotulo: 'Novo item',
                        icone: IconesApp.adicionar,
                        chaveAcao: const Key('adicionar'),
                        aoConfirmar: vm.adicionar,
                      ),
                    ),
                    Expanded(
                      child: ListView(
                        children: [
                          for (final item in lista.itens)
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
