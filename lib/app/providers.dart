import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_mercado/app/flavor.dart';
import 'package:lista_mercado/core/log/log_5ws.dart';
import 'package:lista_mercado/features/lista/data/app_database.dart';
import 'package:lista_mercado/features/lista/data/drift_lista_repository.dart';
import 'package:lista_mercado/features/lista/domain/catalogo.dart';
import 'package:lista_mercado/features/lista/domain/catalogo_gerado.dart';
import 'package:lista_mercado/features/lista/domain/lista_repository.dart';

/// Sobrescrito em `bootstrap` com o flavor do entrypoint.
final flavorProvider = Provider<Flavor>((_) => throw UnimplementedError());

final catalogoProvider = Provider<Catalogo>((_) => catalogoPadrao);

final listaRepositoryProvider = Provider<ListaRepository>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return DriftListaRepository(db, ref.watch(catalogoProvider));
});

final logger5WsProvider = Provider<Logger5Ws>(
  (_) => const DeveloperLogger5Ws(),
);
