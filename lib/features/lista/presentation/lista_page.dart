import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_mercado/app/providers.dart';
import 'package:lista_mercado/features/lista/domain/nome_item.dart';
import 'package:lista_mercado/features/lista/viewmodel/lista_view_model.dart';
import 'package:material_ui/material_ui.dart';

class ListaPage extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<ListaPage> createState() => _ListaPageState();
}

class _ListaPageState extends ConsumerState<ListaPage> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _adicionar() async {
    final nome = _controller.text;
    if (nome.trim().isEmpty) return;
    await ref.read(listaRepositoryProvider).adicionar(NomeItem(nome));
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(listaRepositoryProvider);
    final itens = ref.watch(listaViewModelProvider);

    return Scaffold(
      appBar: AppBar(title: Text(ref.watch(flavorProvider).titulo)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(labelText: 'Novo item'),
                    onSubmitted: (_) => _adicionar(),
                  ),
                ),
                IconButton(
                  key: const Key('adicionar'),
                  icon: const Icon(Icons.add),
                  onPressed: _adicionar,
                ),
              ],
            ),
          ),
          Expanded(
            child: itens.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Erro: $e')),
              data: (lista) => ListView(
                children: [
                  for (final item in lista)
                    Dismissible(
                      key: ValueKey(item.id),
                      onDismissed: (_) => repo.remover(item.id),
                      child: CheckboxListTile(
                        title: Text(item.nome.valor),
                        value: item.comprado,
                        onChanged: (_) =>
                            repo.atualizar(item.alternarComprado()),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
