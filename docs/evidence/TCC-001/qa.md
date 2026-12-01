# QA da fase 1 (`TCC-001`)

Roteiros da definição de pronto do [canvas](../../../spdd/prompt/TCC-001-202611281410-[Feat]-foundation-vehicle-status.md), executados em 2026-11-28 no simulador iPhone Duo (iOS 27.2, região com sistema métrico), reservado pelo `scripts/simulator.sh`. Nesta sessão não houve acesso de toque ao simulador; o que pede toque ficou coberto por teste automático ou está marcado como não executável aqui.

| Roteiro | Resultado | Evidência |
| --- | --- | --- |
| Taycan 4S: "78%", "452 km", barra em 0,78, chips "Locked" e "Plugged in", "Odometer" e "Cabin", "Updated just now" | passou | [claro](vehicle-taycan-light.png), [escuro](vehicle-taycan-dark.png); `VehicleModelTextTests.taycanHeroAndChips` |
| Macan 4 Electric: "Unlocked" e "Low battery" em atenção, sem chip de tomada | passou | [captura](vehicle-macan-light.png); `VehicleModelTextTests.macanShowsUnlockedAndLowBatteryWithoutAPlugChip` |
| "Charging" no lugar de "Plugged in" | passou | `VehicleModelTextTests.chargingReplacesPluggedIn` |
| "Low battery" com 20% e não com 21% | passou | `StateOfChargeTests`, `VehicleModelTextTests.lowBatteryChipFollowsTheThreshold` |
| Pneu traseiro direito "Unavailable" sem derrubar a tela | passou | [captura](vehicle-macan-light.png) (lista de pneus); `VehicleModelTextTests.aMissingTireIsUnavailable` |
| "Updated 5 min ago", "Updated 15 min ago", "Last reading 3 h ago" com "Refresh" | passou | `VehicleModelFreshnessTests` |
| Placeholder na primeira leitura lenta | não executável aqui | Pede trocar Ajustes › Demo para "Slow" pelo toque; o estado `phase == .loading` é coberto por `VehicleModelTests`, e o placeholder agora é lido como "Loading the car's status" pelo VoiceOver |
| Atualizar mantém a leitura antiga | passou | `VehicleModelTests.aFailedRefreshKeepsTheReadingAndExplainsInTheFooter` |
| Erro 500 sem cache: "Couldn't reach your car" e "Try Again" | passou (lógica) | `VehicleModelTests.serverErrorWithoutAReadingFailsTheScreen`, `tryAgainAfterAnErrorShowsTheReading`; a tela de erro não foi vista |
| Erro com leitura: rodapé "Couldn't refresh. Showing the last reading." | passou (lógica) | `VehicleModelTests.aFailedRefreshKeepsTheReadingAndExplainsInTheFooter` |
| Tempo esgotado: "This is taking too long. Try again." | passou | `HTTPVehicleRepositoryTests.slowAnswerBeyondTheTimeoutThrowsTimeout`, `VehicleModelTests.timeoutUsesItsOwnMessage` |
| Offline com cache: "Offline. Showing the reading from 10:42", também na abertura a frio | passou (lógica) | `HTTPVehicleRepositoryTests.offlineFallsBackToTheLastGoodReading`, `offlineColdStartUsesTheCachedVehiclesAndReading` (corrigido depois da revisão do canvas), `VehicleModelFreshnessTests.aCachedReadingIsOfflineWithItsTime` |
| Offline sem cache: erro na tela | passou (lógica) | `HTTPVehicleRepositoryTests.offlineWithoutCacheThrowsOffline`, `offlineColdStartWithoutCacheThrowsOffline`, `VehicleModelTests.offlineWithoutCacheFailsTheScreen` |
| Troca de carro durante a leitura nunca mostra a leitura anterior | passou | `VehicleModelTests.switchingVehiclesWhileLoadingNeverShowsTheOldReading` |
| Escolha lembrada entre aberturas; escolha inválida cai no Taycan | passou | Captura do Macan depois de reabrir com a escolha salva; `VehicleModelTests.opensOnTheSavedVehicle`, `anUnknownSavedChoiceFallsBackToTheFirstVehicle` |
| Troca pelo menu do título | não executável aqui | Pede toque no título; o menu existe (`VehicleTitleMenu`), mas no iPhone Duo o título grande não mostrou a seta do menu: conferir no iPhone |
| en-US: "281 mi", "70°F", psi; de-DE: "452 km", "21 °C", bar | passou | `VehicleModelTextTests.usLocaleUsesMilesFahrenheitAndPSI`, `metricLocaleUsesKilometresCelsiusAndBar`; as capturas mostram a região do simulador ("12.480 km", "21°C") |
| VoiceOver: herói como uma frase | passou (rótulo) | `VehicleModelTextTests.voiceOverReadsTheHeroAsOneSentence` (en-US: "… Estimated range, 281 miles. Updated just now."); a leitura com o VoiceOver ligado não foi feita |
| Tamanho de texto grande sem corte | passou | [AX3](vehicle-taycan-ax3.png), [AX5](vehicle-taycan-ax5.png) (a tela rola, nada corta) |
| Reduzir movimento | não executável aqui | Código: `VehicleHero.fill` sem animação e `contentTransition(.identity)` com Reduzir movimento |
| Ajustes › Demo › Network com o rodapé | passou | [captura](settings-light.png); `DemoSectionTests` |
| Sobre com o aviso de marca | não executável aqui | Pede toque em "About Taycan Companion Concept"; os textos estão em `AboutSections.swift` |
| Clone sem `Assets/Porsche/`: gerar e compilar com a fonte do sistema | passou | `scripts/verify.sh --full` local; o runner do GitHub gera e compila do zero; `ConceptFontTests.fallsBackToTheSystemFontWithoutPorscheNext` |
| Nenhum asset da Porsche no git | passou | `git ls-files \| grep -i -E '\.(otf\|ttf\|woff2?)$\|porsche.*\.(svg\|png\|pdf)$'` sem resultado |
| CI do GitHub no PR | ver o PR | Checks do workflow `CI` no PR da fase |
| Catálogo com as chaves novas `translated` nos 10 idiomas | passou | 148 chaves, 0 pendentes (script de conferência e `xcrun xcstringstool print`) |

## Verificação automática

- `scripts/verify.sh --full`: lint 0 violações em 169 arquivos, build iOS sem warnings, 100 testes em 10 alvos passando depois das correções da revisão, auditoria do pacote pulada (sem `TaycanCompanionAudit`).
- `bin/audit --base development`: ok, 85 arquivos Swift.
