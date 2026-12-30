import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_mercado/core/formato/data_curta.dart';
import 'package:lista_mercado/features/lista/view/rotas.dart';
import 'package:lista_mercado/features/lista/viewmodel/montagem_view_model.dart';
import 'package:lista_mercado/ui/components/botao_principal.dart';
import 'package:lista_mercado/ui/components/cabecalho.dart';
import 'package:lista_mercado/ui/components/campo_data.dart';
import 'package:lista_mercado/ui/components/campo_rotulado.dart';
import 'package:material_ui/material_ui.dart';

/// Último passo da montagem: nome obrigatório e data de previsão opcional.
/// Numa edição, vem preenchida com o nome e a data da lista.
class NovaListaPage extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<NovaListaPage> createState() => _NovaListaPageState();
}

class _NovaListaPageState extends ConsumerState<NovaListaPage> {
  late final EstadoMontagem _inicio = ref.read(montagemViewModelProvider);
  late final TextEditingController _controleNome = TextEditingController(
    text: _inicio.nome,
  );
  late String _nome = _inicio.nome;
  late DateTime? _data = _inicio.data;
  final _focoData = FocusNode(skipTraversal: true);

  bool get _editando => _inicio.editandoListaId != null;

  @override
  void dispose() {
    _controleNome.dispose();
    _focoData.dispose();
    super.dispose();
  }

  Future<void> _escolherData() async {
    // o seletor devolve o foco ao último campo focado ao fechar; com o
    // foco no campo de data, o teclado não reabre sobre o "Salvar"
    _focoData.requestFocus();
    final hoje = DateUtils.dateOnly(DateTime.now());
    final atual = _data;
    // numa edição, a data da lista pode já ter passado
    final primeira = atual != null && atual.isBefore(hoje) ? atual : hoje;
    final escolhida = await showDatePicker(
      context: context,
      initialDate: atual ?? hoje,
      firstDate: primeira,
      lastDate: hoje.add(const Duration(days: 365)),
    );
    if (escolhida != null && mounted) setState(() => _data = escolhida);
  }

  Future<void> _salvar() async {
    final salva = await ref
        .read(montagemViewModelProvider.notifier)
        .salvar(_nome, _data);
    if (!salva || !mounted) return;
    // nova: volta ao início; edição: volta à lista
    Navigator.of(context).popUntil(
      _editando ? ModalRoute.withName(Rotas.lista) : (rota) => rota.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Cabecalho(
            titulo: _editando
                ? 'Confirme o nome e a data'
                : 'Dê um nome para a lista',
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
                    controller: _controleNome,
                    aoMudar: (texto) => setState(() => _nome = texto),
                  ),
                  Focus(
                    focusNode: _focoData,
                    child: CampoData(
                      rotulo: 'Data de previsão',
                      dica: 'Sem data',
                      texto: data == null ? null : dataCurta(data),
                      aoTocar: _escolherData,
                    ),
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
