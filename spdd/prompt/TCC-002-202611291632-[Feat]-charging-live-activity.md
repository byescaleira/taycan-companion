# Carga e Live Activity (fase 2)

## Requirements

Quem dirige um Taycan ou um Macan Electric quer o carro no limite de carga na hora de sair, sem ficar abrindo o app. Quem avalia o Rafael quer ver estado que muda com o tempo, um contrato REST com comandos, concorrência estrita, App Intents, ActivityKit e WidgetKit funcionando juntos. Esta fase entrega:
- a aba Charging, para iniciar e parar a carga, ver o tempo até o limite e programar a hora de saída e o limite;
- a Live Activity da carga na tela bloqueada e na Dynamic Island, atualizada pelo próprio app (ADR 0008);
- a simulação da carga no BFF dentro do app, para a Vehicle, a Charging e a atividade mostrarem sempre o mesmo número.

Fica de fora desta fase:
- push por APNs e qualquer servidor;
- notificação de fim de carga;
- widgets na tela de início e controles da Central de Controle;
- viagens, carregadores e mapa;
- climatização, trancar e destrancar;
- testes de snapshot e de interface;
- Mac e visionOS.

Salvo dito o contrário, os exemplos usam a localidade `en_US`, o cenário de rede "Normal", a velocidade "Real time", o limite de 80% e o relógio às 10:00 AM. Cada linha termina com a célula da matriz de estados da análise que ela cobre, quando cobre uma.

Definição de pronto:

- **Charging, carregando: conteúdo.**
  - **Given** o Taycan 4S com 78%, o carregador "Home (11 kW)" e o limite em 80%
  - **When** a pessoa toca "Start charging" na aba "Charging"
  - **Then** o herói mostra:
    - "78%", com o `ProgressBar` em 0,78;
    - "Limit 80%";
    - "Full in 11 min · 10:11 AM";
    - as linhas "Power" com "11 kW" e "Energy added" com "0.0 kWh";
    - o botão "Stop charging".
  - O % aparece uma vez, só no herói.
- **Charging, carregando: parcial.**
  - **Given** uma sessão em carga cuja resposta não traz `power_kw`
  - **When** a aba mostra a sessão
  - **Then** a linha "Power" mostra "Unavailable", e o herói, o tempo até o limite e "Stop charging" continuam.
- **Charging, carregando, parado e desconectado: carregando.**
  - **Given** o cenário "Slow" (3 s) e nenhuma leitura salva
  - **When** a aba abre
  - **Then** a forma do herói e das linhas aparece como placeholder (`redacted(reason: .placeholder)`), lida pelo VoiceOver como "Loading the charging status", até a resposta.
  - **Given** uma leitura na tela e o cenário "Slow" **When** a pessoa toca "Start charging" ou "Stop charging" **Then**:
    - o rótulo do botão vira um `ProgressView` sem valor e o botão fica desabilitado até a resposta;
    - a leitura antiga continua visível.
- **Charging, carregando: erro.**
  - **Given** o Taycan carregando e o cenário "Server error"
  - **When** a pessoa toca "Stop charging"
  - **Then** a sessão continua na tela, o rodapé do herói diz "Couldn't stop charging. Try again." e o model relê a sessão, sem alerta.
  - **Given** uma resposta que passa de 10 s a um comando **When** ele falha **Then**:
    - a mensagem é "This is taking too long. Try again.";
    - o model relê a sessão e mostra o que o BFF diz, carregando ou parado.
- **Charging, carregando e parado: sem permissão.**
  - **Given** as Live Activities desligadas para o app nos Ajustes do sistema (`ActivityAuthorizationInfo().areActivitiesEnabled` falso)
  - **When** a pessoa inicia a carga
  - **Then** a carga começa, nenhuma atividade é pedida e a aba mostra "Live Activities are off. Turn them on in Settings › Taycan Companion Concept to follow the charge from the Lock Screen."
- **Charging carregando, parado, desconectado, concluída e interrompida: offline.**
  - **Given** o cenário "Offline" e uma sessão do Taycan salva às 10:42 AM
  - **When** a aba abre
  - **Then**:
    - a sessão salva aparece com "Offline. Showing the reading from 10:42 AM";
    - "Start charging" e "Stop charging" ficam desabilitados com o rodapé "You're offline. Charging can't be changed right now.";
    - nenhum alerta abre.
  - Sem sessão salva, a tela mostra "Couldn't reach your car" com "Try Again".
- **Charging, parado: conteúdo.**
  - **Given** o Taycan com 78%, o carregador "Home (11 kW)", o limite em 80% e sem carga
  - **When** a aba abre
  - **Then** o herói mostra:
    - "78%";
    - "Limit 80%";
    - "Plugged in · Home (11 kW)";
    - "Charges to 80% in 11 min";
    - o botão "Start charging";
    - abaixo, a linha "Schedule" com o resumo da programação.
- **Charging parado e folha Schedule: parcial.**
  - **Given** uma sessão cuja resposta não traz `charger`
  - **When** a aba ou a folha calcula a estimativa
  - **Then** a estimativa mostra "Unavailable" e o resto da tela continua.
- **Charging, parado: vazio.**
  - **Given** nenhuma programação salva
  - **When** a aba abre
  - **Then** a linha "Schedule" diz "Off" e o rodapé explica "Set a departure time and the car is ready when you leave. For example, ready by 7:30 AM."
- **Charging, parado: erro.**
  - **Given** o cenário "Server error"
  - **When** a pessoa toca "Start charging"
  - **Then** o rodapé do herói diz "Couldn't start charging. Try again.", a tela fica e o model relê a sessão.
  - **Given** o Taycan já em 80% com o limite em 80% **Then** "Start charging" fica desabilitado com "Already at the 80% limit." Um `start` que chegue ao BFF mesmo assim recebe 409 `at_limit`, mostrado com o mesmo texto.
- **Charging, desconectado: conteúdo e vazio.**
  - **Given** o Macan 4 Electric com 18% e o carregador "Unplugged"
  - **When** a aba abre
  - **Then** a tela mostra o `ContentUnavailableView` "Plug in to charge", com o texto "The Macan 4 Electric is at 18%. Plug it in, or choose a charger in Settings › Demo.", e nenhum botão de carga.
  - Um `start` desconectado recebe 409 `not_plugged_in`.
- **Charging, desconectado: erro.**
  - **Given** o cenário "Server error" e nenhuma leitura salva
  - **When** a aba abre
  - **Then** a tela mostra "Couldn't reach your car" com "Try Again", como a Vehicle; "Try Again" com a rede de volta a "Normal" mostra a sessão.
- **Charging, concluída: conteúdo.**
  - **Given** o Taycan carregando de 78% a 80%
  - **When** a carga chega ao limite
  - **Then**:
    - a sessão passa a "completed";
    - o herói mostra "Charged to 80% at 10:11 AM" e "1.9 kWh added in 11 min";
    - "Start charging" só volta se o limite subir.
- **Charging, concluída: parcial.** **Given** uma sessão concluída sem `energy_added_kwh` **When** a aba mostra o resultado **Then** a linha "Energy added" mostra "Unavailable".
- **Charging, concluída: erro.**
  - **Given** uma sessão concluída na tela e o cenário "Server error"
  - **When** a aba relê
  - **Then** o último resultado continua com o rodapé "Couldn't refresh. Showing the last reading."
- **Charging, interrompida: conteúdo.**
  - **Given** o Taycan carregando
  - **When** Ajustes › Demo › "Taycan 4S charger" muda para "Unplugged"
  - **Then**:
    - a leitura seguinte mostra "Charging stopped. The car was unplugged.";
    - a tomada fica `unplugged`;
    - a Live Activity encerra.
