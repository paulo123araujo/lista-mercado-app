# Arquitetura e regras de desenvolvimento

Fonte única das regras do projeto. O `CLAUDE.md` resume e aponta para cá.

## Princípios

- **Seguir a arquitetura existente.** Antes de criar algo, veja como a feature vizinha resolve.
- **Coesão.** Cada arquivo tem uma responsabilidade; o que muda junto fica junto.
- **KISS e YAGNI.** Implemente o que o pedido de hoje exige. Abstrações entram quando o segundo caso real aparece.

## Camadas (MVVM)

```
lib/
  app/                      # bootstrap, flavor, providers (injeção de dependências)
  core/                     # infraestrutura compartilhada (ex.: log/)
  ui/tema/                  # cores, textos e ícones com os nomes do design
  ui/components/            # componentes atômicos reutilizáveis
  features/<feature>/
    domain/                 # entidades, value objects, interface do repositório
    data/                   # implementação do repositório (drift)
    viewmodel/              # estado da tela e ações
    view/                   # widgets da tela
```

| Camada      | Pode importar                                   | Responsabilidade |
|-------------|-------------------------------------------------|------------------|
| `domain`    | apenas Dart (`dart:*`), `package:meta` e o próprio domain | regras de negócio e invariantes |
| `data`      | `domain`, drift                                 | persistência; converte linhas ↔ entidades |
| `viewmodel` | `domain`, `core`, Riverpod, `app/providers.dart` (dependências) | orquestra casos de uso, expõe estado, registra logs |
| `view`      | `viewmodel`, `domain` (entidades para exibir), `ui/components`, `ui/tema`, Flutter | desenhar e repassar eventos |
| `ui/tema`   | Flutter e o pacote de ícones (só em `icones_app.dart`) | valores visuais do design; importável por `view`, `ui/components` e `app` |
| `app`       | tudo                                            | montar dependências (providers) |

### Regras nas entidades

A regra mora no objeto que ela protege. Exemplo:

```dart
final nome = NomeItem('  Leite ');   // apara; lança NomeItemInvalido se vazio
final item = item.alternarComprado(); // retorna cópia; entidade é imutável
```

- Value objects validam no construtor e são imutáveis, com igualdade por valor.
- Entidades expõem operações com nome do negócio (`alternarComprado`), em vez de setters.
- Repositório persiste o que a entidade decidiu; não decide regra.
- ViewModel traduz entrada da tela em objetos do domínio e trata as exceções do domínio.

### View e ViewModel

- A View lê o estado do ViewModel (`ref.watch(...)`) e chama seus métodos; nada mais.
- O ViewModel não conhece widgets. Retorna valores simples (`bool`, `ResultadoAcao`, estado) para a View reagir.
- Ação que pode falhar retorna `ResultadoAcao`: em `falhou`, a View avisa o usuário (`mostrarAviso`); `ignorada` (toque duplo, regra) fica em silêncio. Erro de carregamento usa `ErroAoCarregar`, com "Tentar de novo".
- Atualizações que o usuário vê na hora (ex.: remover) são otimistas no estado do ViewModel.

## Banco e migrações

O banco (drift) muda só por **migração que preserva os dados**, com a ferramenta do drift (`make migracoes` = `dart run drift_dev make-migrations`, configurada em `build.yaml`). Roteiro de toda mudança de esquema:

1. Com o esquema atual, rode `make migracoes` (garante a foto da versão atual em `drift_schemas/`).
2. Mude as tabelas em `lib/features/lista/data/app_database.dart` e suba `schemaVersion`.
3. Rode `make gen` e `make migracoes`: geram a foto nova, `app_database.steps.dart` e os testes em `test/drift/`.
4. Escreva o passo `fromNToM` no `stepByStep` do `AppDatabase`.
5. Preencha o teste de integridade de dados gerado (dados da versão antiga → como devem ficar).

Fotos, `.steps.dart` e testes gerados vão para o git. Versões anteriores à 3 (só dados de teste, sem foto) recriam o banco do zero.

As chaves estrangeiras são conferidas (`PRAGMA foreign_keys`, ligado ao abrir o banco, depois das migrações).

## Catálogo e ilustrações

O catálogo de produtos (categorias, nomes, cores) e as ilustrações em SVG são gerados por `make catalogo` a partir de `tool/catalogo/prototipo.mjs` (script do protótipo de design, ampliado com corredores e produtos de supermercado, sem marca). Os arquivos gerados — `assets/ilustracoes/*.svg`, `lib/features/lista/domain/catalogo_gerado.dart`, `lib/features/lista/view/aparencia_catalogo_gerado.dart` e `docs/ilustracoes-pendentes.md` — vão para o git e não são editados à mão: mude o `prototipo.mjs` e gere de novo. O build não usa Node.

- Produto novo usa um desenho do design: próprio ou uma embalagem (`garrafa`, `lata`, `saco`, `caixa`, `pote`…) com as cores do produto. Ilustração baixada da internet não entra.
- Sem desenho adequado, o produto entra só com o nome (`['Nome']`): usa o desenho da categoria e aparece em `docs/ilustracoes-pendentes.md`. Desenhos novos entram em lotes (`tool/catalogo/desenhos/<lote>.mjs`), seguindo o guia [`docs/ilustracoes.md`](ilustracoes.md).
- O id é o slug do nome e fica gravado nas listas. O gerador falha se um id já publicado sumir: para renomear, mantenha o id antigo em `RENOMEADOS`; para remover de propósito, ponha o id em `REMOVIDOS` (ambos no `prototipo.mjs`).

