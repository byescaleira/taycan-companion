# QA da fase 2 (`TCC-002`)

Roteiros da definição de pronto do [canvas](../../../spdd/prompt/TCC-002-202611291632-[Feat]-charging-live-activity.md), executados em 2026-11-29 no simulador iPhone Duo (iOS 27.2, região com relógio de 24 h), reservado pelo `scripts/simulator.sh`.

**Sem toque no simulador.** O acesso de toque do iOS Simulator para o Claude Code continua negado. Por isso:
- os estados da aba foram montados escrevendo o `charging-state.json` da simulação no contêiner do app, o mesmo arquivo que o BFF simulado grava;
- a aba foi aberta pelo link de depuração `taycancompanion.developer.openURL`;
- o que pede toque ficou coberto por teste automático ou está marcado como não executável aqui.

| Roteiro | Resultado | Evidência |
| --- | --- | --- |
| Taycan em casa, parado: "78%", "Limit 80%", "Plugged in · Home (11 kW)", "Charges to 80% in 11 min", "Start charging" | passou | [captura](charging-taycan-idle-light.png); `ChargingModelTextTests.pluggedInHeroOffersToStart` |
| Taycan carregando: "Full in … · …", "Power 11 kW", "Energy added", "Stop charging", % só no herói | passou | [claro](charging-taycan-light.png), [escuro](charging-taycan-dark.png); `ChargingModelTextTests.chargingHeroShowsTimeToFullPowerAndEnergy` (en-US "Full in 11 min · 10:11 AM") |
| Potência sem leitura: "Unavailable" | passou (lógica) | `ChargingModelTextTests.missingPowerIsUnavailable` |
| Placeholder na primeira leitura e `ProgressView` no botão com "Slow" | passou (lógica) | Placeholder lido como "Loading the charging status"; `isSending` em `ChargingModelTests`; pede toque para ver o botão |
| Falha ao parar ou iniciar: rodapé e releitura, sem alerta | passou (lógica) | `ChargingModelTests.failedStopKeepsTheSessionAndReadsAgain`, `failedStartExplainsAndReadsAgain` |
| Tempo esgotado num comando: mensagem própria e o estado que o BFF diz | passou (lógica) | `ChargingModelTests.timedOutCommandUsesItsOwnMessageAndShowsWhatTheBFFSays`, `HTTPChargingRepositoryTests.slowCommandBeyondTheTimeoutThrowsTimeout` |
| Live Activities desligadas: a carga começa e a aba avisa | passou (lógica) | `ChargingModelTests.liveActivitiesOffShowTheNotice`; desligar nos Ajustes do sistema pede toque |
| Offline com sessão salva: comandos desabilitados e o rodapé; sem cache, erro na tela | passou (lógica) | `ChargingModelTests.offlineDisablesCommands`, `offlineWithoutCacheFailsTheScreen`, `HTTPChargingRepositoryTests.offlineReadFallsBackToTheCache`, `offlineCommandNeverUsesTheCache` |
| Estimativa sem carregador: "Unavailable" | passou (lógica) | `ChargingModelTextTests.missingChargerMakesTheEstimateUnavailable` |
| Sem programação: "Off" e o rodapé com o exemplo | passou | [captura](charging-taycan-idle-light.png); `ChargingModelScheduleTests.emptyScheduleExplainsWithAnExample` |
| No limite: "Already at the 80% limit." e 409 `at_limit` | passou | [captura](charging-taycan-completed-light.png); `ChargingSimulatorTests.carAtTheLimitCannotStart`, `BFFClientTests.atLimitConflictCarriesTheLimit` |
| Macan desconectado: "Plug in to charge" e o texto do Macan com 18% | passou | [captura](charging-macan-unplugged-light.png); `ChargingModelTests.unpluggedCarShowsThePlugInMessage`, `MockBFFChargingRoutesTests.unpluggedStartIsAConflict` |
| Erro sem leitura: "Couldn't reach your car" e "Try Again" | passou (lógica) | `ChargingModelTests.serverErrorWithoutAReadingFailsAndTryAgainRecovers` |
| Concluída: "Charged to 80% at …", "1.9 kWh added in 11 min" | passou | [captura](charging-taycan-completed-light.png); `ChargingModelTextTests.completedShowsTheResult`, `ChargingSimulatorTests.chargingStopsAtTheLimit` |
| Concluída sem energia e falha na releitura | passou (lógica) | `ChargingModelTextTests.completedWithoutEnergyIsUnavailable`, `ChargingModelTests.failedRefreshKeepsTheLastResult` |
| Interrompida ao desconectar | passou (lógica) | `ChargingSimulatorTests.unpluggingInterruptsTheCharge`, `ChargingModelTextTests.interruptedExplainsWhy` |
| Folha: 7:30 AM, 80%, "Starts at 1:53 AM · Ready by 7:30 AM", salvar, aviso "Can't reach 80% by 3:00 AM. Expected 75%.", erro, offline, "Remove schedule" | passou (lógica) | `ChargingModelScheduleTests`; abrir a folha pede toque |
| A programação começa a carga sozinha | passou | `ChargingSimulatorTests.scheduleStartsTheChargeByItself` |
| Live Activity na tela bloqueada, Dynamic Island, "Stop" pela atividade, atenuada sem atualização | não executável aqui | Pede o botão LOCK e o toque no simulador, ou o iPhone. A extensão compila e está embutida (`PlugIns/TaycanCompanionWidgets.appex`, `NSSupportsLiveActivities` = `true`); o plano é testado em `ChargingActivityPlanTests` e o caminho pelo model em `ChargingModelTests.startingStartsTheLiveActivity` e `stoppingEndsTheLiveActivity` |
| Reconciliação de atividades na abertura | passou (lógica) | `TaycanCompanionServices.reconcileActivities`; a prova com uma atividade órfã pede o aparelho |
| Vehicle: linha "Charging · full at …" que abre a Charging | passou | [captura](vehicle-charging-row-light.png); `VehicleChargingLineTests` |
| Ajustes › Demo: rede, carregador por carro, velocidade e o rodapé novo | passou | [captura](settings-demo-light.png); `DemoChargingTests` |
| Macan "Fast charger": "Charges to 80% in 18 min"; em casa: "5 hr, 22 min"; "Fast": "6 min" | passou | `ChargingModelTextTests`, `ChargingCurveTests` |
| Carga continua depois de fechar e abrir o app | passou | `ChargingSimulatorTests.stateSurvivesARelaunch`; a captura carregando foi feita depois de reabrir o app com a sessão salva |
| Releitura a cada 10 s só carregando, e para ao sair | passou (lógica) | `ChargingModelTests.pollReadsAgainWhileCharging`, `pollIdlesWhenNotCharging` |
| de-DE: hora de 24 h e "11 kW" | passou | `ChargingModelTextTests.germanUsesTwentyFourHourTime`; as capturas mostram a região do simulador ("18:03", "0,6 kWh") |
| VoiceOver: herói como uma frase e o botão à parte | passou (rótulo) | `ChargingModelTextTests.voiceOverReadsTheHeroAsOneSentence`; a leitura com o VoiceOver ligado não foi feita |
| AX3 e AX5 sem corte | passou | [AX3](charging-taycan-ax3.png), [AX5](charging-taycan-ax5.png): a tela rola e nada corta |
| Reduzir movimento | não executável aqui | Código: `contentTransition(.identity)` e a animação da barra desligada no `ChargingHero` |
| iPad em duas colunas, a folha sem perder o rascunho | não executável aqui | Sem simulador de iPad reservado nesta sessão; a tela usa `AdaptiveList` como a Vehicle |
| Link `taycancompanion://charging` | passou | `DeepLinkTests`; as capturas abrem a aba por ele |
| Catálogos nos 10 idiomas, app e extensão | passou | 200 e 8 chaves, nenhuma pendente, nenhum marcador trocado (script de conferência) |
| CI do GitHub no PR com a extensão | passou | Checks do workflow `CI` no PR da fase |

## Verificação automática

- `scripts/build.sh Debug ios`: app e extensão sem warnings.
- `scripts/test.sh`: 214 testes em 11 alvos passando (213 antes das correções da revisão, mais o teste da troca de carro com um comando no ar).
- `scripts/lint.sh`: 0 violações.
- `bin/audit --base development`: ok.
