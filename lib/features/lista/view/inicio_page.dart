import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_mercado/features/lista/view/aparencia_catalogo_gerado.dart';
import 'package:lista_mercado/features/lista/view/categorias_page.dart';
import 'package:lista_mercado/features/lista/view/detalhes_page.dart';
import 'package:lista_mercado/features/lista/view/rotas.dart';
import 'package:lista_mercado/features/lista/view/textos_lista.dart';
import 'package:lista_mercado/features/lista/viewmodel/catalogo_view_model.dart';
import 'package:lista_mercado/features/lista/viewmodel/minhas_listas_view_model.dart';
import 'package:lista_mercado/features/lista/viewmodel/montagem_view_model.dart';
import 'package:lista_mercado/ui/components/botao_flutuante.dart';
import 'package:lista_mercado/ui/components/cabecalho.dart';
import 'package:lista_mercado/ui/components/cartao_lista.dart';
import 'package:lista_mercado/ui/components/erro_ao_carregar.dart';
import 'package:lista_mercado/ui/components/miniatura_categoria.dart';
import 'package:lista_mercado/ui/tema/cores_app.dart';
import 'package:lista_mercado/ui/tema/icones_app.dart';
import 'package:lista_mercado/ui/tema/textos_app.dart';
import 'package:material_ui/material_ui.dart';

/// Tela inicial: "Minhas listas".
class InicioPage extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estado = ref.watch(minhasListasViewModelProvider);
    final catalogo = ref.watch(catalogoViewModelProvider);

    return Scaffold(
      floatingActionButtonLocation: const _BotaoNoCanto(),
      floatingActionButton: BotaoFlutuante(
        icone: IconesApp.adicionar,
        rotulo: 'Nova lista',
        aoTocar: () async {
          final iniciou = await ref
              .read(montagemViewModelProvider.notifier)
              .iniciarNova();
          if (!iniciou || !context.mounted) return;
          await Navigator.of(context).push(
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
          const Cabecalho(titulo: 'Minhas listas', grande: true),
          Expanded(
            child: estado.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => ErroAoCarregar(
                texto: textoErroAoCarregarListas,
                rotuloAcao: textoTentarDeNovo,
                aoTentar: ref
                    .read(minhasListasViewModelProvider.notifier)
                    .recarregar,
              ),
              data: (listas) {
                if (listas.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Nenhuma lista ainda. Crie a primeira.',
                        textAlign: TextAlign.center,
                        style: TextosApp.apoio.copyWith(
                          color: CoresApp.textoApoio,
                        ),
                      ),
                    ),
                  );
                }
                return ListView.separated(
                  // espaço no fim para o botão flutuante não cobrir o cartão
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 116),
                  itemCount: listas.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, i) {
                    final lista = listas[i];
                    return CartaoLista(
                      key: ValueKey(lista.id),
                      titulo: lista.nome.valor,
                      total: textoTotal(lista.totalItens),
                      situacao: textoSituacao(lista.situacao),
                      esmaecido: lista.concluida,
                      miniaturas: lista.concluida
                          ? const [
                              Icon(
                                IconesApp.concluir,
                                size: IconesApp.tamanho,
                                color: CoresApp.sucesso,
                              ),
                            ]
                          : [
                              for (final categoriaId
                                  in lista.categoriasDosItens(catalogo).take(3))
                                MiniaturaCategoria(
                                  fundo: corDaCategoria(categoriaId),
                                  ilustracao: ilustracaoDaCategoria(
                                    categoriaId,
                                  ),
                                ),
                            ],
                      aoTocar: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          settings: const RouteSettings(name: Rotas.lista),
                          builder: (_) => DetalhesPage(listaId: lista.id),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Botão flutuante a 16 da borda direita e 30 do fundo (acima da área do
/// sistema), como no design.
class _BotaoNoCanto extends FloatingActionButtonLocation {
  const new();

  @override
  Offset getOffset(ScaffoldPrelayoutGeometry geometria) {
    final tamanho = geometria.floatingActionButtonSize;
    return Offset(
      geometria.scaffoldSize.width - tamanho.width - 16,
      geometria.scaffoldSize.height -
          geometria.minViewPadding.bottom -
          tamanho.height -
          30,
    );
  }
}
