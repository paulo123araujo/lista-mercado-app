enum Flavor {
  dev,
  prod;

  String get titulo => switch (this) {
    Flavor.dev => 'Lista (dev)',
    Flavor.prod => 'Lista de Mercado',
  };
}
