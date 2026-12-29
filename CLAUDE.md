# lista-mercado-app

App Flutter (Android) de lista de mercado. Arquitetura MVVM com regras de negócio nas entidades.

**Antes de criar arquivo ou camada, escrever log, instalar pacote ou tratar dado do usuário → leia `docs/arquitetura.md`.** Ele é a fonte única dessas regras; este arquivo é o resumo.

## Princípios
- Siga a arquitetura e o design existentes; código novo se parece com o vizinho.
- Coesão: cada classe/arquivo tem uma responsabilidade.
- KISS e YAGNI: a solução mais simples que atende o pedido de hoje.

## Camadas (`lib/features/<feature>/`)
- `domain/` — entidades e value objects com as regras de negócio; interface do repositório. Dart puro (+ `meta` para `@immutable`).
- `data/` — implementação do repositório (drift).
- `viewmodel/` — estado e ações da tela; único ponto que a View chama.
- `view/` — só desenha e repassa eventos ao ViewModel.
- Direção: view → viewmodel → domain ← data. Compartilhado: `lib/core/` e `lib/ui/components/`.

## Componentes
Componentes atômicos em `lib/ui/components/`: parametrizáveis, sem conhecer features, reutilizados pelas Views.
Visual (cores, textos, ícones) em `lib/ui/tema/`; nada de literal nos componentes.

## Testes
- Toda entidade e value object tem teste unitário.
- Cada regra é testada em um único lugar — no nível onde ela mora.
- E2E (`integration_test/`) roda no pre-push (`make e2e`), com o celular conectado.

## Logs
Padrão 5Ws via `Logger5Ws` (`lib/core/log/`): quem, o que, quando, onde, por quê, como. Nenhum dado pessoal ou texto digitado pelo usuário no log.

## Pacotes
Antes de `flutter pub add`: (1) o SDK Flutter/Dart resolve? (2) OSV sem vulnerabilidade conhecida, (3) publicado recentemente e mantido no pub.dev, (4) na dúvida, pacote interno. Registre a verificação na mensagem do commit.

## LGPD
Colete só o necessário e com finalidade documentada; logs sem dados pessoais; nenhum SDK de analytics/terceiros sem aprovação; com sync/conta: consentimento explícito, exportação e exclusão de dados.

## Dívidas técnicas
Ao deixar algo para depois (dívida técnica ou melhoria), anote em `docs/todo.md`.

## Comandos
Veja o `Makefile` (`make setup` uma vez após clonar). Sempre rode com flavor (`make run-dev`). Antes de commitar: `make format analyze test`.
