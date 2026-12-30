# Regras de desenvolvimento e arquitetura MVVM — lista-mercado-app

## Intenção
Fixar as regras de desenvolvimento e de arquitetura do projeto num lugar que humanos e agentes sigam sempre, e adaptar o código existente a elas.

## Regras (do usuário)
- Seguir sempre o design e a arquitetura do projeto.
- Código coeso.
- Pacotes: antes de instalar, verificar se o SDK Flutter/Dart resolve; checar vulnerabilidades conhecidas; checar se é atualizado com frequência; na dúvida, criar pacote interno.
- Seguir a LGPD sempre.
- KISS e YAGNI.
- Arquitetura MVVM, com regras nas entidades, respeitando as camadas.
- Testes unitários sempre para entidades e value objects; sem testes duplicados; alta coesão.
- Testes e2e automatizados executados somente no push.
- Logs no padrão 5Ws (quem, o que, quando, onde, por quê, como), conforme Alberto Souza: https://dev.to/asouza/a-importancia-de-sistematizar-a-geracao-de-log-nas-aplicacoes-47o8 (o artigo não define formato — formato abaixo é decisão do projeto).
- Componentes atômicos, extensíveis e reutilizáveis.

## Decisões
- **Onde:** `CLAUDE.md` (regras curtas, sempre carregadas, aponta para o detalhe) + `docs/arquitetura.md` (camadas, log, checagem de pacotes, LGPD).
- **Camadas:** `lib/core/log/`, `lib/ui/components/`, `lib/features/<feature>/{domain,data,viewmodel,view}`. Dependência: view → viewmodel → domain ← data. View não importa data; domain não importa Flutter nem drift.
- **Regras de negócio** em entidades/value objects (ex.: `NomeItem` rejeita vazio).
- **Log 5Ws:** uma linha chave=valor: `quando=<ISO8601 UTC> quem=<ator anônimo> o_que=<evento> onde=<Classe.metodo> por_que=<motivo> como=<canal>`. Logger interno sobre `dart:developer`. Níveis: erro para exceções, info para eventos de negócio, debug para fluxo. Nenhum dado pessoal nos campos; `quem` é `usuario` ou `sistema` (um id anônimo de instalação fica para quando houver sync e contas; ver `docs/todo.md`).
- **E2E:** `integration_test` (SDK) em `integration_test/`, `make e2e`, hook `.githooks/pre-push` ativado por `make setup` (`core.hooksPath`). Sem aparelho conectado o push falha com mensagem; `--no-verify` permanece como escape.
- **Pacotes:** SDK primeiro → OSV (osv.dev) → última publicação/pontuação no pub.dev → na dúvida, pacote interno.
- **LGPD:** logs sem dados pessoais; minimização com finalidade documentada; nenhum SDK de analytics/terceiros sem aprovação e base legal; ao vir sync/conta: consentimento explícito, exportação e exclusão.
- **Adaptação do código:** `NomeItem` + `Item` com regras; `ListaViewModel` separado da `ListaPage`; logger 5Ws; componentes atômicos usados pela tela (campo com botão de adicionar, item com checkbox); primeiro e2e + hook; corrigir remoção por swipe (remoção otimista via ViewModel).

## Abordagens consideradas
- Log: 5W2H com "quanto" vs **5Ws do artigo** (escolhido pelo usuário).
- E2E: **hook pre-push local** (escolhido) vs CI com emulador vs ambos.
- Código: **adaptar agora** (escolhido) vs só escrever regras.
- Regras: um `CLAUDE.md` grande vs **`CLAUDE.md` curto + `docs/arquitetura.md`** (escolhido — mantém o arquivo sempre carregado enxuto).

## Não-objetivos
Sync, contas, telas novas, analytics, CI com emulador.

## Deixado para o construtor
Nomes internos dos componentes, forma exata do id anônimo de instalação, texto final dos documentos.
