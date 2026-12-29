import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_mercado/features/lista/view/lista_page.dart';
import 'package:lista_mercado/features/lista/view/textos_lista.dart';
import 'package:lista_mercado/features/lista/viewmodel/minhas_listas_view_model.dart';
import 'package:lista_mercado/ui/components/cabecalho.dart';
import 'package:lista_mercado/ui/components/cartao_lista.dart';
import 'package:lista_mercado/ui/tema/cores_app.dart';
import 'package:lista_mercado/ui/tema/textos_app.dart';
import 'package:material_ui/material_ui.dart';

/// Tela inicial: "Minhas listas".
class InicioPage extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estado = ref.watch(minhasListasViewModelProvider);

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Cabecalho(titulo: 'Minhas listas', grande: true),
          Expanded(
            child: estado.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, _) => const Center(
                child: Text('Não foi possível carregar as listas'),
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
                      aoTocar: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => ListaPage(listaId: lista.id),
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
