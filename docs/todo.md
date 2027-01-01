# Dívidas técnicas e melhorias futuras

Ao deixar algo para depois, anote aqui. Ao resolver, remova o item (o histórico fica no git).

## Dívidas técnicas

### CI e build
- [ ] **Criar a chave de assinatura do prod** com `make chave`, antes de publicar. O build já a usa quando existe; até lá, o prod sai com a chave de debug. Trocar a chave exige desinstalar o app já instalado, o que apaga as listas dele (ver `docs/arquitetura.md`).

## Melhorias futuras

- [ ] **Próximas etapas da tela inicial** (design em `docs/superpowers/specs/2026-12-29-tela-inicial-listas-design.md`):
  - carregar mais ao rolar, se o número de listas crescer;
  - apagar lista; limpar a data depois de escolhida.
- [ ] **Sincronização e lista compartilhada** (ex.: com a família): nova implementação de `ListaRepository` trocada em `listaRepositoryProvider`. Pela LGPD, exige consentimento explícito, exportação e exclusão dos dados do usuário (ver `docs/arquitetura.md`).
- [ ] **Identificador anônimo de instalação no campo `quem` do log**, quando vierem sync e contas.
- [ ] **Publicação na Play Store**: assinatura própria, nome, ícone de 512 px da loja e política de privacidade.
- [ ] **E2E no CI com emulador**, se rodar só no pre-push local deixar de ser suficiente.
