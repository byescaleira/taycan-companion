# SPDD Analysis: Carga e Live Activity (fase 2)

## Original Requirement

Pedido do Rafael em 2026-11-29, depois do merge da fase 1 (PR #1):

> Começa a análise da fase 2

**Escopo desta fase (do [roadmap](../../docs/roadmap.md), eixo "Carga"):** iniciar e parar a carga, programar (hora de saída e limite de carga), tempo até cheio por uma curva de carga simples, e a Live Activity com a Dynamic Island. A tecnologia prevista é ActivityKit, WidgetKit (extensão no `project.yml`) e App Intents. Tamanho **M**.

Critérios de aceite do pedido original da fase 1 e da constituição:
- a carga começa e para pelo app;
- a programação tem hora de saída e limite;
- o app mostra o tempo até o limite e a hora prevista do fim;
- a Live Activity aparece na tela bloqueada e na Dynamic Island enquanto o carro carrega;
- o projeto continua saindo do `project.yml` e o CI fica verde com a extensão nova;
- zero warnings no Swift 6 estrito;
- Swift Testing na lógica nova;
- VoiceOver, Dynamic Type, Reduzir movimento e 10 idiomas na tela, na atividade e na ilha.

## Domain Concept Identification

### Existing Concepts

- **Tomada** (`PlugState` em `TaycanCompanionDomain/Vehicle/PlugState.swift`): `unplugged`, `pluggedIn` e `charging`.
  - Hoje vem fixa da fixture.
  - Passa a refletir a sessão de carga: o estado `charging` existe só enquanto houver sessão ativa.
- **Carga** (`StateOfCharge`): % inteiro de 0 a 100, baixa com 20 ou menos. Continua o mesmo tipo, agora mudando com o tempo durante a carga.
- **Ficha do carro** (`VehicleSpec`): bateria útil em kWh e as potências máximas AC e DC.
  - É o que a curva de carga precisa.
  - Taycan 4S: 97 kWh, 320 kW DC, 11 kW AC.
  - Macan 4 Electric: 95 kWh, 270 kW DC, 11 kW AC.
- **Estado do carro e repositório** (`VehicleStatus`, `VehicleReading`, `VehicleRepository`, `HTTPVehicleRepository`): a leitura da fase 1. O estado passa a sair da mesma simulação que a carga, para a aba Vehicle e a de carga nunca discordarem.
- **BFF simulado** (`MockBFF` e `MockBFFProtocol` no `TaycanCompanionMock`):
  - hoje só responde `GET`, sem estado: lê fixtures e reescreve `read_at`;
  - qualquer outro método recebe 405;
  - os cenários de rede (`NetworkScenario`, `DemoNetwork` nos Ajustes) já valem para todo pedido.
- **Seções e links** (`AppSection` com `vehicle` e `settings`, `DeepLink` no `AppShell`): ganham a carga.
- **Chips e herói da Vehicle** (`VehicleModel+Text`, `VehicleChips`, `VehicleHero`): já mostram "Plugged in" e "Charging", mas nenhuma ação leva a eles (crítica no Experience Map).
- **Design system:** `ProgressBar` (um `Gauge` linear), `Chip`, `AdaptiveList`, `EmptyStateView`, `MissingDataView`, `GuideSheet` e os tokens `concept*`.
- **Composição** (`TaycanCompanionServices`): cria o `MockBFF` e o repositório uma vez. É ali que entra o repositório da carga e o controle da Live Activity.
- **Projeto** (`project.yml`): só o app e os testes de interface, sem extensão. `Info.plist` sem `NSSupportsLiveActivities`.

### New Concepts Required

- **Sessão de carga** (`ChargingSession`), o que o BFF devolve para um carro:
  - o estado: parado, carregando, programado, concluído ou interrompido;
  - a carga no início e agora;
  - a potência atual em kW;
  - o limite;
  - quando começou e quando deve chegar ao limite;
  - a energia já entregue.
- **Limite de carga** (`ChargeLimit`): de 50% a 100%, de 5 em 5, padrão 80%. Vale para toda carga, imediata ou programada.
- **Programação** (`DepartureSchedule`):
  - a hora de saída do dia (próxima ocorrência) e se está ligada;
  - com ela, a carga começa sozinha no último momento que ainda chega ao limite.
- **Carregador** (`ChargerKind`):
  - "Home (11 kW)" em AC;
  - "Fast charger" em DC, até o máximo do carro.
  - Escolhido em Ajustes › Demo junto com a tomada, porque não há carro de verdade para conectar.
- **Curva de carga** (`ChargingCurve`), regra pura do domínio e testada:
  - dá a potência pela carga atual, pelo carregador e pela ficha;
  - dá a estimativa (`ChargingEstimate`): o tempo até o limite, a hora do fim e a carga prevista na hora de saída.
- **Repositório da carga** (`ChargingRepository`, protocolo do domínio):
  - lê a sessão;
  - começa e para a carga;
  - salva o limite e a programação.

  A implementação HTTP mora no `TaycanCompanionData`, com o mesmo cache e os mesmos erros da fase 1.
- **Simulação de carga no BFF:**
  - o `MockBFF` passa a ter estado: sessões, limite, programação e carregador por carro;
  - o estado é salvo em JSON na Application Support;
  - a carga em cada leitura é calculada pela curva a partir da hora de início, então continua certa depois de fechar e abrir o app.
  - Rotas novas, todas em `/api/v1`:
    - `GET /vehicles/{id}/charging`
    - `POST /vehicles/{id}/charging/start`
    - `POST /vehicles/{id}/charging/stop`
    - `PUT /vehicles/{id}/charging/settings`
- **Velocidade da demo** (`DemoSpeed`): "Real time" (1×) ou "Fast" (60×) em Ajustes › Demo, para a carga andar durante a entrevista.
- **Live Activity da carga** (`ChargingActivityAttributes` e o `ContentState` no domínio, atrás de `#if canImport(ActivityKit)`):
  - os atributos: o carro;
  - o estado: a carga, o limite, a potência, a hora prevista do fim e `updatedAt` em segundos Unix.

  A decisão de atualizar ou encerrar (`ChargingActivityPlan`: manter, atualizar ou encerrar) é do domínio e nunca volta para um estado mais velho.
- **Controle da atividade** (`ChargingActivityTracking`, protocolo `@MainActor`): o adaptador de ActivityKit que só executa o plano. O model é testado com um falso.
- **Parar pela atividade** (`StopChargingIntent`, um `LiveActivityIntent`): o botão "Stop" da atividade e da ilha expandida, rodando no processo do app.
- **Extensão de widget** (`TaycanCompanionWidgets`, alvo novo no `project.yml`):
  - mostra a atividade na tela bloqueada e na Dynamic Island;
  - usa o produto leve `TaycanCompanionWidgetKit`, que junta Domain e DesignSystem;
  - tem um `Localizable.xcstrings` próprio nos 10 idiomas.
- **Feature Charging** (`FeatureCharging`, model `ChargingModel`): a aba nova, com o herói da carga, as ações, a programação e os avisos.

### Key Business Rules

- **Começar a carga só com o carro conectado e abaixo do limite:**
  - desconectado, o BFF responde 409 (`not_plugged_in`) e a tela nem oferece a ação;
  - no limite, 409 (`at_limit`).
- A carga **para sozinha no limite**: a sessão vira "concluída" e a Live Activity encerra com o resultado.
- **Limite:** de 50% a 100%, de 5 em 5, padrão 80%. Fora disso o BFF responde 422.
- **Curva de carga:**
  - Valores de produto desta demo, calibrados contra os números publicados pela Porsche, e não os dados reais do carro:
    - Taycan 4S, de 10% a 80% em DC: cerca de 18 min ([porsche.com](https://www.porsche.com/canada/en/models/taycan/taycan-models/taycan-4s/));
    - AC 11 kW, de 0% a 100%: cerca de 11 h com a Performance Battery Plus ([porsche.com](https://www.porsche.com/australia/models/taycan/taycan-models/taycan-4/));
    - Macan 4 Electric, de 10% a 80% em DC: cerca de 21 min (o número da Porsche será conferido na geração).
  - **AC:** 11 kW constantes até 90%, caindo em linha até 3 kW em 100%.
  - **DC:** a potência máxima do carro até 50%, caindo em linha até 40% dela em 80% e até 10% dela em 100%.
  - Os pontos exatos ficam nos Safeguards do canvas, com teste de que de 10% a 80% em DC dá entre 16 e 20 min no Taycan.
- **Exemplos:**
  - O Taycan em casa, de 78% a 80%, leva cerca de 11 min.
  - O Macan em casa, de 18% a 80%, leva cerca de 5 h 21 min. Em "Fast" (60×), dá cerca de 5 min 21 s de relógio.
- **Programação:** com a saída às 07:30 e o limite em 80%, a carga começa na hora que ainda chega ao limite, com 15 min de folga.
  - Se nem começando agora chega, a folha avisa "Can't reach 90% by 07:30. Expected 84%." com ícone além da cor.
  - A carga programada aparece como "Ready by 07:30 · 80%".
- **Tempo até o limite:**
  - "Full in 1 h 20 min" em `Duration` formatado pela localidade;
  - abaixo de 1 min, "Less than a minute";
  - a hora do fim no formato curto da localidade ("07:12").
- **A Vehicle e a Charging leem a mesma simulação:** a carga e a tomada nunca discordam entre as abas.
- **Live Activity:**
  - começa quando a carga começa pelo app, se as Live Activities estão ligadas no sistema;
  - com o app aberto, é atualizada a cada leitura;
  - com o app suspenso, o tempo restante segue sozinho pela hora prevista (`Text(timerInterval:)`), e a atividade fica atenuada com "No update since 10:42" depois do `staleDate` de 10 min;
  - encerra no fim da carga, ao parar ou quando a sessão some na abertura seguinte. Nunca fica uma atividade de uma carga que já terminou.
- **Leitura durante a carga:** a aba Charging lê a sessão a cada 10 s enquanto está na tela e o carro carrega. Fora da tela, para.

## Strategic Approach

### Solution Direction

O BFF simulado ganha estado: cada carro tem limite, programação, carregador e uma sessão de carga. A carga em cada leitura é calculada por uma curva no domínio a partir da hora de início, salva no aparelho. Assim o mesmo número aparece na Vehicle, na aba nova Charging e na Live Activity, e continua certo depois de fechar o app.

A aba Charging mostra:
- a carga com o limite e o tempo até lá;
- "Start charging" e "Stop charging";
- a programação numa folha (hora de saída e limite, com a estimativa ao vivo);
- os avisos de carro desconectado, rede e Live Activities desligadas.

A Live Activity e a Dynamic Island espelham o herói da aba e são atualizadas pelo próprio app, sem servidor nem APNs. Em segundo plano, a contagem pela hora prevista mantém o tempo restante andando.

Os Ajustes › Demo ganham o carregador e a velocidade da demo, para mostrar uma carga inteira em poucos minutos na entrevista.

### Experience Map

Do agente `ux-designer` (2026-11-29), revisto com as decisões desta análise. As células que ele deixou "sem regra" foram preenchidas pelo padrão de Live Activities do `platform-integrations.md` ou por decisão registrada abaixo.

**Referências de mercado** (`design-principles.md` §4):
- a HIG de [Live Activities](https://developer.apple.com/design/human-interface-guidelines/live-activities): a forma compacta forma um todo só; a expandida é a compacta maior; a informação que importa muda ao longo do tempo;
- a Live Activity de Supercharging do [Tesla](https://www.macrumors.com/2025/05/28/tesla-supercharging-live-activities/): % e tempo restante na tela bloqueada, com potência, energia e alcance;
- a do [Rivian](https://driveteslacanada.ca/news/rivian-adds-ios-live-activities-to-mobile-app/): %, alcance, potência, tempo restante e o limite de carga.

A tela da demo segue a hierarquia comum aos dois (% → tempo até o limite → potência), sem copiar nenhum layout, e troca o indicador circular da ilha deles por texto e barra (regra do projeto: nunca anel).

**Jornada.**
- **Entrada:**
  - a aba Charging;
  - a linha de carga da Vehicle;
  - um toque na Live Activity ou na Dynamic Island;
  - o link `taycancompanion://charging`.
- **Objetivo:** "quero o carro no limite na hora de sair, sem ficar abrindo o app".
- **Fim:** a pessoa vê "Full in 1 h 20 min · 07:12", sai do app e acompanha pela tela bloqueada. No limite, a carga para, a atividade encerra com "Charged to 80%" e a aba mostra o resultado.

**Fluxos.**

| Fluxo | Passo | Tela | O que a pessoa faz | Saída |
| --- | --- | --- | --- | --- |
| A. Iniciar e parar | 1 | Charging | Toca "Start charging" (só com o carro conectado) | `ProgressView` no lugar do rótulo do botão; depois o estado "Charging" |
| | 2 | Charging | — | A Live Activity começa sozinha (se ligada no sistema) |
| | 3 | Charging, atividade ou ilha expandida | Toca "Stop charging" | Sem confirmação: parar se desfaz com "Start charging". Estado "Plugged in", e a atividade encerra |
| B. Programar | 1 | Charging | Toca "Schedule" | Folha com a hora de saída, o limite e a estimativa |
| | 2 | Folha | Ajusta a hora e o limite | A estimativa e o aviso "Can't reach…" mudam na hora |
| | 3 | Folha | Toca "Save" | A folha fecha; a aba mostra "Ready by 07:30 · 80%". Fechar sem salvar descarta; "Remove schedule" desfaz num toque |
| C. Demo | 1 | Ajustes › Demo | Escolhe o carregador ("Unplugged", "Home (11 kW)", "Fast charger"), a velocidade e a rede | A próxima leitura e a próxima ação usam o que foi escolhido |
| D. Atividades desligadas | 1 | Charging | Inicia a carga | A carga começa; o aviso "Live Activities are off" traz o caminho "Settings › Taycan Companion Concept" |

**Matriz de estados.**

| Tela | Conteúdo | Parcial | Vazio | Carregando | Erro | Sem permissão | Offline | Limite do Pro |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Charging, carregando | Herói com o %, a `ProgressBar` até o limite, "Full in 1 h 20 min · 07:12", potência em kW e energia entregue; "Stop charging". O % só no herói (`ux.md` §2.1) | Potência ou energia sem leitura: "Unavailable" na linha (§2.2) | não se aplica: carregando sempre tem dado | Primeira leitura: placeholder (§2.4). Ação: `ProgressView` no botão; o comando tem o mesmo limite de 10 s da leitura (Safeguard TCC-001) | "Couldn't stop charging. Try again." no rodapé, a tela fica (§2.5). Depois de um erro ou de tempo esgotado, o model relê a sessão, porque o comando pode ter valido | Atividades desligadas: aviso inline (§2.6) | "Stop" desabilitado, com "You're offline. Charging can't be changed right now." e a última leitura rotulada (§2.7) | não se aplica: não há Pro |
| Charging, conectado parado | "Start charging", o limite, a estimativa até o limite pela curva, o resumo da programação | Sem estimativa: "Unavailable" (§2.2) | Sem programação: a linha "Schedule" com o exemplo "Ready by 07:30" no rodapé (§2.3, primeiro uso) | Igual à linha acima | "Couldn't start charging. Try again." no rodapé, com a releitura (§2.5) | Igual à linha acima | "Start" desabilitado com o motivo (§2.7) | não se aplica |
| Charging, desconectado | `MissingDataView` "Plug in to charge", com a última carga lida e o caminho Ajustes › Demo › Charger | não se aplica: sem cabo não há leitura parcial | `MissingDataView` (pré-requisito, §2.3) | Placeholder (§2.4) | Igual à Vehicle: "Couldn't reach your car" com "Try Again" (TCC-001) | não se aplica | Cache rotulado, igual à Vehicle (§2.7) | não se aplica |
| Charging, concluída | "Charged to 80% at 07:12", energia e duração, "Start charging" volta se o limite subir | Sem energia: "Unavailable" | não se aplica | não se aplica: o resultado já está no app | Leitura final falhou: último % lido, com "Try Again" (§2.2) | não se aplica | Cache rotulado (§2.7) | não se aplica |
| Charging, interrompida | "Charging stopped. The car was unplugged." (o carregador foi para "Unplugged" no meio da carga); a atividade encerra | não se aplica | não se aplica | não se aplica | não se aplica | não se aplica | Cache rotulado | não se aplica |
| Folha Schedule | Hora de saída (`DatePicker` só de hora), limite de 50% a 100% de 5 em 5, a estimativa, o aviso "Can't reach 90% by 07:30. Expected 84%." com símbolo, "Save" | Estimativa sem dado: "Unavailable" | não se aplica: valores padrão (07:30, 80%) | Estimativa local, abaixo de 1 s: nada (§2.4) | "Couldn't save the schedule. Try again." inline, o rascunho fica (§2.5) | não se aplica | "Save" desabilitado com o motivo, o rascunho fica (§2.7) | não se aplica |
| Live Activity, tela bloqueada | Nome do carro, o %, a barra até o limite pelo tempo, "Full at 07:12" com o tempo restante por `Text(timerInterval:)`, "Stop". O toque abre a aba (`platform-integrations.md`, Live Activities) | "—" no lugar de um número sem leitura, nunca 0 (`platform-integrations.md`) | não se aplica: a atividade só existe com carga | não se aplica: começa já com o estado | Sem atualizar: depois do `staleDate` de 10 min, `context.isStale` atenua e troca a linha por "No update since 10:42" (`platform-integrations.md`) | Desligadas no sistema: a atividade não existe; o aviso fica na aba (§2.6) | Igual ao erro: último estado e a contagem pela hora | não se aplica |
| Dynamic Island | Compacta: `bolt.fill` na cor de sucesso e o %. Mínima: o símbolo. Expandida: o %, o tempo restante, a barra e "Stop". As três abrem a aba. `.keylineTint` com o token de sucesso | Sem %: "—" | não se aplica | não se aplica | Atenuada com `isStale`, como na tela bloqueada | Igual à tela bloqueada | Igual à tela bloqueada | não se aplica |
| Vehicle (muda) | Herói e chips como hoje; com carga, uma linha "Charging · full at 07:12" abre a aba. O % não se repete | Igual à fase 1 | não se aplica | Igual à fase 1 | Igual à fase 1 | não se aplica | Igual à fase 1 | não se aplica |
| Ajustes › Demo | Rede, carregador por carro e velocidade, com o rodapé que explica | não se aplica | não se aplica | não se aplica | não se aplica | não se aplica | não se aplica: é local | não se aplica |

**Por plataforma.**
- **iPhone:** uma coluna, a programação numa folha, a Live Activity e a Dynamic Island. Nos iPhones sem ilha, a atividade aparece só na tela bloqueada.
- **iPad:** duas colunas pelo `AdaptiveList`, a programação numa folha que não perde o rascunho ao redimensionar a janela.
  - O iPad não tem Dynamic Island, e a Live Activity da tela bloqueada não é garantida nele.
  - Por isso, a aba é a superfície da carga no iPad.

**Crítica da versão atual** (a Vehicle; a Charging é tela nova):

| Defeito | Onde | Problema |
| --- | --- | --- |
| Estado sem ação | `VehicleModel+Text.swift:80` | O chip "Charging" existe, mas nada no app começa ou para a carga |
| Beco sem saída | `VehicleHero.swift` | "Plugged in" não leva a lugar nenhum |
| Informação que falta | `VehicleHero.swift` | Carregando, não diz quando enche |

A direção responde a cada um: a aba nova tem as ações, a Vehicle ganha a linha que leva a ela, e o tempo até o limite aparece nas duas.

### Key Design Decisions

| Decisão | Escolha | Trade-off | Porta |
| --- | --- | --- | --- |
| Atualização da Live Activity | Só pelo app, sem servidor nem APNs: atualizada a cada leitura com o app aberto e, em segundo plano, a contagem pela hora prevista com `staleDate` de 10 min (ADR 0008) | Sem chave APNs, sem App ID com Push e sem servidor; o % fica parado com o app suspenso até ele voltar | pergunta |
| Onde fica a carga | Aba própria "Charging" (`bolt.car`), entre Vehicle e Settings, com o link `taycancompanion://charging` | Destino estável para a atividade, a ilha e o link; uma aba a mais. A Vehicle só ganha uma linha, sem repetir o % | veto |
| Parar sem confirmação | "Stop charging" age na hora, sem alerta | Parar se desfaz com "Start charging" e não perde nada (o `ux-designer` sugeriu confirmação; a regra de confirmação do `ux.md` §2.5 é para o que destrói dado) | veto |
| "Stop" na atividade e na ilha | Um `LiveActivityIntent` (`StopChargingIntent`) que roda no processo do app e chama o mesmo repositório | Mostra App Intents como o roadmap prevê; uma ação a mais para testar | veto |
| Extensão | Alvo `TaycanCompanionWidgets` no `project.yml`, com o produto leve `TaycanCompanionWidgetKit` (Domain e DesignSystem) e um catálogo próprio nos 10 idiomas (ADR 0008) | O CI passa a compilar dois alvos; a extensão não importa Data nem Mock | veto |
| Barra na atividade | Uma variante por tempo do `ProgressBar` no design system (`ProgressView(timerInterval:)` em estilo linear), do início até a hora prevista | É a única barra que anda sozinha numa atividade sem atualização. Anda pelo tempo, não pela carga: a curva faz o fim andar um pouco mais devagar | veto |
| Carregador e tomada da demo | Ajustes › Demo › "Charger" por carro: "Unplugged", "Home (11 kW)" e "Fast charger". O padrão segue as fixtures: Taycan em casa e Macan desconectado | Mostra a curva DC e o carro desconectado sem um carro de verdade; mais um controle que um app real não teria | veto |
| Velocidade da demo | "Real time" (padrão) e "Fast" (60×) | Uma carga inteira em minutos na entrevista; com "Fast", as horas mostradas são da demo | veto |
| Estado da simulação | Sessão, limite, programação e carregador por carro em JSON na Application Support, com a carga calculada pela curva desde a hora de início | Continua certo depois de fechar o app; um arquivo a mais, que a fase 1 não tinha | reversível |
| Curva de carga | Por trechos lineares no domínio, calibrada contra os tempos publicados pela Porsche (valores nos Safeguards) | Testável e explicável; não é a curva real do carro | reversível |
| Limite | De 50% a 100%, de 5 em 5, padrão 80% | Padrão comum dos apps de carro; fácil de mudar no Safeguard | reversível |
| Começo da carga programada | No último momento que ainda chega ao limite, com 15 min de folga | Carga pronta perto da saída; o horário exato de início depende da curva | reversível |
| Leitura durante a carga | A aba relê a sessão a cada 10 s, só com a tela visível e o carro carregando, numa `Task` cancelada ao sair | Mostra a carga andando sem gastar energia fora da tela | reversível |
| Fim da atividade | Encerra com o resultado ("Charged to 80%") e a política padrão do sistema | O resultado fica um tempo na tela bloqueada, e o sistema decide quando tirar | reversível |
| Aviso de fim por notificação | Fora desta fase (backlog) | Sem pedir permissão de notificação; a atividade já mostra o fim | reversível |

### Alternatives Considered

- **Push por APNs com um servidor pequeno:**
  - É o caminho de um app de verdade, e o Fiscal já tem o padrão.
  - Pede chave Topic Specific, App ID com Push, um servidor público e o push testado no aparelho.
  - Não cabe numa demo que nunca vai ao TestFlight. Se o Rafael quiser, vira uma fase própria depois da 1.0.
- **Seção de carga dentro da Vehicle:** a Live Activity e o link precisam de um destino estável, e as ações e a folha de programação deixariam a Vehicle longa.
- **Simular a carga só no app, sem o BFF:** perderia o contrato REST (`POST`, `PUT`, 409, 422) que esta fase mostra, e a Vehicle e a carga poderiam discordar.
- **Barra pela carga na atividade, atualizada só com o app aberto:** com o app suspenso, ficaria parada por horas, sem nada andando na tela bloqueada.
- **Indicador circular na ilha, como o Tesla e o Rivian:** proibido pela constituição (nunca anéis). O % em texto e a barra na expandida bastam.

## Risk & Gap Analysis

| Critério de aceite | Coberto pela direção? | Lacuna ou risco |
| --- | --- | --- |
| Começa e para pelo app | sim | Depois de um tempo esgotado, o comando pode ter valido: o model relê a sessão |
| Programação com hora de saída e limite | sim | O começo automático depende da curva e da hora do aparelho; testes com relógio injetado |
| Tempo até o limite e hora do fim | sim | A curva é da demo; o README e o Sobre dizem que os números são de exemplo |
| Live Activity na tela bloqueada e na ilha | parcial | Sem acesso de toque ao simulador na fase 1; a prova visual pede o acesso ou o iPhone do Rafael |
| Projeto pelo `project.yml` e CI verde com a extensão | sim | Extensão de widget com pacote local no XcodeGen e o Xcode 26.6 do runner; o primeiro PR confirma |
| Zero warnings no Swift 6 estrito | sim | ActivityKit e App Intents no Swift 6: o adaptador fica `@MainActor`, e os tipos do estado são `Sendable` e `Codable` |
| Swift Testing na lógica nova | sim | Curva, plano da atividade, simulação, repositório e model com relógio e controle falsos |
| VoiceOver, Dynamic Type, Reduzir movimento e 10 idiomas | sim | O catálogo da extensão não é levado pelo `scripts/strings.sh`; as chaves do domínio entram nos dois catálogos |

- **Riscos:**
  - **Atividade órfã:** o app é encerrado no meio da carga e deixa uma atividade de uma sessão que já acabou.
    - Na abertura, o controle compara as atividades com as sessões e encerra o que não está carregando.
    - O `staleDate` atenua o que ficou para trás.
  - **Atualização com o app suspenso:** sem servidor, o app suspenso não atualiza a atividade.
    - A contagem pela hora prevista anda sozinha.
    - `isStale` diz "No update since…".
    - Só o aparelho mostra o comportamento real em segundo plano.
  - **`LiveActivityIntent` sem o app aberto:** o sistema abre o processo do app em segundo plano para a intent.
    - A intent usa o mesmo `TaycanCompanionServices`.
    - O teste cobre a ação pelo repositório, e a prova no aparelho fica no QA.
  - **XcodeGen com extensão e pacote local:**
    - o `project.yml` ganha o alvo, a fase "Embed Foundation Extensions" e o produto `TaycanCompanionWidgetKit`;
    - a extensão usa `SWIFT_DEFAULT_ACTOR_ISOLATION` `nonisolated` e `ENABLE_DEBUG_DYLIB` `NO`, como manda o `platform-integrations.md`.
  - **API só do SDK 27** (`isDynamicIslandLimitedInWidth`): fica atrás de `#if compiler(>=6.4)`, porque o runner do GitHub ainda usa o Xcode 26.
  - **Horas da demo em "Fast":** a hora prevista não corresponde ao relógio real; o rodapé de Ajustes › Demo explica.
  - **Prova visual:** a fase 1 ficou sem toque no simulador.
    - Antes da geração, vale liberar o acesso de toque do iOS Simulator para o Claude Code ou ter o iPhone à mão.
    - Sem isso, a tela bloqueada e a ilha ficam em "não executável aqui".
- **Lacunas:**
  - A Live Activity com push é a única decisão que pede o Rafael.
  - O tempo de 10% a 80% do Macan em DC é conferido na geração e entra no Safeguard.
- **Quebra:**
  - **Pessoas:** nenhuma, porque não há versão publicada.
  - **Repositório:**
    - a ordem das abas muda (Vehicle, Charging, Settings);
    - o `Info.plist` ganha `NSSupportsLiveActivities`;
    - a API do BFF cresce só com rotas novas em `/api/v1`, e a fase 1 continua igual;
    - a fixture do Taycan deixa de ser a fonte da tomada e da carga, que passam a sair da simulação, com os mesmos valores na primeira abertura.
