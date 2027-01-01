import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_mercado/features/lista/view/aparencia_catalogo_gerado.dart';
import 'package:lista_mercado/features/lista/view/montagem_comum.dart';
import 'package:lista_mercado/features/lista/view/produtos_page.dart';
import 'package:lista_mercado/features/lista/view/revisao_page.dart';
import 'package:lista_mercado/features/lista/view/rotas.dart';
import 'package:lista_mercado/features/lista/view/textos_lista.dart';
import 'package:lista_mercado/features/lista/viewmodel/catalogo_view_model.dart';
import 'package:lista_mercado/features/lista/viewmodel/montagem_view_model.dart';
import 'package:lista_mercado/ui/components/cabecalho.dart';
import 'package:lista_mercado/ui/components/campo_busca.dart';
import 'package:lista_mercado/ui/components/quadro_categoria.dart';
import 'package:material_ui/material_ui.dart';

/// Primeiro passo da montagem: escolher a categoria.
class CategoriasPage extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estado = ref.watch(montagemViewModelProvider);
    final vm = ref.read(montagemViewModelProvider.notifier);
    final catalogo = ref.watch(catalogoViewModelProvider);
    final categorias = ref.watch(categoriasVisiveisProvider);
    final navegador = Navigator.of(context);

    void sair() {
      vm.sairSemSalvar();
      navegador.pop();
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (saiu, _) {
        if (!saiu) sair();
      },
      child: Scaffold(
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Cabecalho(
              titulo: estado.modo is! ModoEditar
                  ? 'Nova lista'
                  : 'Editar lista',
              voltar: (rotulo: textoVoltar, aoTocar: sair),
              rodape: CampoBusca(
                dica: 'Buscar categoria ou produto',
                aoMudar: vm.buscarCategoria,
              ),
            ),
            Expanded(
              child: categorias.isEmpty
                  ? const NadaEncontrado()
                  : GradeDeTres(
                      quantidade: categorias.length,
                      item: (context, i) {
                        final categoria = categorias[i];
                        final total = estado.rascunho.totalNaCategoria(
                          catalogo,
                          categoria.id,
                        );
                        return QuadroCategoria(
                          nome: categoria.nome,
                          fundo: corDaCategoria(categoria.id),
                          ilustracao: ilustracaoDaCategoria(categoria.id),
                          contador: total > 0 ? '$total' : null,
                          aoTocar: () {
                            // a tela de produtos nasce filtrada pela busca
                            // daqui, quando ela achou produtos na categoria
                            vm.abrirCategoria(categoria.id);
                            navegador.push(
                              MaterialPageRoute<void>(
                                settings: const RouteSettings(
                                  name: Rotas.produtos,
                                ),
                                builder: (_) =>
                                    ProdutosPage(categoriaId: categoria.id),
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
            BarraTotalDaMontagem(
              aoAvancar: () => navegador.push(
                MaterialPageRoute<void>(
                  settings: const RouteSettings(name: Rotas.revisao),
                  builder: (_) => const RevisaoPage(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