- **Folha Schedule: conteúdo.**
  - **Given** o Macan com 18%, o carregador "Home (11 kW)", às 10:00 PM e sem programação
  - **When** a pessoa toca "Schedule"
  - **Then** a folha mostra:
    - "Departure" em 7:30 AM (`DatePicker` só de hora);
    - "Charge limit" em 80%, com um `Stepper` de 50% a 100% de 5 em 5;
    - a estimativa "Starts at 1:53 AM · Ready by 7:30 AM";
    - "Save".
  - Ao salvar, a linha "Schedule" da aba diz "Ready by 7:30 AM · 80%", e a sessão fica "scheduled".
- **Folha Schedule: conteúdo, com aviso.**
  - **Given** o Macan com 18% em casa, às 10:00 PM, a saída às 3:00 AM e o limite em 80%
  - **When** a folha calcula
  - **Then** aparece "Can't reach 80% by 3:00 AM. Expected 75%." com o símbolo `exclamationmark.triangle` na cor de atenção, e "Save" continua habilitado.
- **Folha Schedule: carregando.** **Given** a folha aberta **When** a pessoa muda a hora ou o limite **Then** a estimativa muda na hora, sem indicador nem placeholder, porque é calculada no aparelho.
- **Folha Schedule: erro.**
  - **Given** o cenário "Server error"
  - **When** a pessoa toca "Save"
  - **Then** a folha continua aberta com a hora e o limite escolhidos e mostra "Couldn't save the schedule. Try again." acima de "Save".
- **Folha Schedule: offline.** **Given** o cenário "Offline" **When** a folha abre **Then** "Save" fica desabilitado com "You're offline. The schedule can't be saved right now." e o rascunho fica até a folha fechar.
- **Given** uma programação salva **When** a pessoa toca "Remove schedule" na folha **Then** a programação sai num toque, sem confirmação, e a linha volta a "Off".
- **Given** a programação "Ready by 7:30 AM · 80%" do Macan em casa **When** o relógio passa de 1:53 AM **Then** a sessão passa a "charging" sozinha, sem o app aberto, e a primeira leitura depois disso mostra a carga andando.
- **Live Activity, tela bloqueada: conteúdo.**
  - **Given** as Live Activities ligadas
  - **When** a carga do Taycan começa pelo app
  - **Then** uma atividade aparece com:
    - "Taycan 4S" e "78%";
    - a barra do `ProgressBar` por tempo, das 10:00 às 10:11 AM;
    - "Full at 10:11 AM";
    - o tempo restante por `Text(timerInterval:)`;
    - o botão "Stop".
  - Tocar na atividade abre a aba "Charging".
- **Live Activity e Dynamic Island: parcial.** **Given** uma atualização sem a potência **When** a atividade mostra a potência **Then** aparece "—", nunca "0 kW".
- **Live Activity e Dynamic Island: erro e offline.**
  - **Given** a atividade sem atualização por 10 min (o app suspenso, o cenário "Offline" ou o "Server error")
  - **When** passa o `staleDate`
  - **Then**:
    - a atividade e a ilha ficam atenuadas (`context.isStale`);
    - a linha de baixo vira "No update since 10:42 AM";
    - o tempo restante continua contando pela hora prevista.
- **Live Activity e Dynamic Island: sem permissão.** **Given** as Live Activities desligadas **When** a carga começa **Then** nenhuma atividade existe, nem na tela bloqueada nem na ilha, e o aviso fica só na aba.
- **Dynamic Island: conteúdo.**
  - **Given** a atividade do Taycan num iPhone com Dynamic Island **When** a ilha aparece **Then**:
    - a forma compacta mostra `bolt.fill` na cor `conceptSuccess` e "78%";
    - a mínima mostra `bolt.fill`;
    - a expandida mostra "78%", o tempo restante, a barra por tempo e "Stop";
    - o `keylineTint` é `conceptSuccess`;
    - qualquer toque abre a aba "Charging".
  - A compacta já mostra só o símbolo e o %, então a largura limitada não pede outra forma.
- **Given** a atividade na tela bloqueada **When** a pessoa toca "Stop" na atividade ou na ilha expandida **Then** o iPhone pede o desbloqueio, o `StopChargingIntent` roda no processo do app, para a carga pelo mesmo repositório, e a atividade encerra com "Charging stopped".
- **Given** a carga chega ao limite com o app aberto **When** a leitura mostra "completed" **Then** a atividade é atualizada para "Charged to 80%" e encerra com a política padrão do sistema.
- **Given** uma atividade cuja sessão não está mais carregando (o app foi encerrado no meio da carga) **When** o app abre **Then** a atividade é encerrada na reconciliação da abertura, e nunca fica uma atividade de carga que já terminou.
- **Given** uma atividade com `updatedAt` 10:05 **When** chega uma leitura com `updatedAt` 10:04 **Then** o `ChargingActivityPlan` mantém a atividade, e ela nunca volta a um estado mais velho.
- **Vehicle: conteúdo.**
  - **Given** o Taycan carregando com fim previsto às 10:11 AM **When** a aba "Vehicle" mostra o carro **Then**:
    - aparece a linha "Charging · full at 10:11 AM", e tocar nela abre a aba "Charging" (`taycancompanion://charging`);
    - o % não se repete fora do herói.
  - Sem carga, a linha não aparece.
- **Vehicle: parcial, carregando, erro e offline.** **Given** os estados da fase 1 **When** a aba "Vehicle" mostra o carro **Then** as linhas de Requirements do `TCC-001` continuam valendo sem mudança, agora com a carga e a tomada vindas da simulação.
- **Ajustes › Demo: conteúdo.**
  - **Given** Ajustes › "Demo" **When** a seção abre **Then** ela mostra:
    - "Network";
    - "Taycan 4S charger" em "Home (11 kW)";
    - "Macan 4 Electric charger" em "Unplugged" (opções "Unplugged", "Home (11 kW)" e "Fast charger");
    - "Speed" em "Real time" (opções "Real time" e "Fast");
    - o rodapé "Simulates the car's connection, the charger and time. Fast charges 60 times faster so you can watch a whole session. No data leaves this device."
- **Given** o Macan com 18%, o carregador "Fast charger" e o limite em 80% **When** a aba "Charging" mostra a estimativa **Then** aparece "Charges to 80% in 18 min" e, carregando, "Power" com "270 kW".
- **Given** o Macan com 18% em casa e "Speed" em "Fast" **When** a carga começa **Then** o herói diz "Full in 6 min" (5 h 22 min dividido por 60, arredondado para cima), e a hora prevista e a da atividade seguem o relógio real.
- **Given** o Macan com 18% em casa e o limite em 80%, em "Real time" **When** a aba mostra a estimativa **Then** aparece "Charges to 80% in 5 hr, 22 min".
- **Given** a carga do Taycan iniciada às 10:00 AM **When** o app é encerrado e aberto às 10:06 AM **Then** a sessão continua "charging" com a carga calculada pela curva (79%, com a carga arredondada para baixo ao inteiro), sem reiniciar.
- **Given** a aba "Charging" visível e o carro carregando **When** passam 10 s **Then** o model relê a sessão; **Given** a pessoa sai da aba ou o app vai para o fundo **Then** a releitura para.
- **Given** a localidade `de_DE` **When** o herói mostra a carga do Taycan **Then** a hora aparece "10:11" e a potência "11 kW".
- **Given** o VoiceOver ligado **When** o foco chega ao herói da carga **Then**:
  - ele é um elemento só, lido "Taycan 4S. Charging, 78 percent. Limit 80 percent. Full in 11 minutes, at 10:11 AM.";
  - "Stop charging" é um elemento à parte;
  - na atividade, o VoiceOver lê o nome do carro, o %, o tempo restante e "Stop".
- **Given** o tamanho de texto AX5 **When** a aba "Charging" e a folha abrem **Then** o herói, as linhas e os botões quebram em linhas sem cortar nem sobrepor texto, e a tela rola.
- **Given** Reduzir movimento ligado **When** a carga anda **Then** a barra muda sem preencher animada e os números trocam sem `numericText`.
- **Given** o iPad **When** a aba "Charging" abre **Then**:
  - o herói e as linhas ficam em duas colunas pelo `AdaptiveList`;
  - redimensionar a janela com a folha aberta não perde o rascunho;
  - não há Live Activity nem Dynamic Island, e a aba é a única superfície da carga.
