import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_mercado/app/flavor.dart';
import 'package:lista_mercado/app/providers.dart';
import 'package:lista_mercado/features/lista/view/inicio_page.dart';
import 'package:lista_mercado/ui/tema/icones_app.dart';
import 'package:lista_mercado/ui/tema/tema_app.dart';
import 'package:material_ui/material_ui.dart';

void bootstrap(Flavor flavor) {
  IconesApp.prepararIcones();
  runApp(
    ProviderScope(
      overrides: [flavorProvider.overrideWithValue(flavor)],
      child: const ListaMercadoApp(),
    ),
  );
}

class ListaMercadoApp extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final titulo = ref.watch(flavorProvider).titulo;
    return MaterialApp(
      title: titulo,
      theme: temaApp(),
      locale: const Locale('pt', 'BR'),
      supportedLocales: const [Locale('pt', 'BR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const InicioPage(),
    );
  }
}