## Componentes atômicos

- Ficam em `lib/ui/components/`, um componente por arquivo.
- Cores, estilos de texto e ícones vêm só de `lib/ui/tema/` (`CoresApp`, `TextosApp`, `IconesApp`); nada de literal de cor, fonte ou `Icons.*` nos componentes e views. O `ThemeData` do app (`temaApp()`) é montado a partir desses valores.
- Recebem tudo por parâmetro (textos, ícones, callbacks); não leem providers nem conhecem features.
- Estendem por composição: um componente maior combina componentes menores.
- Cada componente tem seu teste de widget isolado; a tela não repete esses testes.

## Testes

- **Unitários** para toda entidade e value object (`test/features/<feature>/domain/`).
- **ViewModel** testado com repositório falso (`test/support/`).
- **Data** testado com banco em memória (`NativeDatabase.memory()`), cobrindo persistência — não regras.
- **Componentes** testados isoladamente.
- **Sem duplicação:** cada regra é testada no nível onde mora. Se a regra está no `NomeItem`, só o teste do `NomeItem` a cobre.
- **E2E** em `integration_test/`, executados no pre-push (`make e2e`) com o celular conectado. Ative o hook com `make setup`. Emergência: `git push --no-verify`. Usam um banco à parte (`lista_mercado_e2e`), limpo antes e depois: as listas do app dev ficam intactas.

## Assinatura do Android

- O flavor `dev` usa sempre a chave de debug. O `prod` usa a chave descrita em `android/key.properties`; sem esse arquivo, cai na de debug (serve para testar, não para publicar).
- `make chave` cria a chave (`~/.android/lista-mercado.jks`) e o `key.properties`, ambos fora do git. Guarde cópia da chave e da senha: sem elas não há como atualizar o app publicado.
- O Android só atualiza um app assinado com a mesma chave. Um prod instalado com a chave de debug precisa ser desinstalado antes de receber o novo, e **isso apaga as listas dele**.

## Logs (5Ws)

Baseado nos 5Ws de application logging citados por Alberto Souza ([artigo](https://dev.to/asouza/a-importancia-de-sistematizar-a-geracao-de-log-nas-aplicacoes-47o8)). O formato abaixo é decisão do projeto.

Uma linha por evento, `chave=valor`, nesta ordem:

```
quando=2026-12-29T21:00:00.000Z quem=usuario o_que=item_adicionado onde=ListaViewModel.adicionar por_que=acao_usuario como=ui
```

| Campo     | Pergunta  | Valor |
|-----------|-----------|-------|
| `quando`  | Quando?   | ISO 8601 em UTC (automático) |
| `quem`    | Quem?     | ator: `usuario` ou `sistema` — nunca identificação pessoal |
| `o_que`   | O quê?    | evento em `snake_case`, no passado (`item_adicionado`) |
| `onde`    | Onde?     | `Classe.metodo` |
| `por_que` | Por quê?  | motivo/regra (`acao_usuario`, `nome_vazio`) |
| `como`    | Como?     | canal (`ui`, `sistema`, futuramente `sync`) |

- Use `Logger5Ws` (`lib/core/log/log_5ws.dart`), obtido por `logger5WsProvider`.
- Níveis: `erro` para exceções (com `erro` e `stack`), `info` para eventos de negócio, `debug` para fluxo e decisões.
- Onde logar: no ViewModel e na infraestrutura; o domínio permanece sem log.
- Valores com espaço, `=` ou `"` saem entre aspas automaticamente.
- Nunca entra no log: nome de item ou qualquer texto digitado, nome, e-mail, telefone, localização, tokens.

## Pacotes

Antes de `flutter pub add <pkg>`, nesta ordem:

1. **O SDK resolve?** (`dart:*`, Flutter, `integration_test` etc.). Se sim, use o SDK.
2. **Vulnerabilidades conhecidas:**
   ```sh
   curl -s https://api.osv.dev/v1/query -d '{"package":{"name":"<pkg>","ecosystem":"Pub"}}'
   ```
   Resposta `{}` = nenhuma conhecida.
3. **Manutenção:** no pub.dev, última publicação recente, publisher verificado e pontuação alta.
4. **Na dúvida, pacote interno** em `packages/<nome>/` (referenciado por `path:`), com o código sob nosso controle.

Registre o resultado da verificação na mensagem do commit que adiciona o pacote.

## LGPD

- **Minimização:** colete só o necessário; documente a finalidade de cada dado novo neste arquivo.
- **Logs sem dados pessoais** (ver seção Logs).
- **Sem analytics/SDKs de terceiros** sem aprovação e base legal registrada.
- **Com sync ou contas:** consentimento explícito antes de enviar dados; funções de exportar e apagar os dados do usuário.

### Dados tratados hoje

| Dado | Onde | Finalidade |
|------|------|------------|
| Itens da lista (produto do catálogo, quantidade, comprado) | SQLite local no aparelho | funcionamento da lista |
| Rascunho da lista nova (produto do catálogo, quantidade) | SQLite local no aparelho, até a lista ser salva | não perder a montagem ao fechar o app |
| Listas (nome, data prevista, concluída) | SQLite local no aparelho | organizar as compras em várias listas |