- **Given** o link `taycancompanion://charging` **When** o app o recebe **Then** a aba "Charging" abre.
- **Given** os catálogos do app e da extensão **When** a fase fecha **Then** toda chave nova está `translated` nos 10 idiomas, nos dois catálogos.
- **Given** um PR para a `development` **When** o workflow `CI` roda **Then** lint, generate, build iOS (app e extensão), testes e auditoria passam.

## Entities

```mermaid
classDiagram
  class ChargingSession {
    VehicleID vehicleID
    ChargingPhase phase
    StateOfCharge charge
    ChargeLimit limit
    ChargerKind? charger
    Double? powerKW
    Double? energyAddedKWh
    Date? startedAt
    Date? endsAt
    Date readAt
  }
  class ChargingPhase {
    <<enumeration>>
    idle
    scheduled
    charging
    completed
    interrupted
  }
  class ChargeLimit {
    Int percent
    50 to 100, step 5, default 80
  }
  class ChargerKind {
    <<enumeration>>
    unplugged
    homeAC
    fastDC
  }
  class DepartureSchedule {
    Int hour
    Int minute
    Bool isEnabled
  }
  class ChargingSettings {
    ChargeLimit limit
    DepartureSchedule? departure
  }
  class ChargingCurve {
    power(percent, charger, spec) Double
    duration(from, to, charger, spec, speed) Duration
  }
  class ChargingEstimate {
    Duration timeToLimit
    Date endsAt
    Date? startsAt
    Int? expectedPercentAtDeparture
  }
  class ChargingReading {
    ChargingSession session
    ChargingSettings settings
    Bool isFromCache
  }
  class ChargingRepository {
    <<protocol>>
    charging(VehicleID) ChargingReading
    start(VehicleID) ChargingReading
    stop(VehicleID) ChargingReading
    save(ChargingSettings, VehicleID) ChargingReading
  }
  class ChargingActivityAttributes {
    VehicleID vehicleID
    String displayName
  }
  class ChargingActivitySnapshot {
    Int percent
    Int limitPercent
    Double? powerKW
    Double startedAt
    Double endsAt
    Double updatedAt
    ChargingPhase phase
  }
  class ChargingActivityPlan {
    <<enumeration>>
    keep
    start
    update
    end
  }
  class VehicleStatus {
    Date? chargingEndsAt
  }
  ChargingReading --> ChargingSession
  ChargingReading --> ChargingSettings
  ChargingSession --> ChargingPhase
  ChargingSession --> ChargeLimit
  ChargingSession --> ChargerKind
  ChargingSettings --> DepartureSchedule
  ChargingRepository ..> ChargingReading
  ChargingActivityAttributes --> ChargingActivitySnapshot
  ChargingActivityPlan ..> ChargingActivitySnapshot
  ChargingCurve ..> ChargingEstimate
```

- Todas as entidades novas são `struct` ou `enum` `Sendable` e `Hashable` no `TaycanCompanionDomain`, em `Charging/`.
  - São `Codable` só as que viajam ou ficam salvas como estão: `ChargingPhase`, `ChargerKind`, `ChargeLimit`, `DepartureSchedule`, `ChargingSettings`, `ChargingSpeed` e `ChargingActivitySnapshot`.
  - `ChargingSession` e `ChargingReading` não são `Codable`: os DTOs do `TaycanCompanionData` fazem esse papel no fio e no cache.
- `ChargingSession.charger` é opcional: `nil` quando o BFF manda um carregador desconhecido.
- `ChargeLimit` recorta para 50 a 100 e arredonda para o múltiplo de 5 mais próximo.
- `DepartureSchedule` guarda só a hora do dia; a próxima ocorrência é calculada com o relógio e o calendário injetados.
- `ChargingCurve` e `ChargingEstimate` são funções puras.
- `ChargingActivitySnapshot` é o `ContentState` (`typealias`) do `ChargingActivityAttributes`:
  - fica fora do `#if`, para o plano ser testado em qualquer plataforma;
  - guarda as datas em segundos Unix (`Double`), convertidas só na exibição (`startDate`, `endDate`, `updateDate`).
- Só o `ChargingActivityAttributes` fica atrás de `#if canImport(ActivityKit)`.
- `Date.roundedUpToMinute(calendar:)` arredonda a hora prevista para cima ao minuto, a mesma regra da duração, no app e na extensão.
- `VehicleStatus` ganha `chargingEndsAt` opcional, que é aditivo: a fixture e o DTO da fase 1 continuam válidos sem o campo.
- `TaycanCompanionError` ganha:
  - `notPluggedIn`, para o 409 `not_plugged_in`, com "Plug in the car to start charging.";
  - `atLimit(Int)`, para o 409 `at_limit`, com "Already at the 80% limit.";
  - `invalidLimit`, para o 422, com "Choose a limit between 50% and 100%.".
- Nada muda no que a fase 1 salvou: o cache ganha arquivos novos e não altera os antigos.

## Approach

