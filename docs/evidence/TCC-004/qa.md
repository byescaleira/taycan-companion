# QA da fase 4 (`TCC-004`)

Roteiros da definição de pronto do [canvas](../../../spdd/prompt/TCC-004-202611301414-[Test]-quality-showcase.md), executados em 2026-11-30.

**Ambiente:**
- **Local:** só o iPhone Duo já instalado (iOS 27.1), reservado pelo `scripts/simulator.sh`.
  - O Rafael pediu para não criar simulador nem baixar runtime, por causa do peso na máquina.
  - Um iPhone 17 Pro criado no começo da fase foi apagado, e o download do iOS 26 foi interrompido.
- **CI:** `macos-26` com o Xcode 26.6 e o iPhone 17 Pro no iOS 26.5, o aparelho de referência dos snapshots, mais o iPad Pro 13" (M5) para as capturas.

## Snapshots

| Roteiro | Resultado | Evidência |
| --- | --- | --- |
| A suíte compila e pula fora do aparelho de referência, com o motivo | passou | `scripts/test.sh TaycanCompanionSnapshotTests` no Duo: 33 testes pulados com "Snapshots run on the reference simulator: iPhone 17 Pro, iOS 26.5" |
| No CI, a suíte é obrigatória (`TEST_RUNNER_TAYCANCOMPANION_SNAPSHOTS=required`) | passou | job "Lint, build and test (iOS)" do PR |
| Gravação pelo CI (`record_snapshots`) e `scripts/snapshot.sh --download` | passou | runs da `workflow_dispatch`, com 43 referências trazidas para `__Snapshots__/` |
| Vehicle, Charging, Trips, Map e Settings nos estados da definição de pronto, em claro, escuro e AX3 | passou | as 43 referências (o iPad saiu: a captura sem app o desenha em escala errada), conferidas uma a uma antes do commit |
| Vidro desenhado chapado (`flatControls`) só na cena de snapshot | passou | A primeira gravação saiu com os botões de vidro pretos. A prévia local (`TEST_RUNNER_TAYCANCOMPANION_SNAPSHOTS=preview`) isolou a causa no `glassProminent` |
| O mapa do MapKit fica fora | passou | `MapSnapshotTests` usa sempre a lista e as folhas |

## Testes de interface e auditoria

| Roteiro | Resultado | Evidência |
| --- | --- | --- |
| Cenário de teste: `reset`, `network`, `speed` e valor inválido | passou | `LaunchScenarioTests` (6 testes) |
| O Release não contém `taycancompanion.test` | passou | `strings` do binário Release: 0 ocorrências; o Debug tem as três chaves |
| O `reset` também apaga o link de depuração salvo | corrigido | Faltava, e o app abria no Map por um `taycancompanion://map` que ficou no simulador desde a fase 3 |
| Abas (`LaunchTests`) | passou | Duo e job de UI do CI |
| Troca de carro pelo título | corrigido | O título grande da Vehicle, Charging e Trips não expunha o menu de carro (nem ao VoiceOver). Agora o título fica em linha e o menu é um botão. `VehicleFlowTests` passa |
| Carga: iniciar e parar na velocidade rápida | passou | `ChargingFlowTests` |
| Mapa: lista, folha do Glòries e "Can I make it?" até Madrid | passou | `MapFlowTests` |
| Viagens: abrir "Home → Office" e voltar | passou | `TripsFlowTests` |
| Offline com e sem cache | passou | `OfflineFlowTests` (2 testes) |
| Auditoria de acessibilidade nas 5 abas e nas folhas | passou no Duo (iOS 27.1), depois de corrigir | `AccessibilityAuditTests` (8 testes). No CI (iOS 26.5) ela acusou como "contraste falhou" textos de 5,8:1 e alvos de linhas inteiras, então saiu do job de UI até o Xcode 27 chegar ao runner (backlog) |

**Achados da auditoria e o que foi feito:**

