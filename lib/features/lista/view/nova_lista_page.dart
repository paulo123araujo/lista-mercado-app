import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_mercado/core/formato/data_curta.dart';
import 'package:lista_mercado/features/lista/view/rotas.dart';
import 'package:lista_mercado/features/lista/view/textos_lista.dart';
import 'package:lista_mercado/features/lista/viewmodel/montagem_view_model.dart';
import 'package:lista_mercado/features/lista/viewmodel/resultado_acao.dart';
import 'package:lista_mercado/ui/components/aviso.dart';
import 'package:lista_mercado/ui/components/botao_principal.dart';
import 'package:lista_mercado/ui/components/cabecalho.dart';
import 'package:lista_mercado/ui/components/campo_data.dart';
import 'package:lista_mercado/ui/components/campo_rotulado.dart';
import 'package:material_ui/material_ui.dart';

/// Último passo da montagem: nome obrigatório e data de previsão opcional.
/// Numa edição, vem preenchida com o nome e a data da lista; na recompra
/// ("Comprar novamente"), é a primeira tela e vem com o nome, sem data.
class NovaListaPage extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<NovaListaPage> createState() => _NovaListaPageState();
}

class _NovaListaPageState extends ConsumerState<NovaListaPage> {
  // nome e data ficam na montagem: sobrevivem a voltar e avançar
  late final TextEditingController _controleNome = TextEditingController(
    text: ref.read(montagemViewModelProvider).nome,
  );
  final _focoData = FocusNode(skipTraversal: true);

  MontagemViewModel get _vm => ref.read(montagemViewModelProvider.notifier);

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
    final atual = ref.read(montagemViewModelProvider).data;
    // numa edição, a data da lista pode já ter passado
    final primeira = atual != null && atual.isBefore(hoje) ? atual : hoje;
    final escolhida = await showDatePicker(
      context: context,
      initialDate: atual ?? hoje,
      firstDate: primeira,
      lastDate: hoje.add(const Duration(days: 365)),
    );
    if (escolhida != null && mounted) _vm.mudarData(escolhida);
  }

  Future<void> _salvar() async {
    final estado = ref.read(montagemViewModelProvider);
    final editando = estado.modo is ModoEditar;
    final resultado = await _vm.salvar(estado.nome, estado.data);
    if (!mounted) return;
    if (resultado == ResultadoAcao.falhou) {
      mostrarAviso(context, textoErroAoSalvar);
    }
    if (resultado != ResultadoAcao.feita) return;
    // nova e recompra: volta ao início; edição: volta à lista
    Navigator.of(context).popUntil(
      editando ? ModalRoute.withName(Rotas.lista) : (rota) => rota.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final estado = ref.watch(montagemViewModelProvider);
    final data = estado.data;
    final confirmando = estado.modo is! ModoNova;

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Cabecalho(
            titulo: confirmando
                ? 'Confirme o nome e a data'
                : 'Dê um nome para a lista',
            grande: true,
            voltar: (
              rotulo: textoVoltar,
              aoTocar: Navigator.of(context).maybePop,
            ),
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
                    aoMudar: _vm.mudarNome,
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
                aoTocar: estado.nome.trim().isEmpty ? null : _salvar,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