1. **Estratégia da solução:** a carga nasce no domínio como regra pura (curva, estimativa, programação e plano da atividade). O BFF simulado ganha estado salvo e calcula a carga pela curva a partir da hora de início, de modo que a Vehicle, a Charging e a atividade leem a mesma verdade. O `TaycanCompanionData` ganha o repositório da carga sobre um cliente HTTP comum, que sai do `HTTPVehicleRepository`. A `FeatureCharging` mostra a aba e conduz a Live Activity por um controle `@MainActor` testável. A extensão `TaycanCompanionWidgets` desenha a atividade e a Dynamic Island. O `AppShell`, a Vehicle e os Ajustes ligam o resto.
2. **Decisões:**
   - **Live Activity só pelo app, sem servidor nem APNs** (escolha do Rafael na análise):
     - atualizada a cada leitura com o app aberto;
     - em segundo plano, o tempo restante anda por `Text(timerInterval:)` e pela barra por tempo, com `staleDate` de 10 min;
     - descartado o push por APNs, que pede chave Topic Specific, App ID com Push e servidor público.

     ADR: [`docs/adr/0008-local-live-activity-without-push.md`](../../docs/adr/0008-local-live-activity-without-push.md).
   - **Extensão de widget gerada pelo XcodeGen:**
     - alvo `TaycanCompanionWidgets` (`app-extension`) com o produto `TaycanCompanionWidgetKit` (Domain e DesignSystem), que já existe no `Package.swift`;
     - `SWIFT_DEFAULT_ACTOR_ISOLATION` `nonisolated`, `ENABLE_DEBUG_DYLIB` `NO`, embutida no app;
     - catálogo próprio nos 10 idiomas.

     ADR 0008 (mesmo ADR).
   - **Aba própria "Charging"**, com o símbolo `bolt.car`, entre Vehicle e Settings:
     - é o destino estável da atividade, da ilha e do link `taycancompanion://charging`;
     - a Vehicle ganha só a linha "Charging · full at …", que abre a aba por `openURL`, porque as features não se importam;
     - descartada uma seção dentro da Vehicle (porta veto na análise, mantida pelo Rafael).
   - **Parar sem confirmação:** parar se desfaz com "Start charging". A regra de confirmação do `ux.md` §2.5 é para o que destrói dado. Descartado o alerta sugerido pelo `ux-designer`.
   - **"Stop" na atividade e na ilha:** um `StopChargingIntent` (`LiveActivityIntent`) em `TaycanCompanion/Shared`, pasta compilada no app e na extensão.
     - Fica fora do pacote porque o App Intents precisa achar o tipo no binário do app e no da extensão.
     - Tem `authenticationPolicy = .requiresAuthentication`: parar pela tela bloqueada pede o desbloqueio.
     - Ele chama um `ChargingCommands` registrado pelo `AppShell` na abertura do app: um `Mutex` com um fechamento `@Sendable`. Sem registro, lança `.unexpected`.
     - O `LiveActivityIntent` roda no processo do app, então a extensão compila o tipo, mas nunca executa o comando.
   - **Barra por tempo:** um `init(start:end:color:)` no `ProgressBar` do design system, sobre `ProgressView(timerInterval:countsDown: false)` em estilo linear.
     - É a única barra que anda sozinha sem atualização.
     - Anda pelo tempo, não pela carga.
     - Não é anel nem `ProgressView(value:)`.
   - **Simulação com estado:**
     - um `ChargingSimulator` (`actor`) no `TaycanCompanionMock` guarda, por carro, o carregador, o limite, a programação e a sessão;
     - o estado fica em `charging-state.json` numa pasta injetável (Application Support no app, pasta temporária nos testes);
     - a carga é calculada pela `ChargingCurve` desde a hora de início, com o relógio injetável do `MockBFF`;
     - a programação começa a carga sozinha quando o relógio passa da hora de início calculada;
     - a carga para no limite (`completed`) ou quando o carregador vira "Unplugged" (`interrupted`).
   - **Contrato REST, aditivo em `/api/v1`:**
     - `GET /vehicles/{id}/charging` devolve a sessão e os ajustes;
     - `POST /vehicles/{id}/charging/start` e `POST /vehicles/{id}/charging/stop` devolvem a sessão nova, com 409 `not_plugged_in` ou `at_limit`;
     - `PUT /vehicles/{id}/charging/settings` com `limit_percent` e `departure` (`hour`, `minute`, `enabled`) devolve 200, ou 422 com `invalid_limit`;
     - `GET /vehicles/{id}/status` passa a trazer `plug_state`, `state_of_charge_percent` e `charging_ends_at` da simulação.
   - **Cliente HTTP comum:**
     - `BFFClient` (`struct` `Sendable`) com `get` e `send(method:body:)`, o mapeamento de `URLError` e de status HTTP, e a leitura do código de erro do corpo;
     - sai de dentro do `HTTPVehicleRepository`, sem mudar o comportamento dele;
     - é refatoração numa área do `TCC-001`, então o canvas `TCC-001` recebe um `spdd-sync` no fim desta fase.
   - **Controles da demo:**
     - carregador por carro ("Unplugged", "Home (11 kW)", "Fast charger");
     - velocidade ("Real time" e "Fast", 60×);
     - em Ajustes › Demo, espelhados em `DemoCharger`, `DemoSpeed` e `DemoVehicle` (o carro e o carregador dele) na `FeatureSettings`, para ela não importar o Mock.
     - O padrão segue as fixtures: o Taycan em casa e o Macan desconectado.
     - Na velocidade "Fast", toda duração da simulação e da estimativa é dividida por 60, e as horas mostradas seguem o relógio real.
   - **Releitura a cada 10 s:**
     - uma `Task` do `.task(id:)` da tela, só com a aba visível e o carro carregando ou programado a menos de 10 min do início;
     - cancelada ao sair da aba ou ir para o fundo (`scenePhase`).
   - **Plano da atividade no domínio:**
     - `ChargingActivityPlan.next(current:reading:)` devolve `keep`, `start`, `update` ou `end`, com a hora tirada da própria leitura (`readAt`);
     - nunca volta a um `updatedAt` mais velho;
     - termina em `completed`, `interrupted`, `idle` e `scheduled`, ou seja, quando o carro deixa de carregar;
     - o adaptador `ActivityKitChargingActivities` só executa o plano, atrás do protocolo `ChargingActivityTracking` (`@MainActor`).
   - **Formatos:**
     - durações por `Duration.UnitsFormatStyle` com horas e minutos, largura `.abbreviated` e arredondamento para cima ao minuto ("11 min", "5 hr, 22 min" em `en_US`), e "Less than a minute" abaixo de 60 s;
     - horas por `Date.FormatStyle` com `.hour().minute()` na `Locale.app`;
     - potência e energia por `Measurement<UnitPower>` e `Measurement<UnitEnergy>` (kWh com uma casa).
   - **Referências de design:**
     - a HIG de Live Activities (a compacta forma um todo só, a expandida é a compacta maior);
     - as Live Activities de carga do Tesla e do Rivian (% → tempo restante → potência, e o limite à vista), sem copiar layout;
     - a regra do projeto troca o indicador circular deles por texto e barra.
     - Herói no padrão do template (`design-principles.md` §2.2), como na Vehicle.
   - Notificação de fim de carga, widgets e controles ficam no backlog.
3. **Tratamento de erros:**
   - **Leituras:** os mesmos erros da fase 1 (`offline`, `timeout`, `server`, `decoding`, `unexpected`).
     - A sessão boa fica no cache (`charging-<id>.json`), e o `.offline` devolve o cache com `isFromCache`.
   - **Comandos (`start`, `stop`, `save`):**
     - nunca usam cache;
     - offline, nem saem: a tela desabilita a ação;
     - 409 e 422 viram `notPluggedIn`, `atLimit` e `invalidLimit`;
     - qualquer falha ou tempo esgotado deixa a leitura na tela, põe a mensagem do comando no rodapé e relê a sessão, porque o comando pode ter valido;
     - nada é otimista: o estado novo só aparece com a resposta.
   - **ActivityKit:** um erro ao pedir, atualizar ou encerrar a atividade nunca impede a carga.
     - Se `areActivitiesEnabled` for falso, aparece o aviso.
     - Outro erro só não mostra a atividade.
   - `CancellationError` nunca vira erro visível. Nenhum erro usa alerta.
4. **Riscos:**
   - **Atividade órfã:** reconciliação na abertura do app e `staleDate`. A reconciliação só mantém a atividade de um carro com leitura nova (`isFromCache` falso) carregando; uma leitura do cache offline nunca a mantém, e a próxima leitura da aba a recria se o carro ainda carregar.
   - **`LiveActivityIntent` com o app fechado:** o sistema abre o processo; o `AppShell` registra o `ChargingCommands` antes de qualquer cena.
   - **XcodeGen com extensão e pacote local no runner com Xcode 26.6:** a primeira operação que toca o `project.yml` compila no CI do PR antes das telas.
   - **API só do SDK 27:** fica atrás de `#if compiler(>=6.4)`.
   - **Prova visual da tela bloqueada e da ilha:** pede o acesso de toque ao simulador ou o iPhone; sem eles, "não executável aqui" no QA.
   - **Concorrência:**
     - o simulador é `actor`;
     - o registro de comandos é `Mutex`;
     - o adaptador do ActivityKit é `@MainActor`;
     - nenhum `nonisolated(unsafe)` novo.

## Structure

Targets (regra: features não se importam; só o `AppShell`, o app, o `TaycanCompanionMock` e os testes importam o `TaycanCompanionData`; a extensão importa só o `TaycanCompanionWidgetKit`):