| Achado | O que foi feito |
| --- | --- |
| Chip "Fast (DC)" com 4,1:1 | **Corrigido:** o fundo do `Chip` passou de 20% para 12% (`Chip.backgroundOpacity`), com 4,6:1 ou mais. Agora coberto por `ConceptColorTests.chipTextPassesAAOnItsOwnTint` |
| Cerca de 25 textos com "contrast nearly passed" | **Corrigido:** os textos secundários e os rodapés das listas usavam o `.secondary` do sistema, por volta de 4,4:1. Passaram para o token `companion`, com 5,0:1 no claro e 6,3:1 no escuro |
| "Text clipped" em linhas com valor | **Corrigido:** o `IconRow` empilha o valor sob o título nos tamanhos de acessibilidade. Os rótulos dos temas não cortam mais em uma linha |
| "Element has no description" na Charging | **Corrigido:** o rodapé vazio do herói só existe com conteúdo. As listas não criam mais cabeçalho nem rodapé vazio |
| "Done", "Cancel", "Save" e "Can I make it?" com "contrast failed" | **Exceção nomeada:** botão de vidro do sistema; a auditoria mede o fundo atrás do vidro. Conferido nas capturas: preto sobre cápsula clara e branco sobre preto |
| "Charging stop" com "contrast failed" | **Exceção nomeada:** título de seção no token primário, 17:1. A auditoria mede a borda de vidro da folha |
| "Dynamic Type partially unsupported" em textos | **Exceção nomeada, só para `staticText`:** os textos usam estilos do sistema e crescem até AX5, conferido nas capturas `ax5-*.png`. A auditoria não lê a escala dos nós do SwiftUI. Os botões da barra também são exceção nomeada: a barra mantém o tamanho e usa o Large Content Viewer |
| Achados sem elemento | **Exceção:** vêm de pixels que a auditoria não liga a um elemento, como o mapa atrás da folha média e as prévias de tema escondidas do VoiceOver |

## Passada manual

| Roteiro | Resultado | Evidência |
| --- | --- | --- |
| AX5: textos sem corte, as cinco abas sem "More", botões tocáveis | passou | [Vehicle](ax5-vehicle.png), [Charging](ax5-charging.png), [Trips](ax5-trips.png), [Map](ax5-map.png), [Settings](ax5-settings.png). No visor externo do Duo, a barra é uma coluna com as cinco abas |
| VoiceOver: herói numa frase, gráfico com resumo de áudio, linhas com rótulo, decorativos escondidos | passou (rótulos) | A árvore de acessibilidade lida pelo XCUITest diz "Taycan 4S. Battery, 78 percent. Estimated range, 281 miles. Updated just now."; a auditoria não acusa elemento sem descrição. Não ouvido com o VoiceOver ligado: o simulador não tem VoiceOver |
| Reduzir movimento | não executável aqui | O `simctl` não liga Reduzir movimento. Coberto pelo código (`reduceMotion` no herói, no gráfico e na câmera) |
| iPad em retrato | passou | [Trips](../../screenshots/ipad-trips-light.png) e [Map](../../screenshots/ipad-map-light.png), do job de UI do CI |
| iPad em paisagem | não executável aqui | Sem simulador de iPad local, a pedido do Rafael |
| iPhone Duo aberto e meio aberto | não executável aqui | A postura do Duo pede o fluxo `app-resizability`, que não está entre as skills desta sessão |
| "Find a charger" com o Macan, linha de uma viagem | passou em parte | A linha da viagem é tocada em `TripsFlowTests`; "Find a charger" segue coberto só pelo código e pelo snapshot `chargingUnplugged` |
| "Open in Maps" | não executável aqui | Abre outro app |

## Vitrine e versão

| Roteiro | Resultado | Evidência |
| --- | --- | --- |
| Ícone: barra de carga verde com raio sobre grafite, sem texto, círculo, brasão ou carro | passou | [claro](icon-default.png), [escuro](icon-dark.png), [tingido](icon-tinteddark.png) |
| "What's New" da 1.0.0 com seis notas na ordem | passou | `ReleaseTests.firstVersionListsEveryAreaInOrder`; snapshot `settingsWhatsNew` |
| Textos novos nos 10 idiomas | passou | 4 chaves novas, nenhuma sem tradução |
| README com galeria, "How it is tested", linhas Testing e CI/CD e status | passou | `README.md` |
| CHANGELOG com `[1.0.0] - 2026-11-30` e `Unreleased` vazio | passou | `CHANGELOG.md` |
| Sem Fastlane, com o porquê | passou | [ADR 0011](../../adr/0011-no-fastlane-in-the-demo.md) e a linha CI/CD do README |

## CI do PR #4

- **Run 46480038803:** os dois jobs passaram.
  - **Lint, build and test (iOS):** inclui os 43 snapshots comparados no iPhone 17 Pro com iOS 26.5.
  - **UI tests (iOS):** os fluxos no iPhone 17 Pro, sem a auditoria, e as capturas no iPhone e no iPad Pro 13".
- **Capturas da vitrine:** as oito capturas vieram desse run, por `scripts/screenshots.sh 46480038803`, e foram conferidas uma a uma.
  - As do iPhone saem em `en_IE`, com km, °C e bar, e incluem uma no modo escuro.
  - As do iPad mostram a lista de viagens com o detalhe ao lado e a lista de carregadores com o mapa ao lado.

## Verificação automática

- `scripts/test.sh` no Duo: a suíte inteira passa, e os snapshots são pulados fora da referência.
- `scripts/lint.sh`: 0 violações em 286 arquivos.
- Os testes de interface rodaram no Duo, por arquivo, durante a fase; a rodada inteira e as capturas rodam no job de UI do CI do PR.
