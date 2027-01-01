import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_mercado/features/lista/view/aparencia_catalogo_gerado.dart';
import 'package:lista_mercado/features/lista/view/montagem_comum.dart';
import 'package:lista_mercado/features/lista/view/revisao_page.dart';
import 'package:lista_mercado/features/lista/view/rotas.dart';
import 'package:lista_mercado/features/lista/view/textos_lista.dart';
import 'package:lista_mercado/features/lista/viewmodel/catalogo_view_model.dart';
import 'package:lista_mercado/features/lista/viewmodel/montagem_view_model.dart';
import 'package:lista_mercado/ui/components/cabecalho.dart';
import 'package:lista_mercado/ui/components/campo_busca.dart';
import 'package:lista_mercado/ui/components/cartao_produto.dart';
import 'package:material_ui/material_ui.dart';

/// Produtos de uma categoria, com "Adicionar" e quantidade. Quem abre
/// chama antes `abrirCategoria`: o campo nasce com a busca que ela definiu.
class ProdutosPage extends ConsumerWidget {
  const new({required this.categoriaId, super.key});

  final String categoriaId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estado = ref.watch(montagemViewModelProvider);
    final rascunho = estado.rascunho;
    final vm = ref.read(montagemViewModelProvider.notifier);
    final categoria = ref
        .watch(catalogoViewModelProvider)
        .categoria(categoriaId);
    final produtos = ref.watch(produtosVisiveisProvider(categoriaId));
    final navegador = Navigator.of(context);

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Cabecalho(
            titulo: categoria?.nome ?? '',
            voltar: (rotulo: textoVoltar, aoTocar: navegador.maybePop),
            rodape: CampoBusca(
              dica: 'Buscar produto',
              aoMudar: vm.buscarProduto,
              inicial: estado.buscaProduto,
            ),
          ),
          Expanded(
            child: produtos.isEmpty
                ? const NadaEncontrado()
                : GradeDeTres(
                    quantidade: produtos.length,
                    item: (context, i) {
                      final produto = produtos[i];
                      return CartaoProduto(
                        nome: produto.nome,
                        fundo: corDaCategoria(categoriaId),
                        ilustracao: ilustracaoDoProduto(produto.id),
                        quantidade: rascunho.quantidadeDe(produto.id),
                        aoAumentar: () => vm.aumentar(produto.id),
                        aoDiminuir: () => vm.diminuir(produto.id),
                        rotuloAumentar: 'Aumentar ${produto.nome}',
                        rotuloDiminuir: 'Diminuir ${produto.nome}',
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
    );
  }
}