| Target | Muda | Depende de |
| --- | --- | --- |
| `TaycanCompanionDomain` | Ganha `Charging/` (`ChargingSession`, `ChargingPhase`, `ChargeLimit`, `ChargerKind`, `DepartureSchedule`, `ChargingSettings`, `ChargingReading`, `ChargingRepository`, `ChargingCurve`, `ChargingEstimate` com `Date.roundedUpToMinute`, `ChargingSpeed`) e `Charging/Activity/` (`ChargingActivityAttributes`, `ChargingActivityPlan` com o `ChargingActivitySnapshot`, `ChargingCommands`); `VehicleStatus.chargingEndsAt`; casos novos no `TaycanCompanionError` | nada |
| `TaycanCompanionData` | Ganha `Network/BFFClient` (saído do `HTTPVehicleRepository`), `Charging/` (`HTTPChargingRepository`, `ChargingSessionDTO` com o `ChargingSettingsDTO` no mesmo arquivo); `VehicleStatusDTO` com `charging_ends_at`; `VehicleSnapshotCache` com a sessão da carga (`charging-<id>.json`, pelo prefixo do arquivo) | Domain |
| `TaycanCompanionMock` | Ganha `ChargingSimulator` (`actor`, estado salvo) e `ChargingSimulator+Seed` (o estado inicial das fixtures); `MockBFF` e `MockBFF+Charging` com as rotas de carga, `POST` e `PUT`, `setCharger(_:for:)` e `speed`; o status sai da simulação | Domain |
| `TaycanCompanionDesignSystem` | `ProgressBar.init(start:end:color:)` (barra por tempo) | nada |
| `FeatureCore` | `AppSection.charging` (`bolt.car`), na ordem `vehicle`, `charging`, `settings` | Domain, DesignSystem, Resource |
| `FeatureCharging` (novo) | `ChargingModel`, `ChargingModel+Text`, `ChargingModel+Schedule`, `ChargingActivityTracking`, `ActivityKitChargingActivities`, `ChargingScreen`, `ChargingHero` (com o aviso das atividades), `ChargingDetailsSection` (com o `ChargingScheduleRow`), `ChargingScheduleSheet`, `ChargingStateViews` (`ChargingErrorView` e `ChargingUnpluggedView`) | Domain, DesignSystem, FeatureCore |
| `FeatureVehicle` | `VehicleModel+Text` com a linha de carga; `VehicleScreen` com a linha que abre `taycancompanion://charging` | Domain, DesignSystem, FeatureCore |
| `FeatureSettings` | `DemoCharging` (`DemoCharger`, `DemoSpeed`, `DemoVehicle`), `DemoSection` com os carregadores por carro e a velocidade; `SettingsModel+Demo` com `loadDemo(speed:vehicles:)`, `setSpeed(_:)` e `setCharger(_:for:)`; `SettingsModel` com `demoVehicles`, `onChargerChange` e `onSpeedChange` | Domain, DesignSystem, Resource, FeatureCore |
| `AppShell` | `TaycanCompanionServices` com o `ChargingSimulator`, `charging` (`HTTPChargingRepository`) e `activities`; registro do `ChargingCommands`; reconciliação das atividades na abertura; `SectionScreen` com o `ChargingModel`; `DeepLink` com `charging` | todas as features, Data, Mock |
| App `TaycanCompanion` | `INFOPLIST_KEY_NSSupportsLiveActivities` `YES`; embute a extensão; `TaycanCompanionApp` liga os Ajustes da demo; `Shared/StopChargingIntent`, compilado também na extensão | `TaycanCompanionKit` |
| `TaycanCompanionWidgets` (novo, extensão) | `TaycanCompanionWidgetsBundle`, `ChargingLiveActivity` (configuração e ilha), `ChargingActivityViews` (`ChargingLockScreenView` e as peças da ilha), `Info.plist`, `Localizable.xcstrings`; compila também `TaycanCompanion/Shared` | `TaycanCompanionWidgetKit` |

Árvore de arquivos criados e alterados:

- Raiz:
  - `project.yml` com o alvo `TaycanCompanionWidgets`, a dependência e o embutir no app, e `INFOPLIST_KEY_NSSupportsLiveActivities`;
  - `.byescaleira-sdd.json` com o catálogo da extensão;
  - `.swiftlint.yml` só se a extensão pedir uma pasta nova no lint.
- `TaycanCompanionKit/Package.swift`: target `FeatureCharging`, test target `FeatureChargingTests`, `FeatureCharging` no `AppShell`.
- `TaycanCompanionDomain/Charging/`: os tipos de Entities; `Activity/` com os da atividade.
- `TaycanCompanion/Shared/StopChargingIntent.swift`, fonte do app e da extensão no `project.yml`.
- `TaycanCompanionData/Network/BFFClient.swift`; `TaycanCompanionData/Charging/`: `HTTPChargingRepository`, `ChargingSessionDTO` (com o `ChargingSettingsDTO`).
- `TaycanCompanionMock/`: `ChargingSimulator`, `ChargingSimulator+Seed` (pelo `type_body_length` do SwiftLint), `MockBFF`, `MockBFF+Charging` (as rotas de carga).
- `TaycanCompanionDesignSystem/Components/ProgressBar.swift`.
- `FeatureCharging/`: os arquivos da tabela.
- `FeatureVehicle/`: `VehicleModel+Text`, `VehicleScreen` ou `VehicleDetailsSection`.
- `FeatureSettings/`: `DemoCharging`, `DemoSection`, `SettingsModel`, `SettingsModel+Demo`.
- `AppShell/`: `TaycanCompanionServices`, `SectionScreen`, `DeepLink`, `TaycanCompanionWindow`.
- `TaycanCompanion/TaycanCompanionWidgets/`: os arquivos da extensão.
- **Testes:**
  - `TaycanCompanionDomainTests`: `ChargeLimitTests`, `ChargingCurveTests`, `ChargingEstimateTests`, `DepartureScheduleTests`, `ChargingActivityPlanTests`, `ChargingErrorTests`;
  - `TaycanCompanionMockTests`: `ChargingSimulatorTests`, `MockBFFChargingRoutesTests`;
  - `TaycanCompanionDataTests`: `BFFClientTests`, `HTTPChargingRepositoryTests`;
  - `FeatureChargingTests` (alvo novo): `ChargingModelTests`, `ChargingModelTextTests`, `ChargingModelScheduleTests`, `ChargingFixtures`;
  - `FeatureVehicleTests`: `VehicleChargingLineTests`;
  - `FeatureSettingsTests`: `DemoSectionTests`;
  - `AppShellTests`: `DeepLinkTests`.
- **Documentos:**
  - `README.md` (Charging e Live Activity na tabela do stack e no estado das fases);
  - `docs/architecture.md`, `docs/design-system.md` (barra por tempo, cores da atividade), `docs/validation.md` (roteiros da carga e da atividade), `docs/backlog.md`, `docs/roadmap.md`, `CHANGELOG.md`;
  - `docs/adr/0008-local-live-activity-without-push.md` e o índice;
  - `spdd/README.md`, `docs/evidence/TCC-002/`.

## Operations

1. **Domínio da carga:**
   - criar, em `TaycanCompanionDomain/Charging/`:
     - `ChargingPhase` (`idle`, `scheduled`, `charging`, `completed`, `interrupted`);
     - `ChargerKind` (`unplugged`, `homeAC`, `fastDC`), com `isPlugged`;
     - `ChargeLimit(percent:)`, que recorta para 50 a 100 e arredonda ao múltiplo de 5, com `.default` de 80;
     - `DepartureSchedule(hour:minute:isEnabled:)`, com `nextDeparture(after: Date, calendar: Calendar) -> Date`;
     - `ChargingSettings(limit:departure:)`;
     - `ChargingSession`, com os campos de Entities;
     - `ChargingReading(session:settings:isFromCache:)`;
     - `ChargingSpeed` (`realTime` = 1, `fast` = 60);
     - `protocol ChargingRepository: Sendable` com `charging(for:)`, `start(_:)`, `stop(_:)` e `save(_:for:)`, todos `async throws -> ChargingReading`;
   - acrescentar `chargingEndsAt: Date?` ao `VehicleStatus`, com o padrão `nil` no `init`;
   - acrescentar `notPluggedIn`, `atLimit(Int)` e `invalidLimit` ao `TaycanCompanionError`, com os textos de Entities;
   - testes:
     - limites de 49, 50, 52, 53, 100 e 101 no `ChargeLimit`;
     - `nextDeparture` antes e depois da hora, e na virada do dia;
     - os textos dos erros.

   Verificação: `scripts/test.sh --affected`.
