# Tema, fontes, ícones e componentes base — plano de implementação

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Embutir Gabarito/Figtree, ícones Lucide e os valores visuais do design em `lib/ui/tema/`, trocar o tema do app e criar 10 componentes genéricos em `lib/ui/components/`.

**Architecture:** Valores com nomes do design (`CoresApp`, `TextosApp`, `IconesApp`) são a fonte única; `temaApp()` monta o `ThemeData` a partir deles para os widgets do Material; componentes novos usam os valores direto e recebem tudo por parâmetro.

**Tech Stack:** Flutter 3.50.4, `package:material_ui/material_ui.dart`, `lucide_icons_flutter` 4.0.5, flutter_test.

**Spec:** `docs/superpowers/specs/2026-12-29-tema-componentes-base-design.md` (tabelas de cores, estilos, ícones e medidas dos componentes estão lá; este plano não as repete).

## Global Constraints

- Imports de widgets: `package:material_ui/material_ui.dart`, como os vizinhos.
- Cores, estilos de texto e ícones só via `lib/ui/tema/`; nenhum literal de cor/fonte/`Icons.*` em componentes novos.
- Só `lib/ui/tema/icones_app.dart` importa `package:lucide_icons_flutter`.
- Componentes: um por arquivo, tudo por parâmetro, sem providers nem features; construtor `const new({...})` como os vizinhos.
- Rótulos e textos em português; nomes de classes/parâmetros em português, como no spec.
- Alturas do design (52, 56, 58, 62) são **mínimas** (`minHeight`), para não cortar texto com a fonte do sistema ampliada. *(Chamada do plano.)*
- Alvo de toque ≥ 44 px; todo botão só de ícone tem rótulo acessível.
- Antes de cada commit: `make format analyze test` sem erros. Commits terminam com `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.

## Review Focus

1. **Texto longo** (título de lista com 60+ caracteres, rótulo longo de botão) em tela de 320 px → quebra ou reticências, sem faixa de overflow. Teste em `Cabecalho` e `BotaoFlutuante`.
2. **Fonte do sistema ampliada** (escala 2,0) → `BotaoPrincipal` e `SeloContador` crescem sem overflow. Teste em cada um.
3. **Número grande no selo** (`999`) → selo alarga, continua legível. Teste em `SeloContador`.
4. **Progresso inválido** (`-0.5`, `1.7`, `double.nan`) → barra vazia, cheia e vazia, sem exceção. Teste em `BarraProgresso`.
5. **Alvo de toque e leitor de tela** nos botões pequenos (`BotaoIcone` 40×44 no controle de quantidade) → cumpre `androidTapTargetGuideline` e anuncia o rótulo. Teste em `BotaoIcone` e `ControleQuantidade`.

---

## Mapa de arquivos

| Arquivo | Responsabilidade |
|---|---|
| `assets/fonts/gabarito/Gabarito-{Bold,ExtraBold}.ttf`, `OFL.txt` | fonte de títulos |
| `assets/fonts/figtree/Figtree-{Regular,Medium,SemiBold,Bold}.ttf`, `OFL.txt` | fonte do resto |
| `lib/ui/tema/cores_app.dart` | `CoresApp` |
| `lib/ui/tema/textos_app.dart` | `TextosApp` |
| `lib/ui/tema/icones_app.dart` | `IconesApp` (único import do Lucide) |
| `lib/ui/tema/tema_app.dart` | `ThemeData temaApp()` |
| `lib/ui/components/<componente>.dart` | um componente cada |
| `test/ui/tema/tema_app_test.dart`, `test/ui/components/<componente>_test.dart` | testes |

Ajuda comum nos testes de componente (repetir em cada arquivo, como os vizinhos fazem):

```dart
Widget _montar(Widget filho, {double largura = 390, double escala = 1}) =>
    MaterialApp(
      theme: temaApp(),
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(escala)),
        child: Scaffold(body: Center(child: SizedBox(width: largura, child: filho))),
      ),
    );
