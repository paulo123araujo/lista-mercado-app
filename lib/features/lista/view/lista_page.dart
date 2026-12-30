import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_mercado/features/lista/view/categorias_page.dart';
import 'package:lista_mercado/features/lista/view/rotas.dart';
import 'package:lista_mercado/features/lista/viewmodel/catalogo_view_model.dart';
import 'package:lista_mercado/features/lista/viewmodel/lista_view_model.dart';
import 'package:lista_mercado/features/lista/viewmodel/montagem_view_model.dart';
import 'package:lista_mercado/ui/components/botao_flutuante.dart';
import 'package:lista_mercado/ui/components/cabecalho.dart';
import 'package:lista_mercado/ui/components/item_marcavel.dart';
import 'package:lista_mercado/ui/tema/cores_app.dart';
import 'package:lista_mercado/ui/tema/icones_app.dart';
import 'package:material_ui/material_ui.dart';

/// Itens de uma lista (provisória até a tela de detalhes): marcar como
/// comprado e editar.
class ListaPage extends ConsumerWidget {
  const new({required this.listaId, super.key});

  final int listaId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estado = ref.watch(listaViewModelProvider(listaId));
    final vm = ref.read(listaViewModelProvider(listaId).notifier);
    final catalogo = ref.watch(catalogoViewModelProvider);
    final navegador = Navigator.of(context);

    final lista = estado.value;

    return Scaffold(
      floatingActionButtonLocation: FloatingActionButtonLocation.startFloat,
      floatingActionButton: lista == null
          ? null
          : BotaoFlutuante(
              icone: IconesApp.editar,
              rotulo: 'Editar',
              fundo: CoresApp.texto,
              aoTocar: () {
                ref
                    .read(montagemViewModelProvider.notifier)
                    .iniciarEdicao(lista);
                navegador.push(
                  MaterialPageRoute<void>(
                    settings: const RouteSettings(name: Rotas.categorias),
                    builder: (_) => const CategoriasPage(),
                  ),
                );
              },
            ),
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