2. [P] **Curva e estimativa:**
   - `ChargingCurve.power(percent: Double, charger: ChargerKind, spec: VehicleSpec) -> Double` em kW:
     - AC: `maxACChargingKW` até 90%, em linha até 3 kW em 100%;
     - DC: `maxDCChargingKW` até 50%, em linha até 30% dele em 80% e até 10% dele em 100%;
     - `unplugged`: 0.
   - `ChargingCurve.duration(from: Double, to: Double, charger:, spec:, speed: ChargingSpeed) -> Duration`:
     - integra a energia útil (`usableBatteryKWh` × Δ% / 100) pela potência em passos de 0,1% e divide pela velocidade;
     - devolve zero quando `from ≥ to` e `nil` quando o carregador é `unplugged`.
   - `ChargingCurve.percent(after: Duration, from:, limit:, charger:, spec:, speed:) -> Double`, a inversa, recortada no limite.
   - `ChargingEstimate.make(session:settings:spec:now:calendar:speed:)` devolve:
     - `timeToLimit` e `endsAt`;
     - com programação, `startsAt` = saída − duração − 15 min, arredondado para baixo ao minuto;
     - `expectedPercentAtDeparture`, a carga possível até a saída (piso do inteiro), só quando ela fica abaixo do limite.
   - Testes:
     - Taycan DC de 10% a 80% entre 15 e 20 min;
     - Macan DC de 10% a 80% entre 18 e 22 min;
     - Macan DC de 18% a 80%: 18 min arredondando para cima;
     - Macan AC de 18% a 80%: 5 h 22 min arredondando para cima;
     - Taycan AC de 78% a 80%: 11 min;
     - velocidade 60×: 6 min;
     - programação às 10:00 PM para 7:30 AM: começa às 1:53 AM;
     - saída às 3:00 AM: espera 75%;
     - `from ≥ to`: zero;
     - `unplugged`: `nil`.

   Depende de: 1. Verificação: `scripts/test.sh --affected`.
3. [P] **Barra por tempo:**
   - `ProgressBar.init(start: Date, end: Date, color: Color)` desenha `ProgressView(timerInterval: start...end, countsDown: false)` em `.progressViewStyle(.linear)`, com o rótulo e o valor ocultos e a mesma altura e cor do `ProgressBar` atual;
   - `end ≤ start` vira a barra cheia;
   - `docs/design-system.md` ganha a regra: só para o que anda pelo tempo sem atualização (Live Activity).

   Verificação: `scripts/test.sh --affected` e `bin/audit`.
4. **Simulação no BFF:**
   - `ChargingSimulator` (`actor`, no `TaycanCompanionMock`), criado com a pasta, o relógio e as fichas dos carros. Guarda por carro o carregador, o limite, a programação e a sessão (`phase`, `startedAt`, `startPercent`), salvos em `charging-state.json` a cada mudança. Funções:
     - `snapshot(for:at:)`, que calcula a carga pela `ChargingCurve`, passa a `completed` no limite e a `charging` quando a programação chega à hora de início;
     - `start(_:at:)`, que lança `notPluggedIn` ou `atLimit`;
     - `stop(_:at:)`;
     - `save(limitPercent:departure:for:at:)`, que lança `invalidLimit` (recebe o inteiro cru, para o 422 do limite fora da faixa);
     - `setCharger(_:for:at:)`, que interrompe uma carga ao desconectar;
     - `speed`.
   - O estado inicial vem das fixtures: o Taycan com 78% em `homeAC` e o Macan com 18% em `unplugged`, os dois com o limite de 80% e sem programação.
   - `MockBFF`:
     - ganha o simulador, `setCharger(_:for:)` e `speed`;
     - o roteador passa a aceitar `GET`, `POST` e `PUT` só nas rotas de Approach (405 no resto);
     - responde 409 com `{"error": "not_plugged_in"}` ou `{"error": "at_limit"}`, 422 com `{"error": "invalid_limit"}` e 404 para carro desconhecido;
     - o `status` passa a ler `state_of_charge_percent`, `plug_state` e `charging_ends_at` do simulador.
   - Os cenários de rede valem para toda rota, como na fase 1.
   - Testes do simulador com relógio e pasta falsos:
     - início, avanço, fim no limite, desconexão no meio;
     - programação começando sozinha;
     - persistência entre duas instâncias;
     - 409 e 422.
   - Testes das rotas pelo `URLSession` do `MockBFF`.

   Depende de: 1, 2. Verificação: `scripts/test.sh --affected`.
5. **Cliente HTTP e repositório da carga:**
   - extrair o `BFFClient` (`struct` `Sendable` com `baseURL` e `URLSession`; `get<Value>(_ path:)`; `send<Value, Body>(_ method: String, _ path:, body: Body?)`; o `map(URLError)` e o status HTTP da fase 1; o corpo de 409 e 422 lido para `notPluggedIn`, `atLimit` e `invalidLimit`);
   - o `HTTPVehicleRepository` passa a usar o `BFFClient`, e os testes da fase 1 continuam passando sem mudança;
   - `ChargingSessionDTO` e `ChargingSettingsDTO` `Codable`, em `snake_case`, com datas ISO 8601;
   - `VehicleStatusDTO` com `charging_ends_at` opcional;
   - `HTTPChargingRepository`:
     - `charging(for:)` grava no `VehicleSnapshotCache` (`charging-<id>.json`) e cai no cache em `.offline`;
     - `start`, `stop` e `save` nunca usam cache.
   - Testes contra o `MockBFF`:
     - sucesso de cada comando;
     - 409 e 422 mapeados;
     - offline com e sem cache na leitura;
     - comando offline lança `.offline`;
     - tempo esgotado;
     - cancelamento.

   Depende de: 1, 4. Verificação: `scripts/test.sh --affected`.
6. **Domínio da atividade:**
   - atrás de `#if canImport(ActivityKit)`:
     - `ChargingActivityAttributes: ActivityAttributes`, com `vehicleID` e `displayName`;
     - `typealias ContentState = ChargingActivitySnapshot`.
   - Sem `#if`:
     - `ChargingActivitySnapshot` (`Codable`), com `percent`, `limitPercent`, `powerKW?`, `startedAt`, `endsAt` e `updatedAt` em segundos Unix, e `phase`; `init(reading:)` toma `readAt` como `updatedAt` e como início e fim quando faltam;
     - `ChargingActivityPlan.next(current: ChargingActivitySnapshot?, reading: ChargingReading) -> ChargingActivityPlan`:
       - `start` quando não há atividade e a sessão carrega;
       - `update` quando muda e o `updatedAt` novo é maior ou igual;
       - `keep` quando o `updatedAt` é mais velho ou nada mudou;
       - `end` em `completed`, `interrupted`, `idle` e `scheduled`;
     - `ChargingCommands`, um registro `Sendable` em `Mutex` com `stop: @Sendable (VehicleID) async throws -> Void`, `shared`, e `.unexpected` quando nada foi registrado.
   - `StopChargingIntent: LiveActivityIntent` em `TaycanCompanion/Shared`, com o parâmetro `vehicleID`, o título "Stop Charging", `isDiscoverable` falso e `authenticationPolicy = .requiresAuthentication`, que chama o `ChargingCommands.shared`.
   - Testes de cada caminho do plano, da conversão para segundos Unix e do registro de comandos.

   Depende de: 1. Verificação: `scripts/test.sh --affected`.
7. **Extensão no XcodeGen:**
   - no `project.yml`:
     - o alvo `TaycanCompanionWidgets` (`app-extension`, iOS 26, bundle `com.byescaleira.taycancompanion.widgets`);
     - `NSExtensionPointIdentifier` `com.apple.widgetkit-extension` no `Info.plist`;
     - dependência do produto `TaycanCompanionWidgetKit`;
     - `SWIFT_DEFAULT_ACTOR_ISOLATION` `nonisolated`, `ENABLE_DEBUG_DYLIB` `NO`;
     - o app depende da extensão com `embed: true`;
     - `INFOPLIST_KEY_NSSupportsLiveActivities` `YES` no app;
     - `TaycanCompanion/Shared` como fonte do app e da extensão.
   - Na extensão:
     - `TaycanCompanionWidgetsBundle` com o `ChargingLiveActivity` (`ActivityConfiguration(for: ChargingActivityAttributes.self)`);
     - `ChargingActivityViews`:
       - `ChargingLockScreenView`: nome, %, a barra por tempo, "Full at …", `Text(timerInterval:)`, `Button(intent: StopChargingIntent)` lido como "Stop charging"; `isStale` atenua com `.opacityStrong` e mostra "No update since …"; "—" sem número; o topo e o rodapé empilham com `dynamicTypeSize.isAccessibilitySize`;
       - fora de `charging`, o tempo restante dá lugar a "Charged to N%" só em `completed` e a "Charging stopped" em `idle`, `scheduled` e `interrupted`, e o rodapé mostra "Limit N%";
       - as peças da ilha (%, tempo restante, potência, barra e "Stop");
     - `ChargingLiveActivity`: compacta, mínima e expandida como em Requirements, com `keylineTint(.conceptSuccess)` e `widgetURL(taycancompanion://charging)`;
     - `Localizable.xcstrings` com as chaves da extensão e as do domínio que ela mostra.
   - Cores só por token `concept*`; cada arquivo com até 400 linhas.

   Depende de: 3, 6. Verificação: `scripts/generate.sh && scripts/build.sh Debug ios` e o CI do PR verde nesta operação.
