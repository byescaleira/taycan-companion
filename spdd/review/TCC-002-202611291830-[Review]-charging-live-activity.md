# SPDD Review: Carga e Live Activity (fase 2)

- **Canvas:** [`TCC-002`](../prompt/TCC-002-202611291632-[Feat]-charging-live-activity.md)
- **Escopo:** `dbdd76a..a4bd04e` (5 commits na `feature/tcc-002-charging`)
- **Revisor:** agente `byescaleira-workspace:spec-reviewer`, uma rodada, só leitura
- **Veredito:** **Needs Rework** (2 críticos)

## Resumo por seção

| Seção | Estado | Achados |
| --- | --- | --- |
| Requirements | desvio | 2 |
| Entities | desvio | 2 |
| Approach | desvio | 2 |
| Structure | desvio | 1 |
| Operations | desvio | 1 |
| Norms | ok | 0 |
| Safeguards | desvio | 1 |
| Sincronia | desvio | 1 |

Sem comentários, `@unchecked`, `DispatchQueue`, `Timer`, `Task.detached` ou chave APNs no código novo. `pushType: nil`, a curva AC e DC, a folga de 15 min, o `staleDate` de 10 min e a ordem das abas batem com o canvas.

## Achados

| Severidade | Arquivo:linha | Achado | Próximo passo |
| --- | --- | --- | --- |
| crítica | `TaycanCompanion/TaycanCompanionWidgets/ChargingActivityViews.swift:82-90` | A atividade mostrava "Charged to N%" em toda fase que não era `charging`, inclusive depois do Stop, e o canvas pede "Charging stopped" | Corrigir o código |
| crítica | canvas (Entities, Approach, Structure, Operations 6, 8 e 9) | O canvas não descreve o código entregue, e o `spdd-sync` do `TCC-001` previsto na Operação 11 está pendente | `spdd-sync` no `TCC-002` e no `TCC-001`, com o plano aprovado pelo Rafael |
| importante | `ChargingActivityPlan.swift:6-9` | `next(current:reading:)` sem o `now:` do canvas; `scheduled` também encerra a atividade | `spdd-sync` |
| importante | `TaycanCompanionServices.swift:70-80` | A reconciliação contava uma sessão do cache offline como "carregando" | Corrigir o código |
| importante | `ChargingSession.swift:3`, `ChargingReading` | Entities pede `Codable`; os DTOs cumprem esse papel | `spdd-sync` |
| importante | `docs/evidence/TCC-002/qa.md` | Sem prova visual da Live Activity, da Dynamic Island, do Stop, do estado atenuado, do Reduzir movimento, do VoiceOver ligado e do iPad | Aparelho ou acesso de toque ao simulador |
| importante | `spdd/README.md` | `TCC-002` "em andamento" até o merge | Fechamento |
| informativa | `ChargingModel.swift:16` | `scheduleWindow` de 10 min vem da Approach | Nenhum |

## Desvio de intenção

- **Acréscimo não autorizado:** `ChargingCommands.stop` lança `.unexpected` sem registro; `Date.roundedUpToMinute` no domínio; `DemoVehicle` nos Ajustes.
- **Omissão:** "Charging stopped" na atividade (corrigido); a prova visual da atividade.
- **Divergência:**
  - o `StopChargingIntent` fica em `TaycanCompanion/Shared` (compilado no app e na extensão), não no domínio;
  - o `ContentState` se chama `ChargingActivitySnapshot`;
  - `ChargingSession.charger` é opcional;
  - o desconectado usa `ContentUnavailableView`, porque o template não tem `MissingDataView`;
  - o simulador recebe `save(limitPercent:departure:)`;
  - o `BFFClient` foi extraído do `HTTPVehicleRepository`;
  - `DemoCharger`, `DemoSpeed` e `SettingsModel+Demo`.
- **`isDynamicIslandLimitedInWidth`:** não foi usado, porque a forma compacta já mostra só o símbolo e o %, que é o que o canvas pede para a largura limitada. Vira `spdd-prompt-update`, que tira a menção.

## Decisões implícitas da IA

- O fim da atividade usa `.default` em todos os casos.
- Fora de `charging`, a barra da atividade volta a ser por valor, a potência vira "—" e o Stop some.
- `Activity.request` só roda sem atividade do mesmo carro e com as atividades ligadas.
- A atividade atenuada usa `.opacityStrong`.

## Fora do escopo

Nada do que o canvas exclui foi feito: sem APNs, notificação, widget de tela inicial nem dependência nova.

## Correções (2026-11-29)

Painel da mesma rodada:
- **Código:** Reprovado (1 bloqueador).
- **Interface:** 1 deveria, 3 detalhes.
- **Segurança:** 1 deveria, 1 detalhe.

| Achado | O que foi feito |
| --- | --- |
| Crítico, "Charging stopped" | Corrigido: a atividade mostra "Charged to N%" só em `completed` e "Charging stopped" em parada ou interrompida; a chave entrou no catálogo da extensão nos 10 idiomas |
| Reconciliação com o cache offline | Corrigido: só uma leitura nova (`isFromCache` falso) mantém a atividade; a próxima leitura da aba a recria se o carro ainda carregar |
| Código, bloqueador: `isSending` preso ao trocar de carro com um comando no ar | Corrigido: `defer { isSending = false }` no comando e `select(_:)` zera a flag; teste `ChargingModelSwitchTests.switchingCarsDuringACommandNeverLocksTheButtons` |
| Segurança, deveria: Stop pela tela bloqueada sem desbloquear | Corrigido: `StopChargingIntent.authenticationPolicy = .requiresAuthentication` |
| Interface, deveria: tela bloqueada lado a lado em tamanhos de acessibilidade | Corrigido: o topo e o rodapé empilham com `dynamicTypeSize.isAccessibilitySize` |
| Interface, detalhe: botão lido como "Stop" | Corrigido: lido como "Stop charging" |
| Detalhes restantes: `try? Activity.request` sem sinal, corpo do mock sem limite, `stop.fill` no widget, ramo tvOS do `ProgressBar` | Mantidos; registrados aqui |
| Sincronia (`TCC-002` e `TCC-001`) e `isDynamicIslandLimitedInWidth` | Plano aprovado pelo Rafael em 2026-11-30 e aplicado: `spdd-sync` do `TCC-002` (Entities, Approach do Stop e da reconciliação, Structure, Operations 4, 6 a 9, Norms e o valor do Macan nos Safeguards), `spdd-prompt-update` da ilha e do desbloqueio do Stop em Requirements, e `spdd-sync` do `TCC-001` (`BFFClient`, `chargingEndsAt`, cache da carga) |
| Prova visual da atividade | Pede o acesso de toque ao iPhone Duo no painel do simulador ou o iPhone |

Re-revisão: a dimensão `code` volta sobre o delta das correções; a `spec` volta depois da sincronia do canvas.

## Re-revisão (2026-11-30)

- **Escopo:** `a4bd04e..6071b60`, só os dois críticos e o delta.
- **Veredito:** **Ready to Merge** (0 críticos).
- **Crítico 1, "Charging stopped":** resolvido no `ChargingRemainingText`; a chave está nos 10 idiomas do catálogo da extensão.
- **Crítico 2, sincronia:** resolvido. Os nomes, as assinaturas e os arquivos do canvas `TCC-002` sincronizado existem no código, e o `TCC-001` registra o `BFFClient`, o `chargingEndsAt` e o cache da carga.
- **Delta:** sem acréscimo, omissão, divergência ou decisão implícita nova. A re-revisão de código (`a4bd04e..d61ae50`) já tinha aprovado as correções.
