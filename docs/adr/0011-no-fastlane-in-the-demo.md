# 0011. Sem Fastlane na demo

- **Estado:** Aceito
- **Data:** 2026-11-30
- **Mudança:** [`TCC-004`](../../spdd/prompt/TCC-004-202611301414-[Test]-quality-showcase.md)

## Contexto

O roadmap deixou o Fastlane para a análise da fase 4 decidir, porque a vaga o cita.

- Os trunfos do Fastlane são assinatura (`match`), empacotamento (`gym`) e envio à loja (`pilot`, `deliver`).
- O app nunca vai para a App Store nem para o TestFlight (constituição, regra 9), então nada disso tem uso aqui.
- Build, testes, lint, auditoria e capturas já saem dos scripts em `scripts/` e do GitHub Actions.

Na análise do `TCC-004`, o Rafael escolheu não adotar o Fastlane e escrever o porquê.

## Decisão

- **Nenhum `Gemfile`, `Fastfile` ou dependência Ruby** no repositório.
- As capturas da vitrine saem do teste de interface (`ShowcaseCaptureTests`) e do `scripts/screenshots.sh`.
- O README explica a escolha numa frase e diz quando o Fastlane entraria: no dia em que houver assinatura e distribuição, com `match` e `pilot` num job do GitHub Actions.

## Consequências

- **Positivas:**
  - um caminho só para build, teste e captura;
  - nenhuma versão de Ruby para manter no CI.
- **Negativa:** quem procura um `Fastfile` no repositório não o encontra. O README responde isso.

## Alternativas consideradas

- **Fastlane só para as capturas** (`fastlane snapshot`). Daria as capturas em vários idiomas, mas criaria um segundo caminho de captura ao lado do teste de interface.
- **Fastlane para tudo** (`scan`, `snapshot`, `gym`). O `scan` repetiria o `scripts/test.sh`, e o `gym` não teria para onde enviar.
