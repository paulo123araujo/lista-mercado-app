import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_mercado/app/flavor.dart';
import 'package:lista_mercado/app/providers.dart';
import 'package:lista_mercado/features/lista/presentation/lista_page.dart';
import 'package:material_ui/material_ui.dart';

void bootstrap(Flavor flavor) {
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
    return MaterialApp(
      title: ref.watch(flavorProvider).titulo,
      theme: ThemeData(colorSchemeSeed: Colors.green),
      home: const ListaPage(),
    );
  }
}
