import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/core/log/log_5ws.dart';

Evento5Ws _evento({String porQue = 'acao_usuario', String onde = 'X.y'}) =>
    Evento5Ws(
      quem: 'usuario',
      oQue: 'item_adicionado',
      onde: onde,
      porQue: porQue,
      como: 'ui',
      quando: DateTime.utc(2026, 12, 29, 21),
    );

void main() {
  test('formatar gera os 5Ws em ordem fixa', () {
    expect(
      _evento(onde: 'ListaViewModel.adicionar').formatar(),
      'quando=2026-12-29T21:00:00.000Z quem=usuario o_que=item_adicionado '
      'onde=ListaViewModel.adicionar por_que=acao_usuario como=ui',
    );
  });

  test('valor com espaço, = ou aspas sai entre aspas escapado', () {
    expect(
      _evento(porQue: 'nome invalido').formatar(),
      contains('por_que="nome invalido"'),
    );
    expect(_evento(porQue: 'a=b').formatar(), contains('por_que="a=b"'));
    expect(
      _evento(porQue: 'diz "oi"').formatar(),
      contains(r'por_que="diz \"oi\""'),
    );
  });

  test('quando padrão é o instante atual em UTC', () {
    final evento = Evento5Ws(
      quem: 'sistema',
      oQue: 'x',
      onde: 'X.y',
      porQue: 'z',
      como: 'sistema',
    );

    expect(evento.quando.isUtc, isTrue);
  });
}