8. **Feature Charging:**
   - `ChargingModel` (`@MainActor @Observable`):
     - estado: `vehicles`, `selectedID` (o mesmo `GarageSelectionStore` da Vehicle), `reading`, `phase` (carregando, pronto ou erro), `commandError`, `isSending`, `activitiesEnabled`;
     - ações: `load()`, `refresh()`, `start()`, `stop()`, `save(_ settings:)`, `removeSchedule()`, `poll()`;
     - `poll()` relê a cada 10 s enquanto carrega e para ao cancelar;
     - todo erro de comando relê a sessão;
     - `isSending` volta a falso por `defer` no fim de todo comando, e `select(_:)` o zera ao trocar de carro;
     - cada leitura passa pelo `ChargingActivityPlan` e pelo `ChargingActivityTracking`;
     - relógio, calendário e velocidade injetáveis.
   - `ChargingModel+Text`: os textos do herói, do resultado, das linhas, dos avisos e do rótulo do VoiceOver, e os formatos de Approach.
   - `ChargingModel+Schedule`: o rascunho da folha, a estimativa ao vivo e o aviso "Can't reach …".
   - `ChargingActivityTracking` (`@MainActor` protocol: `areActivitiesEnabled`, `current(for:) -> ChargingActivitySnapshot?`, `apply(_:attributes:state:)`, `reconcile(keeping:)`) e `ActivityKitChargingActivities`:
     - `Activity.request` com `pushType: nil`;
     - `update` com `staleDate` de 10 min;
     - `end` com o conteúdo final e `.default`;
     - erros engolidos, porque nunca impedem a carga;
     - as chamadas ao `Activity` passam por funções `static` `nonisolated`, para nunca enviar uma `Activity` (não `Sendable`) entre isolamentos.
   - Views:
     - `ChargingScreen` (`AdaptiveList`, o mesmo `toolbarTitleMenu` dos carros, `refreshable`, `.task(id: selectedID)` com o `poll`);
     - `ChargingHero` (com o aviso das atividades), `ChargingDetailsSection` (com o `ChargingScheduleRow`) e `ChargingScheduleSheet` (`DatePicker` de hora e `Stepper` do limite);
     - `ChargingStateViews`: o `ContentUnavailableView` do desconectado (o template não tem `MissingDataView`) e o do erro de tela, no padrão da Vehicle.
   - Testes do model com repositório e controle de atividades falsos, cobrindo cada linha não visual de Requirements:
     - textos e formatos en-US e de-DE;
     - comando com erro e releitura;
     - tempo esgotado;
     - offline com e sem cache;
     - desconectado;
     - limite;
     - programação e aviso;
     - `poll` parando ao cancelar;
     - o plano levado ao controle;
     - aviso de atividades desligadas;
     - rótulo do VoiceOver.

   Depende de: 2, 3, 5, 6. Verificação: `scripts/verify.sh --quick`.
9. **Ligar o app:**
   - `AppSection.charging` (título "Charging", `bolt.car`) entre `vehicle` e `settings`;
   - `DeepLink` com o host `charging`;
   - `SectionScreen` monta o `ChargingModel`;
   - `TaycanCompanionServices`:
     - cria o `ChargingSimulator` (Application Support), entrega-o ao `MockBFF`, cria o `HTTPChargingRepository` sobre o `BFFClient` e o `ActivityKitChargingActivities`;
     - registra o `ChargingCommands.stop` na abertura;
     - reconcilia as atividades com as sessões, mantendo só as de leitura nova que carrega;
     - `setSpeed`, `setCharger` e `demoState()` para os Ajustes da demo.
   - `VehicleModel+Text` e a view da Vehicle com a linha "Charging · full at …" a partir de `chargingEndsAt`, abrindo `taycancompanion://charging`.
   - `DemoCharger`, `DemoSpeed` e `DemoVehicle`; `DemoSection` com "Taycan 4S charger", "Macan 4 Electric charger", "Speed" e o rodapé novo.
   - `SettingsModel` com `demoVehicles`, `onChargerChange` e `onSpeedChange`, e `SettingsModel+Demo` com `loadDemo`, `setSpeed` e `setCharger`, ligados no `TaycanCompanionApp` ao `TaycanCompanionServices`.
   - Testes de `DeepLink`, `DemoSection`, do texto da linha da Vehicle e da ordem do `AppSection`.

   Depende de: 7, 8. Verificação: `scripts/verify.sh --quick`.
10. **Textos nos 10 idiomas:**
    - `scripts/build.sh Debug ios` e `scripts/strings.sh` para o catálogo do app;
    - as chaves da extensão e as do domínio que ela mostra copiadas para o catálogo da extensão;
    - tradução de cada chave nova em pt-BR, es, de, fr, it, ja, ko, zh-Hans e ru, pela terminologia fixa (`localization.md`: "charge limit", "charging", "plugged in", "departure");
    - o catálogo da extensão no `.byescaleira-sdd.json`.

    Depende de: 8, 9. Cobre: a linha dos catálogos. Verificação: `scripts/audit.sh` e `bin/audit`.
11. **Documentos e sincronia:**
    - README (Charging e Live Activity no stack, estado das fases);
    - `docs/architecture.md` (`FeatureCharging`, `ChargingSimulator`, `BFFClient`, a extensão);
    - `docs/design-system.md`, `docs/validation.md`, `docs/backlog.md`, `docs/roadmap.md`, `CHANGELOG.md` (`Unreleased`);
    - ADR 0008 em **Aceito**;
    - `spdd-sync` do canvas `TCC-001` pelo `BFFClient` e pelo `chargingEndsAt`, com o plano aprovado pelo Rafael;
    - `spdd/README.md` com a linha `TCC-002`.

    Depende de: 1 a 10. Verificação: `grep -rn "FeatureCharging" docs/architecture.md README.md`.
12. **Validação da fase e PR:**
    - `scripts/verify.sh --full`;
    - capturas pelo sim-monitor em `docs/evidence/TCC-002/`, reduzidas com `sips -Z 1200`:
      - a aba Charging carregando, parada, desconectada e concluída, a folha com o aviso e Ajustes › Demo, em claro, escuro e AX3;
      - a tela bloqueada com a atividade e a Dynamic Island compacta e expandida, se houver acesso de toque ou o iPhone;
    - roteiros de VoiceOver, AX5, Reduzir movimento, o "Stop" da atividade, a reconciliação e o iPad em `docs/evidence/TCC-002/qa.md`, com "não executável aqui" no que pedir toque sem acesso;
    - `spdd-code-review` e `/byescaleira-workspace:review` juntos sobre o diff, correções pelo caminho certo;
    - PR para a `development` com o modelo da skill `sdd` e merge depois dos checks e dos revisores.

    Depende de: 11. Cobre: as linhas visuais de Requirements e a do CI.

## Norms

- **Constituição, regra 3:**
  - um target por feature;
  - a `FeatureCharging`, a `FeatureVehicle` e a `FeatureSettings` não se importam nem importam o `TaycanCompanionData` ou o `TaycanCompanionMock`;
  - a navegação entre elas é só por `taycancompanion://charging` e pelo `AppSection`;
  - o `ChargingModel` é `@MainActor @Observable`, injetado por `@Environment(ChargingModel.self)`, com `@Bindable var model = model` dentro do `body`;
  - toda formatação, texto, estimativa e regra mora no model ou no domínio;
  - cada view tem uma seção.
