import 'package:flutter_test/flutter_test.dart';
import 'package:lista_mercado/ui/components/botao_icone.dart';
import 'package:lista_mercado/ui/components/cabecalho.dart';
import 'package:lista_mercado/ui/tema/tema_app.dart';
import 'package:lista_mercado/ui/tema/textos_app.dart';
import 'package:material_ui/material_ui.dart';

Widget _montar(Widget filho, {double largura = 390}) => MaterialApp(
  theme: temaApp(),
  home: Scaffold(
    body: Center(
      child: SizedBox(width: largura, child: filho),
    ),
  ),
);

double? _tamanho(WidgetTester tester, String texto) =>
    tester.widget<Text>(find.text(texto)).style!.fontSize;

void main() {
  testWidgets('sem aoVoltar não mostra botão de voltar', (tester) async {
    await tester.pumpWidget(_montar(const Cabecalho(titulo: 'Minhas listas')));

    expect(find.byType(BotaoIcone), findsNothing);
  });

  testWidgets('com aoVoltar mostra e chama', (tester) async {
    var voltou = 0;
    await tester.pumpWidget(
      _montar(
        Cabecalho(
          titulo: 'Revisar lista',
          voltar: (rotulo: 'Voltar', aoTocar: () => voltou++),
        ),
      ),
    );

    await tester.tap(find.bySemanticsLabel('Voltar'));

    expect(voltou, 1);
  });

  testWidgets('grande usa tituloGrande, senão titulo', (tester) async {
    await tester.pumpWidget(
      _montar(const Cabecalho(titulo: 'Minhas listas', grande: true)),
    );
    expect(_tamanho(tester, 'Minhas listas'), TextosApp.tituloGrande.fontSize);

    await tester.pumpWidget(_montar(const Cabecalho(titulo: 'Revisar lista')));
    expect(_tamanho(tester, 'Revisar lista'), TextosApp.titulo.fontSize);
  });

  testWidgets('grande: voltar numa linha acima do título', (tester) async {
    await tester.pumpWidget(
      _montar(
        Cabecalho(
          titulo: 'Dê um nome',
          grande: true,
          voltar: (rotulo: 'Voltar', aoTocar: () {}),
        ),
      ),
    );

    final voltar = tester.getRect(find.byType(BotaoIcone));
    final titulo = tester.getRect(find.text('Dê um nome'));
    expect(voltar.bottom, lessThanOrEqualTo(titulo.top));
  });

  testWidgets('normal: voltar ao lado do título', (tester) async {
    await tester.pumpWidget(
      _montar(
        Cabecalho(
          titulo: 'Padaria',
          voltar: (rotulo: 'Voltar', aoTocar: () {}),
        ),
      ),
    );

    final voltar = tester.getRect(find.byType(BotaoIcone));
    final titulo = tester.getRect(find.text('Padaria'));
    expect(voltar.right, lessThanOrEqualTo(titulo.left));
  });

  testWidgets('mostra subtítulo e rodapé quando dados', (tester) async {
    await tester.pumpWidget(
      _montar(
        const Cabecalho(
          titulo: 'Compras da semana',
          subtitulo: 'qua., 30 de dezembro',
          rodape: Text('busca'),
        ),
      ),
    );

    expect(find.text('qua., 30 de dezembro'), findsOneWidget);
    expect(find.text('busca'), findsOneWidget);
  });

  testWidgets('título longo não estoura em 320 px', (tester) async {
    await tester.pumpWidget(
      _montar(
        Cabecalho(
          titulo: 'Compras ' * 10,
          voltar: (rotulo: 'Voltar', aoTocar: () {}),
        ),
        largura: 320,
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('título longo com fonte ampliada ocupa no máximo 2 linhas', (
    tester,
  ) async {
    final titulo = 'Compras ' * 20;
    await tester.pumpWidget(
      MaterialApp(
        theme: temaApp(),
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(2)),
          child: Scaffold(
            body: Center(
              child: SizedBox(
                width: 320,
                child: Cabecalho(titulo: titulo, grande: true),
              ),
            ),
          ),
        ),
      ),
    );

    final linha =
        TextosApp.tituloGrande.fontSize! * TextosApp.tituloGrande.height! * 2;
    expect(
      tester.getSize(find.text(titulo)).height,
      lessThanOrEqualTo(linha * 2 + 1),
    );
  });
}
