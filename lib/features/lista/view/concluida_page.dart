import 'dart:async';

import 'package:lista_mercado/ui/components/ilustracao.dart';
import 'package:lista_mercado/ui/tema/cores_app.dart';
import 'package:lista_mercado/ui/tema/textos_app.dart';
import 'package:material_ui/material_ui.dart';

/// "Lista concluída!": aparece por um instante e volta ao início. Com
/// leitor de tela, fica mais tempo, para dar tempo de ser lida.
class ConcluidaPage extends StatefulWidget {
  const new({required this.nome, super.key});

  final String nome;

  @override
  State<ConcluidaPage> createState() => _ConcluidaPageState();
}

class _ConcluidaPageState extends State<ConcluidaPage> {
  Timer? _volta;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // o tempo depende do leitor de tela, que só se lê fora do initState
    _volta ??= Timer(
      MediaQuery.accessibleNavigationOf(context)
          ? const Duration(seconds: 5)
          : const Duration(milliseconds: 1900),
      () => Navigator.of(context).popUntil((rota) => rota.isFirst),
    );
  }

  @override
  void dispose() {
    _volta?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Semantics(
            liveRegion: true,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 32,
                children: [
                  const Ilustracao(
                    caminho: 'assets/imagens/lista-concluida.svg',
                    tamanho: 108,
                  ),
                  Column(
                    spacing: 8,
                    children: [
                      Text(
                        'Lista concluída!',
                        textAlign: TextAlign.center,
                        style: TextosApp.tituloGrande.copyWith(
                          color: CoresApp.texto,
                        ),
                      ),
                      Text(
                        widget.nome,
                        textAlign: TextAlign.center,
                        style: TextosApp.apoio.copyWith(
                          color: CoresApp.textoApoio,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
