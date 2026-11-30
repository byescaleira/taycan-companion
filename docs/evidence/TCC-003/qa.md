# QA da fase 3 (`TCC-003`)

Roteiros da definição de pronto do [canvas](../../../spdd/prompt/TCC-003-202611301137-[Feat]-trips-chargers.md), executados em 2026-11-30.

**Ambiente:**
- simulador iPhone Duo (iOS 27.2), reservado pelo `scripts/simulator.sh`, com o visor externo aceso;
- região do simulador com vírgula decimal e relógio de 24 h. Por isso as capturas mostram "20,6" e "8:10", enquanto os testes conferem o texto em `en_US` métrico.

**Como as telas foram abertas:**
- as abas, pelo link de depuração `taycancompanion.developer.openURL`;
- a lista, a folha do carregador, os destinos e o resultado, por toque no simulador, agora liberado.

| Roteiro | Resultado | Evidência |
| --- | --- | --- |
| Trips, Taycan: "20.6 kWh/100 km", "448 km · 8 trips", "Last 30 days", gráfico com a média, "Home → Office" hoje às 8:10, "18.4 km · 21.2 kWh/100 km" | passou | [claro](trips-taycan-light.png), [escuro](trips-taycan-dark.png); `TripsModelTextTests.taycanSummaryAndFirstRow` |
| Trips, Macan: viagem sem energia com "Unavailable", "19.5 kWh/100 km", "98 km · 6 trips" | passou (lógica) | `TripsModelTextTests.macanTripWithoutEnergyIsUnavailable`; a troca de carro pede o menu do título |
| Trips vazio: "No trips in the last 30 days" | passou (lógica) | `TripsModelTests.emptyListShowsNoRows` |
| Trips carregando: placeholder lido como "Loading trips" | passou (lógica) | `TripsScreen` com `redacted`; o cenário "Slow" pede Ajustes › Demo |
| Trips erro: sem lista, "Couldn't reach your car" e "Try Again"; com lista, o rodapé "Couldn't update trips. Showing the last list." | passou (lógica) | `TripsModelTests.errorWithoutAListFailsTheScreen`, `errorWithAListKeepsItAndExplains` |
| Trips e detalhe offline: "Offline. Showing trips from 9:42 AM"; sem cache, erro na tela | passou (lógica) | `TripsModelTests.offlineShowsTheCachedListWithItsTime`, `offlineWithoutCacheFailsTheScreen`, `TripsModelTextTests.detailWithoutEnergyAndFromTheCache`, `HTTPTripRepositoryTests.offlineFallsBackToTheCache` |
| Detalhe da viagem: distância, duração, energia, consumo, bateria | passou (lógica) | `TripsModelTextTests.detailShowsEveryLine`; o toque na viagem não foi capturado |
| `en_US` em milhas: "11.4 mi · 34.1 kWh/100 mi" | passou | `TripsModelTextTests.usEnglishUsesMiles` |
| Map: carro e carregadores no mapa, DC em verde com `bolt.fill` e AC em azul com `powerplug`, "List", filtro e "Can I make it?" | passou | [captura](map-taycan-light.png) |
| Map lista: Port Vell 2,2 km "0 of 6 free", Glòries 2,3 km "4 of 6 free", Sants 2,5 km "3 of 8 free" | passou | [captura](map-list-taycan-light.png); `MapModelTextTests.rowsShowKindPowerDistanceAndSpots` |
| Filtro "Fast (DC)" e "Chargers: N of M"; filtro vazio com "All" | passou (lógica) | `MapModelTests.fastFilterShowsOnlyDCAndCounts`, `emptyFastFilterExplainsAndOffersAll` |
| Sem vagas lidas: "Unavailable" (Badalona) | passou | [captura](map-list-taycan-light.png) (última linha); `MapModelTextTests.sheetWithoutSpotsIsUnavailable` |
| Folha do carregador: "Fast (DC)", 150 kW, CCS2, "2 of 4 free · 12:49", 4,8 km, "80% in 2 min here" (Taycan a 78%) | passou | [captura](charger-sheet-light.png) |
| Folha com o Macan a 18%: 25 min, 18 min e 5 h 22 min; "Already above 80%" | passou (lógica) | `MapModelTextTests.macanSheetTimesFollowTheChargerPower`, `aboveEightyPercentSaysSo` |
| Map erro e offline: faixa "Couldn't load chargers" com "Try Again"; offline abre a lista com "The map needs a connection. Showing the list." | passou (lógica) | `MapModelTests.errorWithoutAListShowsTheBanner`, `offlineOpensTheListWithTheCacheTime`, `offlineWithoutCacheFails`; o comportamento do MapKit sem rede real não foi visto |
| "Can I make it?": os 7 destinos com a distância por estrada | passou | [captura](reach-destinations-light.png); `MapModelTests.reachOpensTheDestinations` |
| Madrid com o Taycan: "Charging stop needed", "10% on arrival · 620 km", "Zaragoza A-2 Fast · 305 km", "Arrive with 25%", "Charge to 65% · 9 min" | passou | [captura](reach-madrid-light.png); `ReachabilityEstimateTests.taycanStopsAtZaragozaForMadrid` |
| Valencia "Reachable · 17%", Montserrat com o Macan "Tight · 6%", Girona com o Macan "Charge before you leave", Lisboa "Needs more than one stop", carga 0 "Range unavailable", cache "Based on the reading from 9:42 AM" | passou (lógica) | `MapModelReachTests`, `ReachabilityEstimateTests` |
| Vehicle: linha "Can I make it?" e o rodapé "Range is the car's estimate." | passou | [captura](vehicle-reach-row-light.png); `VehicleReachLinkTests` |
| A linha da Vehicle abre o Map já na folha de destinos (`taycancompanion://map/reach`) | passou | [captura](vehicle-link-opens-reach-light.png); `DeepLinkTests`, `NavigationTests.reachOpensTheMapOnce` |
| Charging desconectada: "Find a charger" abre o Map | passou (código) | `ChargingUnpluggedView`; o toque com o Macan não foi capturado |
| As abas nunca discordam: o alcance acompanha a carga (464 km a 80%) | passou (lógica) | `MockBFFRangeTests.rangeFollowsTheSimulatedCharge` |
| Barra com Vehicle, Charging, Trips, Map, Settings | passou | todas as capturas; `NavigationTests.sectionsKeepTheTabOrder` |
| AX3: a lista e o mapa sem corte | passou | [mapa](map-taycan-ax3.png), [lista](map-list-ax3.png); o botão "Can I make it?" ocupa duas linhas, e a lista rola por baixo dele |
| AX5 e a barra sem "More" | não executável aqui | No visor externo a barra é vertical; o AX5 não foi capturado |
| Dobrável aberto e iPad: lista e mapa lado a lado, detalhe da viagem ao lado | não executável aqui | A troca de postura do iPhone Duo pede o fluxo do `app-resizability`, e não havia simulador de iPad reservado. O código usa `horizontalSizeClass` e `TaycanCompanionNavigation.open(_:in:)` |
| VoiceOver: resumo numa frase, gráfico com `accessibilityChartDescriptor`, linhas e marcadores com rótulo | passou (rótulo) | `TripsModelTextTests.voiceOverReadsTheSummaryAsOneSentence`; a leitura com o VoiceOver ligado não foi feita |
| Reduzir movimento: câmera sem animação, gráfico sem animação | não executável aqui | Código: `ChargerMapView.frame()` e `TripsChart` com `transaction` |
| "Open in Maps" | não executável aqui | Abre outro app; código em `ChargerDetail.open(_:)` |
| Catálogo nos 10 idiomas, com plural em "%lld trips" | passou | Script de conferência: nenhuma chave nova sem tradução |

## Verificação automática

- `scripts/verify.sh --full`: build iOS sem warnings, lint com 0 violações e 298 testes em 13 alvos passando.
- `scripts/ui-test.sh`: `LaunchTests.testLaunchShowsEveryTabAndOpensSettings` passou, com as cinco abas na tela. O teste antigo procurava uma aba "Home" do template, que não existe desde a fase 1, e falhava antes desta fase; o CI não roda os testes de interface.
- `bin/audit --base development`: ok.
- `scripts/lint.sh`: 0 violações.
