import 'package:lista_mercado/core/log/log_5ws.dart';

class LoggerEmMemoria implements Logger5Ws {
  final registros = <(NivelLog, Evento5Ws)>[];

  @override
  void registrar(
    NivelLog nivel,
    Evento5Ws evento, {
    Object? erro,
    StackTrace? stack,
  }) => registros.add((nivel, evento));
}
