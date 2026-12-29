import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_mercado/app/flavor.dart';
import 'package:lista_mercado/core/log/log_5ws.dart';
import 'package:lista_mercado/features/lista/data/app_database.dart';
import 'package:lista_mercado/features/lista/data/drift_lista_repository.dart';
import 'package:lista_mercado/features/lista/domain/item.dart';
import 'package:lista_mercado/features/lista/domain/lista_repository.dart';

/// Sobrescrito em `bootstrap` com o flavor do entrypoint.
final flavorProvider = Provider<Flavor>((_) => throw UnimplementedError());

final listaRepositoryProvider = Provider<ListaRepository>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return DriftListaRepository(db);
});

final itensProvider = StreamProvider<List<Item>>(
  (ref) => ref.watch(listaRepositoryProvider).observarItens(),
);

final logger5WsProvider = Provider<Logger5Ws>(
  (_) => const DeveloperLogger5Ws(),
);
