import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lista_mercado/app/providers.dart';
import 'package:lista_mercado/features/lista/domain/catalogo.dart';

/// Catálogo para as telas (a View não importa `app/`).
final catalogoViewModelProvider = Provider<Catalogo>(
  (ref) => ref.watch(catalogoProvider),
);