- **Constituição, regra 4, e `code-style.md`:**
  - zero comentários e zero warnings no Swift 6 com concorrência estrita, no app, no pacote e na extensão;
  - nenhum `@unchecked Sendable`, `nonisolated(unsafe)` ou `@preconcurrency` novo (o do ADR 0007 continua o único);
  - o `StopChargingIntent` é o único Swift novo fora do pacote além da extensão, porque o App Intents o exige nos dois binários;
  - nada de `DispatchQueue`, `Timer` nem `Task.detached`;
  - a releitura é uma `Task` com `Task.sleep(for:)` cancelada pela tela;
  - tokens do design system em vez de números soltos.
- **Concorrência:**
  - entidades, DTOs, atributos e o estado da atividade são `Sendable`;
  - o `ChargingSimulator` e o cache são `actor`;
  - o `ChargingCommands` e o estado do `MockBFF` ficam em `Mutex`;
  - o `ChargingActivityTracking` e o adaptador são `@MainActor`;
  - os repositórios são `Sendable` sem estado mutável;
  - o model confere o `id` antes de publicar uma leitura, como na Vehicle.
- **Constituição, regra 5, ADR 0002 e `platform-integrations.md` (Live Activities):**
  - tokens `concept*` para toda cor, na extensão também (nada de `Color(red:…)`);
  - `Font.concept` para ênfase;
  - o `ProgressBar` (por valor no app, por tempo na atividade), nunca anel nem `ProgressView(value:)`;
  - toolbar sem `.fill` (`bolt.car` na aba, `arrow.clockwise` em "Refresh");
  - `bolt.fill` só na atividade e na ilha, fora da toolbar;
  - na atividade:
    - "—" sem número, nunca 0;
    - texto de peso médio ou maior;
    - `contentTransition(.numericText(value:))` nos números, desligado com Reduzir movimento;
    - `isStale` atenua;
  - rodapés que explicam;
  - `AdaptiveList` para as linhas;
  - layout de iPhone em retrato, paisagem e dobrável, e de iPad em Split View (`adaptive-layout.md`).
- **`accessibility.md`:**
  - herói combinado num elemento com o rótulo da definição de pronto;
  - botões de carga à parte e focáveis;
  - símbolos `accessibilityHidden` ao lado de texto;
  - o aviso "Can't reach …" com símbolo e texto, não só cor;
  - alvos de 44 pt;
  - AX5 sem corte;
  - a folha navegável pelo VoiceOver na ordem hora → limite → estimativa → "Save".
- **Constituição, regra 6, e `localization.md`:**
  - `Text("Key")` nas telas e na extensão, e `String(appLocalized:)` nos models e no domínio;
  - números, unidades, durações e horas por `FormatStyle` com `Locale.app`;
  - plurais por variação;
  - 10 idiomas `translated` nos dois catálogos;
  - terminologia fixa para "charge limit", "charging", "plugged in" e "departure".
- **`testing.md`:**
  - Swift Testing (`@Test`, `#expect`, `@Suite`), um alvo de teste por alvo;
  - testes determinísticos: relógio, calendário, velocidade, pasta do simulador, pasta do cache, `UserDefaults` e controle de atividades injetados;
  - cada teste com o próprio `MockBFF`;
  - nomes que dizem o cenário da definição de pronto.
- **`architecture.md`, "Receita: adicionar uma feature":** a `FeatureCharging` no `Package.swift`, no `AppShell`, no `AppSection` e no `docs/architecture.md`, no mesmo commit.
- **Git e processo (constituição, regras 2 e 8):**
  - commits na `feature/tcc-002-charging`, cada um com `Canvas: spdd/prompt/TCC-002-202611291632-[Feat]-charging-live-activity.md` no corpo;
  - a análise e este canvas no primeiro commit de código;
  - a operação 7 empurrada sozinha para o CI do PR confirmar a extensão antes das telas;
  - nada fora deste canvas, e ideia nova vai para o `docs/backlog.md`.

## Safeguards

- **Funcional:**
  - **Carga:**
    - fica sempre entre 0% e 100% e nunca passa do limite numa sessão;
    - o limite fica sempre entre 50% e 100%, de 5 em 5;
    - uma carga só começa com o carregador diferente de `unplugged` e a carga abaixo do limite;
    - a carga para sozinha no limite;
    - a Vehicle, a Charging e a atividade nunca mostram números diferentes para a mesma leitura.
  - **Comandos e leituras:**
    - nenhum comando é otimista;
    - uma falha de comando nunca apaga a leitura na tela e sempre relê a sessão;
    - a resposta de um carro nunca aparece na tela de outro;
    - nenhuma falha abre alerta.
  - **Atividade:**
    - nunca volta a um `updatedAt` mais velho;
    - nunca fica aberta depois que a sessão deixa de carregar, na primeira abertura seguinte;
    - uma falha do ActivityKit nunca impede a carga.
- **Valores de produto desta demo:**
  - **Curva:**
    - AC na potência AC máxima até 90%, em linha até 3 kW em 100%;
    - DC na potência DC máxima até 50%, em linha até 30% dela em 80% e até 10% dela em 100%.
  - **Tempos:**
    - Taycan DC de 10% a 80% entre 15 e 20 min (Porsche: 18 min);
    - Macan DC de 10% a 80% entre 18 e 22 min (Porsche: 21 min; a curva da demo dá cerca de 19 min).
  - **Folga e arredondamento:**
    - 15 min de folga na programação;
    - durações arredondadas para cima ao minuto;
    - a carga esperada na saída arredondada para baixo.
  - **Ritmos:**
    - releitura a cada 10 s com a aba visível e o carro carregando;
    - `staleDate` de 10 min;
    - tempo limite de 10 s por pedido, comando incluído;
    - "Fast" = 60×.
- **Desempenho:**
  - a estimativa da folha muda em menos de 100 ms (cálculo local);
  - nenhum placeholder aparece numa releitura com leitura na tela;
  - a releitura para em até 1 s depois de sair da aba;
  - o build Debug iOS do CI, com a extensão, não passa de 15 min.
- **Segurança e privacidade:**
  - nenhum pedido sai do aparelho: as rotas novas são do mesmo `MockBFF` de host `.invalid`;
  - nenhum `aps-environment`, chave APNs, App ID com Push ou servidor (ADR 0008);
  - `pushType: nil` sempre;
  - nenhum dado da pessoa é coletado, salvo ou logado: o estado da simulação tem só o carro de exemplo, o carregador, o limite e a hora de saída;
  - o `PrivacyInfo.xcprivacy` continua declarando só o `UserDefaults` e "Data Not Collected";
  - a extensão não tem rede nem acesso ao App Group;
  - nenhum asset da Porsche, e nenhum script ou agente baixa um.
- **Integração e compatibilidade:**
  - não há versão publicada, então nada quebra para pessoas.
  - **QUEBRA** no repositório:
    - a ordem das abas passa a Vehicle, Charging, Settings;
    - a tomada e a carga do `GET /status` passam a sair da simulação, com os mesmos valores das fixtures na primeira abertura;
    - o `HTTPVehicleRepository` passa a usar o `BFFClient`, com os testes da fase 1 intactos.
  - As rotas novas são aditivas em `/api/v1`, e os campos novos do status são opcionais.
  - O cache da fase 1 continua lido sem migração.
- **Fora do escopo:**
  - APNs, push-to-start, canais de broadcast e qualquer servidor;
  - notificações locais;
  - widgets na tela de início, controles da Central de Controle e atalhos da Siri além do `StopChargingIntent`;
  - preço da energia, custo da carga e histórico de cargas;
  - carregadores públicos, mapa e viagens (fase 3);
  - climatização, trancar e destrancar;
  - testes de snapshot e de interface (fase 4);
  - Mac e visionOS;
  - dependência nova;
  - o ícone do app.
