import 'package:material_ui/material_ui.dart';

/// Campo de texto com um botão de ação ao lado.
/// O texto só é limpo quando [aoConfirmar] retorna `true`.
class CampoComAcao extends StatefulWidget {
  const new({
    required this.rotulo,
    required this.icone,
    required this.aoConfirmar,
    this.chaveAcao,
    super.key,
  });

  final String rotulo;
  final IconData icone;
  final Future<bool> Function(String texto) aoConfirmar;
  final Key? chaveAcao;

  @override
  State<CampoComAcao> createState() => _CampoComAcaoState();
}

class _CampoComAcaoState extends State<CampoComAcao> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _confirmar() async {
    final aceito = await widget.aoConfirmar(_controller.text);
    if (aceito && mounted) _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            decoration: InputDecoration(labelText: widget.rotulo),
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _confirmar(),
          ),
        ),
        IconButton(
          key: widget.chaveAcao,
          icon: Icon(widget.icone),
          onPressed: _confirmar,
        ),
      ],
    );
  }
}
