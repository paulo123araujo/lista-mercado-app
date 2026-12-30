import 'dart:developer' as developer;

enum NivelLog {
  debug(500),
  info(800),
  erro(1000);

  new(this.valor);

  final int valor;
}

/// Um evento de log nos 5Ws: quem, o que, quando, onde, por quê, como.
/// Nenhum campo pode conter dado pessoal ou texto digitado pelo usuário.
class Evento5Ws {
  new({
    required this.quem,
    required this.oQue,
    required this.onde,
    required this.porQue,
    required this.como,
    DateTime? quando,
  }) : quando = (quando ?? DateTime.now()).toUtc();

  final DateTime quando;
  final String quem;
  final String oQue;
  final String onde;
  final String porQue;
  final String como;

  String formatar() => [
    'quando=${quando.toIso8601String()}',
    'quem=${_valor(quem)}',
    'o_que=${_valor(oQue)}',
    'onde=${_valor(onde)}',
    'por_que=${_valor(porQue)}',
    'como=${_valor(como)}',
  ].join(' ');

  static final _precisaAspas = RegExp(r'[\s="]');

  /// Valor com espaço, `=` ou aspas vai entre aspas; barra, aspas e
  /// quebras de linha são escapadas, para o evento ficar numa linha só.
  static String _valor(String v) {
    if (!_precisaAspas.hasMatch(v)) return v;
    final escapado = v
        .replaceAll(r'\', r'\\')
        .replaceAll('"', r'\"')
        .replaceAll('\n', r'\n')
        .replaceAll('\r', r'\r');
    return '"$escapado"';
  }
}

abstract interface class Logger5Ws {
  void registrar(
    NivelLog nivel,
    Evento5Ws evento, {
    Object? erro,
    StackTrace? stack,
  });
}

class DeveloperLogger5Ws implements Logger5Ws {
  const new();

  @override
  void registrar(
    NivelLog nivel,
    Evento5Ws evento, {
    Object? erro,
    StackTrace? stack,
  }) {
    developer.log(
      evento.formatar(),
      name: 'lista_mercado',
      level: nivel.valor,
      error: erro,
      stackTrace: stack,
    );
  }
}
