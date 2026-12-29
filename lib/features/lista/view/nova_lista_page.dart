import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_mercado/core/formato/data_curta.dart';
import 'package:lista_mercado/features/lista/viewmodel/minhas_listas_view_model.dart';
import 'package:lista_mercado/ui/components/botao_principal.dart';
import 'package:lista_mercado/ui/components/cabecalho.dart';
import 'package:lista_mercado/ui/components/campo_data.dart';
import 'package:lista_mercado/ui/components/campo_rotulado.dart';
import 'package:material_ui/material_ui.dart';

/// "Dê um nome para a lista": nome obrigatório e data de previsão opcional.
class NovaListaPage extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<NovaListaPage> createState() => _NovaListaPageState();
}

class _NovaListaPageState extends ConsumerState<NovaListaPage> {
  var _nome = '';
  DateTime? _data;

  Future<void> _escolherData() async {
    final hoje = DateUtils.dateOnly(DateTime.now());
    final escolhida = await showDatePicker(
      context: context,
      initialDate: _data ?? hoje,
      firstDate: hoje,
      lastDate: hoje.add(const Duration(days: 365)),
    );
    if (escolhida != null) setState(() => _data = escolhida);
  }

  Future<void> _salvar() async {
    final criada = await ref
        .read(minhasListasViewModelProvider.notifier)
        .criar(_nome, _data);
    if (criada && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Cabecalho(
            titulo: 'Dê um nome para a lista',
            grande: true,
            aoVoltar: Navigator.of(context).maybePop,
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 22,
                children: [
                  CampoRotulado(
                    rotulo: 'Nome da lista',
                    dica: 'Ex.: Compras da semana',
                    aoMudar: (texto) => setState(() => _nome = texto),
                  ),
                  CampoData(
                    rotulo: 'Data de previsão',
                    dica: 'Sem data',
                    texto: data == null ? null : dataCurta(data),
                    aoTocar: _escolherData,
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              child: BotaoPrincipal(
                rotulo: 'Salvar',
                aoTocar: _nome.trim().isEmpty ? null : _salvar,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
