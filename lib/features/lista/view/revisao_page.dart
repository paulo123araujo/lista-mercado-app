import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_mercado/features/lista/view/aparencia_catalogo_gerado.dart';
import 'package:lista_mercado/features/lista/view/nova_lista_page.dart';
import 'package:lista_mercado/features/lista/view/rotas.dart';
import 'package:lista_mercado/features/lista/view/textos_lista.dart';
import 'package:lista_mercado/features/lista/viewmodel/catalogo_view_model.dart';
import 'package:lista_mercado/features/lista/viewmodel/montagem_view_model.dart';
import 'package:lista_mercado/ui/components/botao_principal.dart';
import 'package:lista_mercado/ui/components/cabecalho.dart';
import 'package:lista_mercado/ui/components/controle_quantidade.dart';
import 'package:lista_mercado/ui/components/linha_item.dart';
import 'package:lista_mercado/ui/components/titulo_secao.dart';
import 'package:lista_mercado/ui/tema/cores_app.dart';
import 'package:lista_mercado/ui/tema/textos_app.dart';
import 'package:material_ui/material_ui.dart';

/// Revisão do rascunho, agrupado por categoria, antes de dar nome.
class RevisaoPage extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rascunho = ref.watch(montagemViewModelProvider).rascunho;
    final vm = ref.read(montagemViewModelProvider.notifier);
    final grupos = rascunho.grupos(ref.watch(catalogoViewModelProvider));
    final navegador = Navigator.of(context);

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Cabecalho(
            titulo: 'Revisar lista',
            voltar: (rotulo: textoVoltar, aoTocar: navegador.maybePop),
          ),
          Expanded(
            child: grupos.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 48,
                    ),
                    child: Text(
                      'A lista ficou vazia. Volte e escolha os produtos.',
                      textAlign: TextAlign.center,
                      style: TextosApp.apoio.copyWith(
                        color: CoresApp.textoApoio,
                      ),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                    children: [
                      for (final grupo in grupos) ...[
                        Padding(
                          padding: const EdgeInsets.only(top: 16, bottom: 4),
                          child: TituloSecao(texto: grupo.categoria.nome),
                        ),
                        for (final item in grupo.itens)
                          LinhaItem(
                            fundo: corDaCategoria(grupo.categoria.id),
                            ilustracao: ilustracaoDoProduto(item.produto.id),
                            nome: item.produto.nome,
                            fim: ControleQuantidade(
                              texto: 'qtd: ${item.quantidade}',
                              aoDiminuir: () => vm.diminuir(item.produto.id),
                              aoAumentar: () => vm.aumentar(item.produto.id),
                              rotuloDiminuir: 'Diminuir ${item.produto.nome}',
                              rotuloAumentar: 'Aumentar ${item.produto.nome}',
                            ),
                          ),
                      ],
                    ],
                  ),
          ),
          DecoratedBox(
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: CoresApp.divisorClaro, width: 2),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                child: BotaoPrincipal(
                  rotulo: 'Confirmar',
                  aoTocar: rascunho.vazio
                      ? null
                      : () => navegador.push(
                          MaterialPageRoute<void>(
                            settings: const RouteSettings(name: Rotas.nome),
                            builder: (_) => const NovaListaPage(),
                          ),
                        ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
