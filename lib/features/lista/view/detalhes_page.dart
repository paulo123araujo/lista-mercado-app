import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_mercado/features/lista/view/aparencia_catalogo_gerado.dart';
import 'package:lista_mercado/features/lista/view/categorias_page.dart';
import 'package:lista_mercado/features/lista/view/no_mercado_page.dart';
import 'package:lista_mercado/features/lista/view/nova_lista_page.dart';
import 'package:lista_mercado/features/lista/view/rotas.dart';
import 'package:lista_mercado/features/lista/view/textos_lista.dart';
import 'package:lista_mercado/features/lista/viewmodel/catalogo_view_model.dart';
import 'package:lista_mercado/features/lista/viewmodel/lista_view_model.dart';
import 'package:lista_mercado/features/lista/viewmodel/montagem_view_model.dart';
import 'package:lista_mercado/ui/components/botao_flutuante.dart';
import 'package:lista_mercado/ui/components/cabecalho.dart';
import 'package:lista_mercado/ui/components/erro_ao_carregar.dart';
import 'package:lista_mercado/ui/components/linha_item.dart';
import 'package:lista_mercado/ui/components/titulo_secao.dart';
import 'package:lista_mercado/ui/tema/cores_app.dart';
import 'package:lista_mercado/ui/tema/icones_app.dart';
import 'package:lista_mercado/ui/tema/textos_app.dart';
import 'package:material_ui/material_ui.dart';

/// Página da lista: itens agrupados por categoria (só leitura). Aberta:
/// "Editar" e "Ir às compras". Concluída: "Comprar novamente".
class DetalhesPage extends ConsumerWidget {
  const new({required this.listaId, super.key});

  final int listaId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estado = ref.watch(listaViewModelProvider(listaId));
    final catalogo = ref.watch(catalogoViewModelProvider);
    final navegador = Navigator.of(context);
    final lista = estado.value;

    // a lista não existe mais: volta uma vez só
    ref.listen(listaViewModelProvider(listaId), (_, proximo) {
      if (proximo case AsyncData(value: null)) navegador.maybePop();
    });

    return Scaffold(
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: lista == null
          ? null
          : lista.concluida
          ? Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              // linha à direita: um Align aqui ocuparia a altura toda e
              // centralizaria o botão no meio da tela
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Flexible(
                    child: BotaoFlutuante(
                      icone: IconesApp.comprarNovamente,
                      rotulo: 'Comprar novamente',
                      aoTocar: () {
                        ref
                            .read(montagemViewModelProvider.notifier)
                            .iniciarRepeticao(lista);
                        navegador.push(
                          MaterialPageRoute<void>(
                            settings: const RouteSettings(name: Rotas.nome),
                            builder: (_) => const NovaListaPage(),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            )
          : Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                spacing: 12,
                children: [
                  BotaoFlutuante(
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
                  Flexible(
                    child: BotaoFlutuante(
                      icone: IconesApp.compras,
                      rotulo: 'Ir às compras',
                      aoTocar: () => navegador.push(
                        MaterialPageRoute<void>(
                          settings: const RouteSettings(name: Rotas.mercado),
                          builder: (_) => NoMercadoPage(listaId: listaId),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Cabecalho(
            titulo: lista?.nome.valor ?? '',
            subtitulo: lista == null ? null : textoSubtitulo(lista),
            voltar: (rotulo: textoVoltar, aoTocar: navegador.maybePop),
          ),
          Expanded(
            child: estado.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => ErroAoCarregar(
                texto: textoErroAoCarregarLista,
                rotuloAcao: textoTentarDeNovo,
                aoTentar: ref
                    .read(listaViewModelProvider(listaId).notifier)
                    .recarregar,
              ),
              data: (lista) {
                if (lista == null) return const SizedBox.shrink();
                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 116),
                  children: [
                    for (final grupo in lista.grupos(catalogo)) ...[
                      Padding(
                        padding: const EdgeInsets.only(top: 16, bottom: 4),
                        child: TituloSecao(texto: grupo.categoria.nome),
                      ),
                      for (final (:produto, :item) in grupo.itens)
                        LinhaItem(
                          fundo: corDaCategoria(grupo.categoria.id),
                          ilustracao: ilustracaoDoProduto(produto.id),
                          nome: produto.nome,
                          fim: Text(
                            'qtd: ${item.quantidade}',
                            style: TextosApp.apoio.copyWith(
                              color: CoresApp.texto,
                            ),
                          ),
                        ),
                    ],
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
