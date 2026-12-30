import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_mercado/features/lista/view/aparencia_catalogo_gerado.dart';
import 'package:lista_mercado/features/lista/view/montagem_comum.dart';
import 'package:lista_mercado/features/lista/view/revisao_page.dart';
import 'package:lista_mercado/features/lista/view/rotas.dart';
import 'package:lista_mercado/features/lista/viewmodel/catalogo_view_model.dart';
import 'package:lista_mercado/features/lista/viewmodel/montagem_view_model.dart';
import 'package:lista_mercado/ui/components/cabecalho.dart';
import 'package:lista_mercado/ui/components/campo_busca.dart';
import 'package:lista_mercado/ui/components/cartao_produto.dart';
import 'package:material_ui/material_ui.dart';

/// Produtos de uma categoria, com "Adicionar" e quantidade.
class ProdutosPage extends ConsumerStatefulWidget {
  const new({required this.categoriaId, super.key});

  final String categoriaId;

  @override
  ConsumerState<ProdutosPage> createState() => _ProdutosPageState();
}

class _ProdutosPageState extends ConsumerState<ProdutosPage> {
  @override
  void initState() {
    super.initState();
    // cada visita à categoria começa sem busca; o campo também nasce vazio
    unawaited(
      Future.microtask(
        () => ref.read(montagemViewModelProvider.notifier).buscarProduto(''),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rascunho = ref.watch(montagemViewModelProvider).rascunho;
    final vm = ref.read(montagemViewModelProvider.notifier);
    final categoria = ref
        .watch(catalogoViewModelProvider)
        .categoria(widget.categoriaId);
    final produtos = ref.watch(produtosVisiveisProvider(widget.categoriaId));
    final navegador = Navigator.of(context);

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Cabecalho(
            titulo: categoria?.nome ?? '',
            aoVoltar: navegador.maybePop,
            rodape: CampoBusca(
              dica: 'Buscar produto',
              aoMudar: vm.buscarProduto,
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
                        fundo: corDaCategoria(widget.categoriaId),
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
