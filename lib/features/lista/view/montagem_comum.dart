import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_mercado/features/lista/view/textos_lista.dart';
import 'package:lista_mercado/features/lista/viewmodel/montagem_view_model.dart';
import 'package:lista_mercado/ui/components/barra_total.dart';
import 'package:lista_mercado/ui/tema/cores_app.dart';
import 'package:lista_mercado/ui/tema/textos_app.dart';
import 'package:material_ui/material_ui.dart';

/// Rodapé com o total do rascunho e a seta para a revisão (desabilitada
/// com o rascunho vazio). Usado em Categorias e Produtos.
class BarraTotalDaMontagem extends ConsumerWidget {
  const new({required this.aoAvancar, super.key});

  final VoidCallback aoAvancar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rascunho = ref.watch(montagemViewModelProvider).rascunho;
    return BarraTotal(
      total: '${rascunho.totalItens}',
      rotulo: rotuloTotalNaLista(rascunho.totalItens),
      rotuloAcao: 'Revisar a lista',
      aoAvancar: rascunho.vazio ? null : aoAvancar,
    );
  }
}

/// Mensagem de busca sem resultado (Categorias e Produtos).
class NadaEncontrado extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
      child: Text(
        'Nada encontrado. Tente buscar por outro nome.',
        textAlign: TextAlign.center,
        style: TextosApp.apoio.copyWith(color: CoresApp.textoApoio),
      ),
    );
  }
}

/// Grade de 3 colunas em que cada linha cresce com o conteúdo (nomes em
/// duas linhas, fonte ampliada), em vez de uma altura fixa por item.
class GradeDeTres extends StatelessWidget {
  const new({required this.quantidade, required this.item, super.key});

  final int quantidade;
  final Widget Function(BuildContext context, int indice) item;

  @override
  Widget build(BuildContext context) {
    final linhas = (quantidade / 3).ceil();
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      itemCount: linhas,
      separatorBuilder: (_, _) => const SizedBox(height: 16),
      itemBuilder: (context, linha) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          for (var coluna = 0; coluna < 3; coluna++)
            Expanded(
              child: linha * 3 + coluna < quantidade
                  ? item(context, linha * 3 + coluna)
                  : const SizedBox.shrink(),
            ),
        ],
      ),
    );
  }
}
