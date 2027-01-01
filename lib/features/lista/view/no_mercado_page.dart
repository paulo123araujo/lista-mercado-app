import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_mercado/features/lista/domain/item.dart';
import 'package:lista_mercado/features/lista/view/concluida_page.dart';
import 'package:lista_mercado/features/lista/view/textos_lista.dart';
import 'package:lista_mercado/features/lista/viewmodel/catalogo_view_model.dart';
import 'package:lista_mercado/features/lista/viewmodel/lista_view_model.dart';
import 'package:lista_mercado/features/lista/viewmodel/resultado_acao.dart';
import 'package:lista_mercado/ui/components/aviso.dart';
import 'package:lista_mercado/ui/components/barra_progresso.dart';
import 'package:lista_mercado/ui/components/botao_flutuante.dart';
import 'package:lista_mercado/ui/components/cabecalho.dart';
import 'package:lista_mercado/ui/components/erro_ao_carregar.dart';
import 'package:lista_mercado/ui/components/linha_carrinho.dart';
import 'package:lista_mercado/ui/components/titulo_secao.dart';
import 'package:lista_mercado/ui/tema/cores_app.dart';
import 'package:lista_mercado/ui/tema/icones_app.dart';
import 'package:lista_mercado/ui/tema/textos_app.dart';
import 'package:material_ui/material_ui.dart';

/// "No mercado": marcar os itens; com tudo marcado, "Concluir lista".
class NoMercadoPage extends ConsumerWidget {
  const new({required this.listaId, super.key});

  final int listaId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estado = ref.watch(listaViewModelProvider(listaId));
    final vm = ref.read(listaViewModelProvider(listaId).notifier);
    final catalogo = ref.watch(catalogoViewModelProvider);
    final navegador = Navigator.of(context);
    final lista = estado.value;

    // a lista não existe mais: volta uma vez só
    ref.listen(listaViewModelProvider(listaId), (_, proximo) {
      if (proximo case AsyncData(value: null)) navegador.maybePop();
    });

    Future<void> concluir() async {
      final nome = lista?.nome.valor ?? '';
      final resultado = await vm.concluir();
      if (!context.mounted) return;
      if (resultado == ResultadoAcao.falhou) {
        mostrarAviso(context, textoErroAoConcluir);
      }
      if (resultado != ResultadoAcao.feita) return;
      await navegador.pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => ConcluidaPage(nome: nome)),
        (rota) => rota.isFirst,
      );
    }

    Future<void> alternar(Item item) async {
      final resultado = await vm.alternarComprado(item);
      if (resultado == ResultadoAcao.falhou && context.mounted) {
        mostrarAviso(context, textoErroAoMarcar);
      }
    }

    return Scaffold(
      body: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Cabecalho(
                titulo: lista?.nome.valor ?? '',
                fundo: CoresApp.acao,
                corTexto: CoresApp.textoSobreAcao,
                voltar: (rotulo: textoVoltar, aoTocar: navegador.maybePop),
                rodape: lista == null
                    ? null
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 12,
                        children: [
                          BarraProgresso(
                            valor: lista.progresso,
                            rotulo: 'Progresso das compras',
                          ),
                          Text(
                            textoProgresso(lista),
                            style: TextosApp.apoio.copyWith(
                              color: CoresApp.textoSobreAcao,
                            ),
                          ),
                        ],
                      ),
              ),
              Expanded(
                child: estado.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (_, _) => ErroAoCarregar(
                    texto: textoErroAoCarregarLista,
                    rotuloAcao: textoTentarDeNovo,
                    aoTentar: vm.recarregar,
                  ),
                  data: (lista) => lista == null
                      ? const SizedBox.shrink()
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 112),
                          children: [
                            for (final grupo in lista.grupos(catalogo)) ...[
                              Padding(
                                padding: const EdgeInsets.only(
                                  top: 16,
                                  bottom: 4,
                                ),
                                child: TituloSecao(texto: grupo.categoria.nome),
                              ),
                              for (final (:produto, :item) in grupo.itens)
                                LinhaCarrinho(
                                  key: ValueKey(item.id),
                                  nome: produto.nome,
                                  quantidade: 'qtd: ${item.quantidade}',
                                  marcado: item.comprado,
                                  aoAlternar: () => alternar(item),
                                ),
                            ],
                          ],
                        ),
                ),
              ),
            ],
          ),
          if (lista != null && lista.podeConcluir)
            Positioned(
              right: 16,
              bottom: 30 + MediaQuery.paddingOf(context).bottom,
              child: _Entrada(
                child: BotaoFlutuante(
                  icone: IconesApp.concluir,
                  rotulo: 'Concluir lista',
                  fundo: CoresApp.sucesso,
                  aoTocar: concluir,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Sobe de baixo em 0,35 s; sem animação com "reduzir movimento".
class _Entrada extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<Offset>(
      tween: Tween(begin: const Offset(0, 1.5), end: Offset.zero),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
      builder: (context, deslocamento, filho) =>
          FractionalTranslation(translation: deslocamento, child: filho),
      child: child,
    );
  }
}