```

"Sem overflow" nos testes = `expect(tester.takeException(), isNull)` depois do `pumpWidget`.

---

### Task 1: Fontes, cores, textos e tema do app

**Files:**
- Create: `assets/fonts/...` (mapa acima), `lib/ui/tema/cores_app.dart`, `lib/ui/tema/textos_app.dart`, `lib/ui/tema/tema_app.dart`
- Modify: `pubspec.yaml`, `lib/app/app.dart`, `docs/arquitetura.md`, `CLAUDE.md`
- Test: `test/ui/tema/tema_app_test.dart`

**Interfaces:**
- Produces: `abstract final class CoresApp` com `static const Color cabecalho, acao, acaoEscura, texto, textoApoio, sucesso, bordaCampo, divisor, divisorClaro, fundo, sombra` (valores na tabela do spec; `sombra = Color(0x52231A16)`).
- Produces: `abstract final class TextosApp` com `static const TextStyle tituloGrande, titulo, subtitulo, corpo, botao, apoio, legenda` (fonte/peso/tamanho/`height` da tabela do spec; sem cor). Famílias: `'Gabarito'`, `'Figtree'`.
- Produces: `ThemeData temaApp()`.

- [ ] **Step 1: Obter as fontes.** TTF estáticos com os nomes do mapa. Se a fonte oficial só tiver o arquivo variável (`Gabarito[wght].ttf`, `Figtree[wght].ttf` em `google/fonts`), gerar cada peso localmente com `fonttools varLib.instancer <arquivo> wght=<peso> -o <saída>` (ferramenta local, não entra no app). Copiar o `OFL.txt` de cada família. Conferir: `ls assets/fonts/*` mostra 6 `.ttf` + 2 `OFL.txt`.

- [ ] **Step 2: Declarar em `pubspec.yaml`** (`flutter: fonts:`), família `Gabarito` (700, 800) e `Figtree` (400, 500, 600, 700), cada asset com seu `weight`. Rodar `flutter pub get`: sem erro.

- [ ] **Step 3: Escrever o teste que falha** `test/ui/tema/tema_app_test.dart`:

```dart
test('tema vem dos valores do app', () {
  final tema = temaApp();
  expect(tema.colorScheme.primary, CoresApp.acao);
  expect(tema.colorScheme.onSurface, CoresApp.texto);
  expect(tema.scaffoldBackgroundColor, CoresApp.fundo);
  expect(tema.textTheme.bodyLarge!.fontFamily, 'Figtree');
  expect(tema.textTheme.headlineMedium!.fontFamily, 'Gabarito');
});

testWidgets('checkbox marcado usa a cor de sucesso', (tester) async {
  await tester.pumpWidget(MaterialApp(
    theme: temaApp(),
    home: Scaffold(body: Checkbox(value: true, onChanged: (_) {})),
  ));
  final cor = temaApp().checkboxTheme.fillColor!
      .resolve({WidgetState.selected});
  expect(cor, CoresApp.sucesso);
});
```

- [ ] **Step 4: Rodar** `flutter test test/ui/tema/tema_app_test.dart` → FALHA (arquivos não existem).

- [ ] **Step 5: Implementar** `CoresApp`, `TextosApp` e `temaApp()`. `temaApp()`: `fontFamily: 'Figtree'`, `scaffoldBackgroundColor: CoresApp.fundo`, `ColorScheme.light(primary: acao, onPrimary: branco, surface: fundo, onSurface: texto)`, `TextTheme` mapeando `displaySmall→tituloGrande`, `headlineMedium→titulo`, `titleLarge→subtitulo`, `bodyLarge→corpo`, `labelLarge→botao`, `bodyMedium→apoio`, `labelMedium→legenda` (chamada do plano; o teste só fixa as famílias), `checkboxTheme` com `fillColor` `sucesso` quando selecionado, `inputDecorationTheme` com `OutlineInputBorder` 2 px `bordaCampo` raio 16, `iconTheme` tamanho 24.

- [ ] **Step 6: Rodar** o teste → PASSA.

- [ ] **Step 7: Trocar o tema do app.** Em `lib/app/app.dart`, `theme: temaApp()` no lugar de `ThemeData(colorSchemeSeed: Colors.green)`. `make test` → tudo passa.

- [ ] **Step 8: Documentar.** `docs/arquitetura.md`: `ui/tema/` na árvore ("cores, textos e ícones com nomes do design"), linha na tabela de camadas (importável por `view`, `ui/components` e `app`; importa só Flutter e o pacote de ícones) e a regra "cores, textos e ícones só via `lib/ui/tema/`" na seção Componentes atômicos. `CLAUDE.md`: em Componentes, uma linha "Visual (cores, textos, ícones) em `lib/ui/tema/`; nada de literal nos componentes."

- [ ] **Step 9: Conferir no aparelho** `make run-dev`: títulos e texto em Figtree/Gabarito, sem tema verde. Commit:

```bash
git add assets/fonts pubspec.yaml lib/ui/tema lib/app/app.dart test/ui/tema docs/arquitetura.md CLAUDE.md
git commit -m "feat: fontes Gabarito/Figtree e tema do app com valores do design"
```

---

### Task 2: Ícones Lucide

**Files:**
- Create: `lib/ui/tema/icones_app.dart`
- Modify: `pubspec.yaml`, `lib/app/app.dart` (`bootstrap`), `lib/features/lista/view/lista_page.dart`, `test/arquitetura/camadas_test.dart`

**Interfaces:**
- Produces: `abstract final class IconesApp` com `static const double tamanho = 24` e `static const IconData adicionar, diminuir, editar, compras, buscar, avancar, voltar, concluir, comprarNovamente` (mapa Lucide do spec).

- [ ] **Step 1: Checklist do pacote** (`docs/arquitetura.md` › Pacotes) para `lucide_icons_flutter`: SDK não resolve; `curl -s https://api.osv.dev/v1/query -d '{"package":{"name":"lucide_icons_flutter","ecosystem":"Pub"}}'` → `{}`; anotar versão, data, publisher e pontuação do pub.dev. Guardar para a mensagem do commit.

- [ ] **Step 2: Escrever o teste que falha** em `test/arquitetura/camadas_test.dart`:

```dart
test('só lib/ui/tema/icones_app.dart importa o Lucide', () {
  final arquivos = Directory('lib').listSync(recursive: true).whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .where((f) => f.readAsStringSync().contains('package:lucide_icons_flutter'))
      .map((f) => f.path.replaceAll(r'\', '/'));
  expect(arquivos, everyElement('lib/ui/tema/icones_app.dart'));
  expect(arquivos, isNotEmpty);
});
```

- [ ] **Step 3: Rodar** `flutter test test/arquitetura/camadas_test.dart` → FALHA (`isNotEmpty`).

- [ ] **Step 4: `flutter pub add lucide_icons_flutter`** e implementar `IconesApp` com a classe da espessura 500 (import e nome exatos: ver README do pacote, seção "Stroke Weights"). Nomes Lucide em camelCase: `plus, minus, pencil, shoppingCart, search, arrowRight, chevronLeft, check, rotateCw`.

- [ ] **Step 5: Confirmar a espessura.** Abrir o app com `Icon(IconesApp.compras, size: 96)` provisório ao lado do SVG do quadro "Padrão do app" (traço 2,5 em 24 px). Se 500 não bater, usar a espessura que bate e registrar no commit. Remover o provisório.

- [ ] **Step 6: Ligar.** Em `bootstrap`, chamar `LucideIcons.forceCompileTimeTreeShaking()` antes de `runApp` — **mas** `app.dart` não pode importar o Lucide (teste do Step 2): expor `static void prepararIcones()` em `IconesApp` que faz essa chamada e chamar `IconesApp.prepararIcones()` em `bootstrap`. Em `ListaPage`, `icone: IconesApp.adicionar`.

- [ ] **Step 7: Rodar** `make format analyze test` → passa. `make apk-dev` → build ok (tree shaking não quebra).

- [ ] **Step 8: Commit** com o checklist na mensagem:

```bash
git add pubspec.yaml pubspec.lock lib/ui/tema/icones_app.dart lib/app/app.dart lib/features/lista/view/lista_page.dart test/arquitetura/camadas_test.dart
git commit -m "feat: ícones Lucide via IconesApp

Pacote lucide_icons_flutter <versão>: SDK não resolve; OSV {}; publicado <data>; publisher <x>; pontuação <y>."
```

---

### Task 3: BotaoIcone e Cabecalho

**Files:**
- Create: `lib/ui/components/botao_icone.dart`, `lib/ui/components/cabecalho.dart`
- Test: `test/ui/components/botao_icone_test.dart`, `test/ui/components/cabecalho_test.dart`

**Interfaces:**
- Consumes: `CoresApp`, `TextosApp`, `IconesApp`.
- Produces: `BotaoIcone({required IconData icone, required String rotulo, required VoidCallback aoTocar, Color cor = CoresApp.texto, double largura = 44})` — altura 44.
- Produces: `Cabecalho({required String titulo, bool grande = false, String? subtitulo, VoidCallback? aoVoltar, Widget? rodape, Color fundo = CoresApp.cabecalho, Color corTexto = CoresApp.texto})`.

- [ ] **Step 1: Testes que falham — BotaoIcone:**
  - `'chama aoTocar ao tocar'`: toca `find.byType(BotaoIcone)` → callback chamado 1 vez.
  - `'anuncia o rótulo'`: `expect(find.bySemanticsLabel('Voltar'), findsOneWidget)`.
  - `'alvo de toque ok com largura 40'`: `largura: 40`; `await expectLater(tester, meetsGuideline(androidTapTargetGuideline))`.

- [ ] **Step 2: Testes que falham — Cabecalho:**
  - `'sem aoVoltar não mostra botão de voltar'`: `find.byType(BotaoIcone)` → `findsNothing`.
  - `'com aoVoltar mostra e chama'`: toca `find.bySemanticsLabel('Voltar')` → callback chamado.
  - `'grande usa tituloGrande'`: `tester.widget<Text>(find.text('Minhas listas')).style!.fontSize` == `TextosApp.tituloGrande.fontSize`; sem `grande`, == `TextosApp.titulo.fontSize`.
  - `'mostra subtítulo e rodapé quando dados'`: `subtitulo: 'qua., 30 de dezembro'`, `rodape: Text('busca')` → ambos `findsOneWidget`.
  - `'título longo não estoura em 320 px'` (Review Focus 1): título com 80 caracteres, `largura: 320`, com `aoVoltar` → `takeException()` nulo.

- [ ] **Step 3: Rodar** `flutter test test/ui/components/botao_icone_test.dart test/ui/components/cabecalho_test.dart` → FALHA.

- [ ] **Step 4: Implementar.** `BotaoIcone`: `Semantics(button: true, label: rotulo)` + `InkResponse`/`IconButton` em `SizedBox(largura, 44)`, ícone `IconesApp.tamanho`, `tooltip: rotulo`. `Cabecalho`: `ColoredBox(fundo)` > `SafeArea(bottom: false)` > padding 16 laterais / 16 base; linha com `BotaoIcone(IconesApp.voltar, 'Voltar', cor: corTexto)` (margem esquerda −8, como no design) + título (quebra de linha liberada); subtítulo em `TextosApp.apoio`; `rodape` com 12 acima.

- [ ] **Step 5: Rodar** os testes → PASSAM. `make format analyze test`.

- [ ] **Step 6: Commit** `feat: componentes BotaoIcone e Cabecalho`.

---

### Task 4: BotaoPrincipal e BotaoFlutuante

**Files:**
- Create: `lib/ui/components/botao_principal.dart`, `lib/ui/components/botao_flutuante.dart`
- Test: `test/ui/components/botao_principal_test.dart`, `test/ui/components/botao_flutuante_test.dart`

**Interfaces:**
- Produces: `BotaoPrincipal({required String rotulo, required VoidCallback? aoTocar})` — `null` = desabilitado.
- Produces: `BotaoFlutuante({required IconData icone, required String rotulo, required VoidCallback aoTocar, Color fundo = CoresApp.acao})`.

- [ ] **Step 1: Testes que falham — BotaoPrincipal:**
  - `'chama aoTocar'`.
  - `'desabilitado não chama e fica com opacidade 0,45'`: `aoTocar: null`; toque não lança; `tester.widget<Opacity>(find.descendant(of: find.byType(BotaoPrincipal), matching: find.byType(Opacity))).opacity` == `0.45`.
  - `'ocupa a largura toda'`: `tester.getSize(find.byType(BotaoPrincipal)).width` == 390.
  - `'fonte ampliada não estoura'` (Review Focus 2): `escala: 2` → `takeException()` nulo.

- [ ] **Step 2: Testes que falham — BotaoFlutuante:**
  - `'mostra ícone e rótulo e chama aoTocar'`: `find.byIcon(IconesApp.compras)` e `find.text('Ir às compras')`; toque chama.
  - `'altura mínima 62'`: `getSize(...).height >= 62`.
  - `'rótulo longo não estoura em 320 px'` (Review Focus 1): rótulo de 40 caracteres → `takeException()` nulo.

- [ ] **Step 3: Rodar** → FALHA.

- [ ] **Step 4: Implementar** com as medidas do spec (raios 29/31, `minHeight` 58/62, sombra `BoxShadow(color: CoresApp.sombra, offset: Offset(0, 8), blurRadius: 20)`, texto branco `TextosApp.botao`). Rótulo do flutuante em `Flexible` com reticências.

- [ ] **Step 5: Rodar** → PASSAM. `make format analyze test`.

- [ ] **Step 6: Commit** `feat: componentes BotaoPrincipal e BotaoFlutuante`.

---

### Task 5: CampoBusca e CampoRotulado

**Files:**
- Create: `lib/ui/components/campo_busca.dart`, `lib/ui/components/campo_rotulado.dart`
- Test: `test/ui/components/campo_busca_test.dart`, `test/ui/components/campo_rotulado_test.dart`

**Interfaces:**
- Produces: `CampoBusca({required String dica, required ValueChanged<String> aoMudar})`.
- Produces: `CampoRotulado({required String rotulo, required ValueChanged<String> aoMudar, String? dica, TextEditingController? controller})`.

- [ ] **Step 1: Testes que falham — CampoBusca:**
  - `'repassa o texto digitado'`: `enterText(find.byType(TextField), 'arroz')` → `aoMudar` recebeu `'arroz'`.
  - `'mostra a dica e o ícone de busca'`: `find.text('Buscar produto')`, `find.byIcon(IconesApp.buscar)`.
  - `'dica é o rótulo acessível'`: `find.bySemanticsLabel('Buscar produto')` → encontrado.

- [ ] **Step 2: Testes que falham — CampoRotulado:**
  - `'mostra o rótulo acima e repassa o texto'`: `find.text('Nome da lista')`; `enterText` → `aoMudar` recebe.
  - `'usa o controller dado'`: controller com `'Feira'` → `find.text('Feira')`.
  - `'rótulo associado ao campo'`: `find.bySemanticsLabel('Nome da lista')` → encontrado.

- [ ] **Step 3: Rodar** → FALHA.

- [ ] **Step 4: Implementar** com medidas do spec. `CampoBusca`: sem borda, fundo `CoresApp.fundo`, raio 16, `minHeight` 52, `prefixIcon` `IconesApp.buscar`, `hintText: dica`, `Semantics(label: dica)`, `TextosApp.corpo`. `CampoRotulado`: `Column` com `Text(rotulo, style: TextosApp.apoio)`, 8, `TextField` (borda vem do tema, Task 1) com `TextosApp.corpo` e `minHeight` 56; marcar o rótulo como do campo (`Semantics(label: rotulo)` em volta do `TextField`, `ExcludeSemantics` no texto visível).

- [ ] **Step 5: Rodar** → PASSAM. `make format analyze test`.

- [ ] **Step 6: Commit** `feat: componentes CampoBusca e CampoRotulado`.

---

### Task 6: TituloSecao, SeloContador e BarraProgresso

**Files:**
- Create: `lib/ui/components/titulo_secao.dart`, `lib/ui/components/selo_contador.dart`, `lib/ui/components/barra_progresso.dart`
- Test: `test/ui/components/titulo_secao_test.dart`, `test/ui/components/selo_contador_test.dart`, `test/ui/components/barra_progresso_test.dart`

**Interfaces:**
- Produces: `TituloSecao({required String texto})`.
- Produces: `SeloContador({required String texto})`.
- Produces: `BarraProgresso({required double valor, Color trilho = CoresApp.acaoEscura, Color preenchimento = CoresApp.cabecalho})` e `double get valorLimitado` (0 a 1; `nan` → 0).

- [ ] **Step 1: Testes que falham:**
  - TituloSecao `'mostra o texto entre duas linhas'`: `find.text('Padaria')`; duas linhas = `find.descendant(of: find.byType(TituloSecao), matching: find.byType(Expanded))` → `findsNWidgets(2)`.
  - SeloContador `'mostra o texto'`; `'número grande alarga o selo'` (Review Focus 3): largura com `'999'` > largura com `'3'`, e `'3'` ≥ 28; `'fonte ampliada não estoura'` (Review Focus 2): `escala: 2` → `takeException()` nulo.
  - BarraProgresso (Review Focus 4):

```dart
test('limita o valor entre 0 e 1', () {
  expect(const BarraProgresso(valor: -0.5).valorLimitado, 0);
  expect(const BarraProgresso(valor: 1.7).valorLimitado, 1);
  expect(const BarraProgresso(valor: double.nan).valorLimitado, 0);
  expect(const BarraProgresso(valor: 0.4).valorLimitado, 0.4);
});
```

  e `testWidgets('preenche a fração do valor')`: largura 300, `valor: 0.5` → o retângulo de preenchimento (`find.byKey(const Key('preenchimento'))`) tem largura 150.

- [ ] **Step 2: Rodar** → FALHA.

- [ ] **Step 3: Implementar** com medidas do spec. `BarraProgresso`: altura 10, raio 5, `FractionallySizedBox(widthFactor: valorLimitado, alignment: Alignment.centerLeft)` com `Key('preenchimento')`. `SeloContador`: `ConstrainedBox(minWidth: 28, minHeight: 28)`, padding lateral 6, raio 14, texto branco `TextosApp.legenda` centralizado.

- [ ] **Step 4: Rodar** → PASSAM. `make format analyze test`.

- [ ] **Step 5: Commit** `feat: componentes TituloSecao, SeloContador e BarraProgresso`.

---

### Task 7: ControleQuantidade e fechamento

**Files:**
- Create: `lib/ui/components/controle_quantidade.dart`
- Modify: `docs/todo.md`
- Test: `test/ui/components/controle_quantidade_test.dart`

**Interfaces:**
- Consumes: `BotaoIcone(..., largura: 40)` (Task 3).
- Produces: `ControleQuantidade({required String texto, required VoidCallback aoDiminuir, required VoidCallback aoAumentar, required String rotuloDiminuir, required String rotuloAumentar, TextStyle estilo = TextosApp.apoio})`.

- [ ] **Step 1: Testes que falham:**
  - `'mostra o texto como recebido'`: `texto: 'qtd: 2'` → `find.text('qtd: 2')`.
  - `'menos e mais chamam os callbacks'`: toca `find.bySemanticsLabel('Diminuir Maçã')` e `find.bySemanticsLabel('Aumentar Maçã')` → cada callback 1 vez.
  - `'alvos de toque ok'` (Review Focus 5): `meetsGuideline(androidTapTargetGuideline)`.

- [ ] **Step 2: Rodar** → FALHA.

- [ ] **Step 3: Implementar** com `Row(mainAxisSize: min)`: `BotaoIcone(IconesApp.diminuir, rotuloDiminuir, cor: CoresApp.acao, largura: 40)`, texto centralizado com `minWidth` 52, `BotaoIcone(IconesApp.adicionar, rotuloAumentar, ...)`.

- [ ] **Step 4: Rodar** → PASSA.

- [ ] **Step 5: Anotar em `docs/todo.md`** (Melhorias futuras): "Peças específicas das telas novas (cartão de lista, quadradinho de categoria, cartão de produto, linha do carrinho, rodapé com total, campo de data) e ilustrações de produtos/categorias: criar junto com cada tela (design em `docs/superpowers/specs/2026-12-29-tema-componentes-base-design.md`)."

- [ ] **Step 6: Verificação final:** `make format analyze test` sem erros; `make e2e` com o celular conectado → passa; `make run-dev` → tela atual com fontes, cores e ícone novos e comportamento igual.

- [ ] **Step 7: Commit** `feat: componente ControleQuantidade e registro das próximas peças`.
