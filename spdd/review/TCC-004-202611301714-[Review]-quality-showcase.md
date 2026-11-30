# SPDD Review: Qualidade e vitrine (fase 4)

- **Canvas:** [`TCC-004`](../prompt/TCC-004-202611301414-[Test]-quality-showcase.md)
- **Escopo:** `development..HEAD` (6 commits na `feature/tcc-004-quality-showcase`, todos com `Canvas:`)
- **Revisor:** agente `byescaleira-workspace:spec-reviewer`, uma rodada, só leitura
- **Veredito:** **Needs Rework** (5 críticos)

## Resumo por seção

| Seção | Estado | Achados |
| --- | --- | --- |
| Requirements | desvio | 2: auditoria sem exceções nomeadas; capturas e galeria sem prova |
| Entities | ok | 0 |
| Approach | desvio | 1: o item 5 diz "problema real é corrigido, não filtrado" |
| Structure | desvio | 1: mudanças no design system fora do canvas |
| Operations | desvio | 1: `docs/screenshots/` e o fechamento pendentes |
| Norms | ok | 0 |
| Safeguards | desvio | 1: auditoria |
| Sincronia | desvio | 1 |

**O revisor conferiu:**
- o `flatControls`, que só a cena de snapshot liga;
- o `shouldRun` e o `Issue.record` em modo `required`;
- os 43 PNGs, com 8,6 MB;
- o gancho de teste só em Debug;
- a ausência de `sleep` e de `accessibilityIdentifier` novo;
- a ausência de marca Porsche;
- o `permissions: contents: read` mantido.

## Achados

| Severidade | Arquivo:linha | Achado | Próximo passo |
| --- | --- | --- | --- |
| crítica | `AccessibilityAuditTests.swift:49` | A exceção de `dynamicType` para todo `staticText` desliga a categoria em bloco, e o motivo `swiftUIText` é declarado sem uso | Corrigir o código: exceção estruturada com tipo de elemento, categoria e motivo. `spdd-prompt-update` do Safeguard com a prova AX5 |
| crítica | `AccessibilityAuditTests.swift:47` | Todo achado sem elemento é ignorado, em qualquer teste | Corrigir o código: só nos testes com o mapa atrás de uma folha ou com prévias decorativas, com o motivo por teste |
| crítica | `AccessibilityAuditTests.swift:48-49` | `.map` e `MKAttributionLabel` passam fora da lista, sem motivo | Corrigir o código: mover para a lista com motivo |
| crítica | `VehicleScreen.swift:16`, `ChargingScreen.swift:17`, `TripsScreen.swift:15` e o design system | O título em linha, `.secondary` → `.companion`, o fundo do `Chip`, o `IconRow` em AX e as seções do `AdaptiveList` entraram sem `Canvas-update` | `spdd-prompt-update` em Approach, Structure e Safeguards |
| crítica | `README.md` e `qa.md` | `docs/screenshots/` não existe, e a galeria e a linha do iPad no `qa.md` não têm prova | Baixar as capturas do job de UI (`scripts/screenshots.sh <run-id>`) |
| importante | `docs/roadmap.md`, `spdd/README.md` | A fase 4 ainda não está marcada como entregue | Fechamento |
| importante | `LaunchScenario.swift:27` | O `reset` também apaga o link de depuração, fora do canvas | `spdd-prompt-update` |
| importante | `ci.yml` (`Record snapshots`) | O `|| true` engole também uma falha de compilação | Corrigir o código: conferir que há PNG gravado |
| informativa | `ci.yml:25` | O `timeout-minutes` do job `ios` é 45 | Alinhar o canvas |
| informativa | `docs/adr/0010-*.md` | O ADR está Aceito, e o Approach diz Proposto | Alinhar a redação |

## Desvio de intenção

- **Acréscimo não autorizado:**
  - o título em linha;
  - o token `companion` em todo o app;
  - o fundo de 12% do `Chip`;
  - o `IconRow` empilhado em AX;
  - o `ForEach(sections:)` do `AdaptiveList`;
  - o `reset` apagando o link de depuração.
- **Omissão:** `docs/screenshots/`, `scripts/screenshots.sh` rodado e o fechamento.
- **Divergência:** as exceções da auditoria, mais largas que o Safeguard.

## Decisões implícitas da IA

- O título em linha.
- O fundo do chip em 12%.
- O `ForEach(sections:)` no `AdaptiveList`.
- O `reset` apagando o link de depuração.
- O `|| true` na gravação.
- O timeout de 45 min.

## Fora do escopo

Nenhuma tela, dado ou API nova. A mudança de contraste e de layout em todo o design system passou do que o canvas listava ("nos arquivos de tela que a auditoria apontar"), e é registrada no prompt-update.

## Painel da mesma rodada (2026-11-30)

O `review-panel` rodou sobre `development..0a00f1b`, nas dimensões `ui`, `code` e `security`, e deu **Aprovado**, com 0 bloqueadores.

| Achado | O que foi feito |
| --- | --- |
| Deveria, código: CHANGELOG datado sem tag | Corrigido: as entradas ficam em `Unreleased`, com a nota da tag (regra 13) |
| Deveria, spec: roadmap | Corrigido: fase 4 entregue, sem Fastlane |
| Deveria, spec: capturas ausentes | Vêm do job de UI do PR #4, por `scripts/screenshots.sh` |
| Deveria, spec: exceções amplas da auditoria | Corrigido: exceções nomeadas por elemento, categoria e motivo; sem elemento, só por teste |
| Deveria, código: modo escuro preso depois de uma falha | Corrigido: `addTeardownBlock` volta ao claro; a propriedade morta saiu |
| Detalhes corrigidos | A gravação falha sem PNG gravado. O `screenshots.sh` só aceita nomes seguros |
| Detalhes mantidos | Tempo do job alinhado no canvas. `flatControls` documentado no ADR 0010. Pacotes resolvidos no CI porque o Xcode 26 recusa o `Package.resolved` do Xcode 27 |

## Re-revisão (2026-11-30)

- **Escopo:** `0a00f1b..2597cb0`, só os críticos e o delta.
- **Veredito:** **Needs Attention**: 0 críticos de código ou de canvas, e 1 prova que depende do CI.

| Crítico | Estado |
| --- | --- |
| `dynamicType` em bloco para todo `staticText` | Resolvido: entrada nomeada com motivo e a prova AX5 no canvas |
| Achados sem elemento em qualquer teste | Resolvido: `unmapped` com motivo por teste |
| `.map` e `MKAttributionLabel` fora da lista | Resolvido |
| Sincronia das correções da auditoria | Resolvido, com `Canvas-update: prompt-update` |
| `docs/screenshots/` ausente | Pendente do job de UI do PR #4. O canvas e o `qa.md` dizem isso |

O delta não trouxe crítico novo.
