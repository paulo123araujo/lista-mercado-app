/// Como terminou uma ação pedida pela tela.
enum ResultadoAcao {
  /// Feita e gravada.
  feita,

  /// Não se aplicava agora (toque duplo, entrada inválida, regra da
  /// lista): nada mudou e não há o que avisar.
  ignorada,

  /// O repositório falhou: a tela avisa o usuário.
  falhou,
}
