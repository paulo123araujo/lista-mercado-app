import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lista_mercado/app/app.dart';
import 'package:lista_mercado/app/flavor.dart';
import 'package:lista_mercado/app/providers.dart';
import 'package:lista_mercado/features/lista/data/app_database.dart';
import 'package:lista_mercado/features/lista/data/drift_lista_repository.dart';
import 'package:lista_mercado/features/lista/domain/catalogo_gerado.dart';
import 'package:lista_mercado/ui/components/cartao_lista.dart';
import 'package:material_ui/material_ui.dart';

const _lista = 'Lista E2E';

/// Apaga tudo do banco do teste.
Future<void> _limpar(AppDatabase db) => db.transaction(() async {
  await db.delete(db.itens).go();
  await db.delete(db.listas).go();
  await db.delete(db.itensDoRascunho).go();
});

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('monta, compra e conclui uma lista', (tester) async {
    final semantica = tester.ensureSemantics();
    Future<void> tocar(Finder alvo) async {
      await tester.tap(alvo);
      await tester.pumpAndSettle();
    }

    Finder noCartao(String texto) => find.descendant(
      of: find.ancestor(
        of: find.text(_lista),
        matching: find.byType(CartaoLista),
      ),
      matching: find.text(texto),
    );

    Future<void> revisarESalvar() async {
      await tocar(find.bySemanticsLabel('Voltar'));
      await tocar(find.bySemanticsLabel('Revisar a lista'));
      await tocar(find.text('Confirmar'));
    }

    // banco à parte: o app dev continua instalado (make e2e usa
    // --no-uninstall) e suas listas e rascunho não entram no teste. Limpa
    // também antes, por uma execução anterior interrompida
    final db = AppDatabase(nome: 'lista_mercado_e2e');
    addTearDown(() async {
      await _limpar(db);
      await db.close();
    });
    await _limpar(db);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          flavorProvider.overrideWithValue(Flavor.dev),
          listaRepositoryProvider.overrideWithValue(
            DriftListaRepository(db, catalogoPadrao),
          ),
        ],
        child: const ListaMercadoApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Minhas listas'), findsOneWidget);

    // montar: Maçã e Banana
    await tocar(find.text('Nova lista'));
    await tocar(find.text('Hortifruti'));
    await tocar(find.bySemanticsLabel('Aumentar Maçã'));
    await tocar(find.bySemanticsLabel('Aumentar Banana'));
    await revisarESalvar();
    await tester.enterText(find.byType(TextField), _lista);
    await tester.pump();
    await tocar(find.text('Salvar'));
    expect(noCartao('2 itens'), findsOneWidget);

    // detalhes
    await tocar(find.text(_lista));
    expect(find.text('Sem data · 2 itens'), findsOneWidget);
    expect(find.text('qtd: 1'), findsNWidgets(2));

    // editar: mais uma maçã; volta aos detalhes
    await tocar(find.text('Editar'));
    await tocar(find.text('Hortifruti'));
    await tocar(find.bySemanticsLabel('Aumentar Maçã'));
    await revisarESalvar();
    await tocar(find.text('Salvar'));
    expect(find.text('Sem data · 3 itens'), findsOneWidget);
    expect(find.text('qtd: 2'), findsOneWidget);

    // no mercado: marcar tudo e concluir
    await tocar(find.text('Ir às compras'));
    expect(find.text('0 de 2 produtos no carrinho'), findsOneWidget);
    await tocar(find.text('Maçã'));
    await tocar(find.text('Banana'));
    expect(find.text('Tudo no carrinho'), findsOneWidget);
    await tocar(find.text('Concluir lista'));
    expect(find.text('Lista concluída!'), findsOneWidget);

    // volta sozinho ao início, com o cartão concluído
    await tester.pumpAndSettle(const Duration(seconds: 3));
    expect(find.text('Minhas listas'), findsOneWidget);
    expect(noCartao('Concluída'), findsOneWidget);

    // comprar novamente: voltar não cria nada; salvar cria uma aberta
    await tocar(noCartao('Concluída'));
    await tocar(find.text('Comprar novamente'));
    expect(find.text('Confirme o nome e a data'), findsOneWidget);
    expect(find.widgetWithText(TextField, _lista), findsOneWidget);
    await tocar(find.bySemanticsLabel('Voltar'));
    expect(find.text('Concluída · 3 itens'), findsOneWidget);
    await tocar(find.text('Comprar novamente'));
    await tocar(find.text('Salvar'));
    expect(find.text('Minhas listas'), findsOneWidget);
    expect(noCartao('Sem data'), findsOneWidget);
    expect(noCartao('Concluída'), findsOneWidget);
    semantica.dispose();
  });
}
