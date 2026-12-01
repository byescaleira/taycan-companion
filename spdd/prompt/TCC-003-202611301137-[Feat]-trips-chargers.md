## Requirements

Quem dirige um Taycan ou um Macan Electric quer saber, antes de sair, se chega ao destino com a carga que tem e, se não chega, onde carregar no caminho e por quanto tempo. Quer também ver quanto o carro gastou nas últimas viagens.

Quem avalia o Rafael quer ver:
- MapKit em SwiftUI;
- Swift Charts acessível;
- uma regra de domínio pura e testada;
- o mesmo contrato REST e o mesmo cache das fases 1 e 2.

Esta fase entrega:
- a aba Trips, com o resumo de consumo dos últimos 30 dias, o gráfico e a lista de viagens, e o detalhe de cada viagem;
- a aba Map, com:
  - os carregadores de exemplo perto do carro, no mapa e numa lista;
  - o filtro por tipo;
  - a folha do carregador com o tempo até 80% ali;
  - o "Can I make it?" com destinos de exemplo e a parada sugerida;
- os dados de exemplo no BFF simulado (ADR 0009): viagens, carregadores, destinos, a posição do carro e o alcance que acompanha a carga;
- uma linha "Can I make it?" na Vehicle e "Find a charger" na Charging desconectada.

Fica de fora desta fase:
- Core Location e qualquer pedido de permissão (decisão do Rafael na análise);
- API pública de carregadores, `MKLocalSearch` e `MKDirections`;
- rota desenhada no mapa;
- planejamento com mais de uma parada;
- preço da energia;
- reserva de carregador;
- testes de snapshot e de interface (fase 4);
- Mac e visionOS.

Salvo dito o contrário, os exemplos usam:
- a localidade `en_US` com o sistema métrico (`en_US@measure=metric`), porque em `en_US` puro as distâncias saem em milhas, como na Vehicle ("11.4 mi · 34.1 kWh/100 mi");
- o cenário de rede "Normal" e a velocidade "Real time";
- o relógio às 10:00 AM de 30 de novembro de 2026;
- o Taycan 4S selecionado, com 78%, 452 km de alcance e o carregador "Home (11 kW)", sem carga em andamento.

O Macan 4 Electric tem 18% e 98 km. Cada linha termina com a célula da matriz de estados da análise que ela cobre.

Definição de pronto:

- **Trips: conteúdo.**
  - **Given** o Taycan 4S com as 8 viagens das fixtures nos últimos 30 dias
  - **When** a pessoa abre a aba "Trips"
  - **Then** o resumo no topo mostra "20.6 kWh/100 km" como consumo médio, com "448 km · 8 trips" e o rótulo "Last 30 days";
  - abaixo, um gráfico de barras com o consumo de cada viagem e uma linha no valor médio;
  - depois, as viagens da mais nova para a mais velha, a primeira com:
    - "Home → Office";
    - "Today, 8:10 AM";
    - "18.4 km · 21.2 kWh/100 km".
  - O consumo médio aparece uma vez, só no resumo.
  - (Trips, Conteúdo.)
- **Trips: parcial.**
  - **Given** o Macan 4 Electric, cuja viagem "Home → Badalona" (15.3 km) não traz `energy_kwh`
  - **When** a lista aparece
  - **Then**:
    - a linha dessa viagem mostra "15.3 km · Unavailable";
    - o resumo mostra "19.5 kWh/100 km" com "98 km · 6 trips";
    - o consumo médio usa só as viagens com energia; a distância soma todas.
  - (Trips, Parcial.)
- **Trips: vazio.**
  - **Given** um carro cuja resposta de viagens vem vazia
  - **When** a aba abre
  - **Then** a tela mostra o `ContentUnavailableView` "No trips in the last 30 days", com a descrição "Trips appear here after each drive, with distance and consumption." Não há botão, porque nada na demo cria uma viagem.
  - (Trips, Vazio.)
- **Trips: carregando.**
  - **Given** o cenário "Slow" (3 s) e nenhuma leitura salva
  - **When** a aba abre
  - **Then** a forma do resumo e de três linhas aparece como placeholder (`redacted(reason: .placeholder)`), lida pelo VoiceOver como "Loading trips", até a resposta.
  - (Trips, Carregando.)
- **Trips: erro.**
  - **Given** o cenário "Server error" e nenhuma leitura salva
  - **When** a aba abre
  - **Then** a tela mostra "Couldn't reach your car" com "Try Again", no padrão da Vehicle, e "Try Again" volta a ler.
  - **Given** uma lista salva e o cenário "Server error" **When** a pessoa puxa para atualizar **Then** a lista fica, e o rodapé do resumo diz "Couldn't update trips. Showing the last list."
  - (Trips, Erro.)
- **Trips e detalhe: offline.**
  - **Given** o cenário "Offline" e a lista do Taycan salva às 9:42 AM
  - **When** a aba abre
  - **Then** a lista salva aparece com "Offline. Showing trips from 9:42 AM" no rodapé do resumo, sem alerta.
  - O detalhe aberto a partir dela mostra o mesmo rodapé.
  - Sem lista salva, a tela mostra "Couldn't reach your car" com "Try Again".
  - (Trips, Offline; Detalhe, Offline.)
- **Detalhe da viagem: conteúdo e parcial.**
  - **Given** a lista do Taycan
  - **When** a pessoa toca "Home → Office"
  - **Then** o detalhe mostra:
    - o título "Home → Office" e "Today, 8:10 – 8:42 AM";
    - as linhas "Distance" com "18.4 km", "Duration" com "32 min", "Energy used" com "3.9 kWh", "Consumption" com "21.2 kWh/100 km" e "Battery" com "82% → 78%".
  - No iPhone compacto, ele entra na pilha da aba. Com largura para o lado a lado (iPad e dobrável aberto), ele abre no inspetor ao lado (`TaycanCompanionNavigation.open(_:in:)`).
  - Na viagem sem energia, "Energy used" e "Consumption" mostram "Unavailable".
  - (Detalhe, Conteúdo e Parcial.)
- **Map: conteúdo.**
  - **Given** o Taycan na posição "Home · Eixample"
  - **When** a pessoa abre a aba "Map"
  - **Then**:
    - o mapa centra no carro, com o marcador do carro (`car.side`) e um marcador por carregador;
    - o marcador diz o tipo pelo símbolo (`bolt.fill` no DC, `powerplug` no AC) e pela cor, e o VoiceOver lê o nome, o tipo e a distância;
    - a barra tem o botão "List" (`list.bullet`), que troca para a lista e vira "Map" (`map`) nela, e o menu de filtro "All" e "Fast (DC)";
    - "Can I make it?" fica embaixo, como botão principal;
    - o rodapé diz "Sample chargers and destinations for this demo."
  - (Map mapa, Conteúdo.)
- **Map lista: conteúdo e filtro.**
  - **Given** a aba Map com o filtro "All"
  - **When** a pessoa escolhe "List"
  - **Then** os 13 carregadores aparecem do mais perto para o mais longe do carro, em linha reta, a começar por:
    - "Port Vell Parking", com "AC · 22 kW · 2.2 km" e "0 of 6 free";
    - "Glòries Fast Hub", com "Fast (DC) · 300 kW · 2.3 km" e "4 of 6 free";
    - "Sants Station", com "AC · 22 kW · 2.5 km" e "3 of 8 free".
  - **Given** o filtro "Fast (DC)" **When** a lista ou o mapa aparece **Then**:
    - os dois mostram só os 10 carregadores DC, na mesma ordem;
    - o primeiro é "Glòries Fast Hub";
    - o rodapé diz "Chargers: 10 of 13".
  - (Map lista, Conteúdo.)
- **Map mapa e lista: parcial.**
  - **Given** "Badalona Retail Park", sem `free_spots` na resposta
  - **When** ele aparece na lista ou na folha
  - **Then** as vagas mostram "Unavailable", e o resto da linha e o marcador continuam.
  - (Map mapa, Parcial; Map lista, Parcial.)
- **Map mapa e lista: vazio.**
  - **Given** uma resposta sem nenhum carregador DC
  - **When** a pessoa escolhe "Fast (DC)"
  - **Then** o mapa fica centrado no carro sem marcadores, a lista fica vazia, e o rodapé diz "No fast chargers nearby. Choose All to see every charger.", com o botão "All".
  - (Map mapa, Vazio; Map lista, Vazio.)
- **Map mapa, lista e escolha: carregando.**
  - **Given** o cenário "Slow" e nenhuma leitura salva
  - **When** a aba abre
  - **Then**:
    - o mapa aparece na hora, centrado no carro;
    - um `ProgressView` sem valor fica só no lugar do menu de filtro até a resposta;
    - a lista mostra o placeholder de três linhas, lido como "Loading chargers";
    - a folha "Can I make it?" aberta nesse meio-tempo mostra o placeholder da lista de destinos.
  - (Map mapa, lista e escolha, Carregando.)
- **Map mapa, lista e escolha: erro.**
  - **Given** o cenário "Server error" e nenhuma leitura salva
  - **When** a aba abre
  - **Then** uma faixa "Couldn't load chargers" com "Try Again" aparece sobre o mapa ou no topo da lista. A tela nunca é trocada.
  - A folha "Can I make it?" mostra a mesma mensagem e o mesmo botão no lugar dos destinos.
  - Com uma leitura salva, ela fica, e a faixa vira o rodapé "Couldn't update chargers. Showing the last list."
  - (Map mapa, lista e escolha, Erro.)
- **Map mapa, lista, folha e escolha: offline.**
  - **Given** o cenário "Offline" e carregadores e destinos salvos às 9:42 AM
  - **When** a aba abre
  - **Then**:
    - a aba abre em "List", com a faixa "The map needs a connection. Showing the list.";
    - o rodapé diz "Offline. Showing chargers from 9:42 AM";
    - a folha do carregador e a escolha de destino mostram o mesmo rótulo.
  - Sem leitura salva, vale a linha de erro.
  - (Map mapa, lista, folha e escolha, Offline.)
- **Folha do carregador: conteúdo e parcial.**
  - **Given** o Macan 4 Electric com 18%
  - **When** a pessoa toca "Diagonal Mar Fast" (DC 150 kW, CCS2, 2 de 4 livres)
  - **Then** a folha mostra:
    - o chip "Fast (DC)", "150 kW" e "CCS2";
    - "2 of 4 free · 9:42 AM";
    - a distância "4.8 km";
    - "80% in 25 min here";
    - "Open in Maps" e "Done".
  - Em "Glòries Fast Hub" (300 kW, acima dos 270 kW do Macan), "80% in 18 min here".
  - Em "Sants Station" (AC 22 kW, acima dos 11 kW do Macan), "80% in 5 hr, 22 min here".
  - **Given** o Taycan carregado até 82% **When** a folha abre **Then** a linha diz "Already above 80%".
  - (Folha, Conteúdo e Parcial.)
- **Can I make it?: escolha.**
  - **Given** a aba Map
  - **When** a pessoa toca "Can I make it?"
  - **Then** uma folha lista os 7 destinos de exemplo do mais perto para o mais longe, com a distância por estrada:
    - "Sitges · 42 km";
    - "Montserrat · 62 km";
    - "Girona · 102 km";
    - "Andorra la Vella · 200 km";
    - "Valencia · 350 km";
    - "Madrid · 620 km";
    - "Lisbon · 1,250 km".
  - O rodapé diz que os destinos e as distâncias são de exemplo.
  - Sem destinos na resposta, a folha mostra o `ContentUnavailableView` "No sample destinations".
  - (Escolha, Conteúdo e Vazio.)
- **Can I make it?: resultado.**
  - **Given** o Taycan com 78% e 452 km
  - **When** a pessoa escolhe "Valencia"
  - **Then** o resultado mostra:
    - o veredito "Reachable", com `checkmark.circle` e a cor de sucesso;
    - "17% on arrival · 350 km";
    - o rodapé "Keeps a 10% reserve. Uses the car's estimated range, the same as on Vehicle."
  - O mapa mostra o marcador do destino junto com o carro.
  - **Given** o Macan com 18% e 98 km **When** escolhe "Montserrat" **Then**:
    - o veredito é "Tight", com `exclamationmark.triangle` e a cor de aviso;
    - "6% on arrival · 62 km".
  - **Given** o Taycan **When** escolhe "Madrid" **Then**:
    - o veredito é "Charging stop needed";
    - a parada mostra "Zaragoza A-2 Fast · 305 km", com "Arrive with 25%" e "Charge to 65% · 9 min";
    - o destino mostra "10% on arrival";
    - o mapa mostra o carro, a parada e o destino.
  - Tocar na parada abre a folha do carregador.
  - (Resultado, Conteúdo.)
- **Can I make it?: parcial e erro.**
  - **Given** um status com a carga em 0% ou o alcance em 0 km **When** a pessoa escolhe um destino **Then**:
    - o resultado diz "Range unavailable", com "Try Again", que relê o estado do carro;
    - nenhum veredito aparece.
  - **Given** o Macan **When** escolhe "Girona" **Then**:
    - o veredito é "Charge before you leave";
    - o texto diz "No fast charger on the way is in reach with a 10% reserve.";
    - a saída é "Change destination".
  - **Given** o Taycan **When** escolhe "Lisbon" **Then**:
    - o veredito é "Needs more than one stop";
    - o texto diz "This demo plans one charging stop.";
    - a saída é "Change destination".
  - (Resultado, Parcial e Erro.)
- **Can I make it?: offline.**
  - **Given** o cenário "Offline", o estado do carro salvo às 9:42 AM e os destinos salvos
  - **When** a pessoa escolhe "Sitges"
  - **Then** o resultado usa a carga e o alcance salvos, com o rótulo "Based on the reading from 9:42 AM".
  - (Resultado, Offline.)
- **Vehicle: o que muda.**
  - **Given** a aba Vehicle do Taycan
  - **When** ela aparece
  - **Then**:
    - logo abaixo do herói, uma seção com a linha "Can I make it?" (símbolo `map`, com indicador de navegação) abre a aba Map com a folha de destinos, pelo link `taycancompanion://map/reach`;
    - o número do alcance não se repete na linha;
    - o rodapé do herói ganha "Range is the car's estimate.", sem tirar o que já diz da atualização.
  - (Vehicle, Conteúdo.)
- **Charging desconectada: o que muda.**
  - **Given** o Macan desconectado na aba Charging
  - **When** a tela "Plug in to charge" aparece
  - **Then** ela ganha o botão "Find a charger", que abre a aba Map pelo `taycancompanion://map`.
  - (Charging desconectado, Conteúdo.)
- **As abas nunca discordam.**
  - **Given** o Taycan carregando com a velocidade "Fast", de 78% a 80%
  - **When** a carga chega a 80%
  - **Then**:
    - a Vehicle mostra "Estimated range 464 km" (452 × 80 ÷ 78, arredondado);
    - o "Can I make it?" usa 80% e 464 km na próxima escolha;
    - a folha do carregador usa 80%.
- **Barra de abas e links.**
  - **Given** o app aberto no iPhone
  - **When** a barra de abas aparece
  - **Then** a ordem é "Vehicle", "Charging", "Trips" (`road.lanes`), "Map" (`map`) e "Settings".
  - Os links abrem as abas: `taycancompanion://trips`, `taycancompanion://map` e `taycancompanion://map/reach`, que também abre a folha de destinos.
  - No AX5, a barra não corta nenhum rótulo e não ganha "More".
- **Dobrável e iPad.**
  - **Given** o iPhone Duo aberto ou o iPad em paisagem
  - **When** a aba Map aparece
  - **Then** a lista e o mapa ficam lado a lado, em metades iguais, e nada cruza a dobra. O botão "List" e "Map" some, porque os dois estão na tela.
  - Em Trips, o detalhe abre ao lado da lista.
  - No iPad em Slide Over e no dobrável fechado, vale o layout do iPhone.
- **Acessibilidade.**
  - **Given** o VoiceOver ligado
  - **When** a pessoa percorre as telas
  - **Then**:
    - o resumo de Trips é um elemento: "Average consumption, 20.6 kilowatt-hours per 100 kilometers. 448 kilometers in 8 trips, last 30 days.";
    - o gráfico tem `accessibilityChartDescriptor` com uma série "Consumption" por viagem;
    - cada linha é um elemento com a rota, a data, a distância e o consumo;
    - cada marcador do mapa tem rótulo;
    - a lista do Map é a alternativa completa ao mapa;
    - o veredito do "Can I make it?" é lido com o símbolo e o texto, nunca só pela cor.
  - **Given** Reduzir movimento ligado **When** o mapa muda de câmera ou o gráfico aparece **Then** a câmera troca sem animação, e as barras aparecem sem animar.
  - **Given** o AX5 **When** as telas aparecem **Then** nada corta, e as linhas empilham.
- **Textos.** Toda chave nova existe nos 10 idiomas do catálogo do app, `translated`, e nenhum texto novo entra no catálogo da extensão.

## Entities

```mermaid
classDiagram
  class Coordinate {
    Double latitude
    Double longitude
    distance(to Coordinate) Measurement~UnitLength~
  }
  class VehicleLocation {
    Coordinate coordinate
    String name
  }
  class VehicleStatus {
    VehicleLocation? location
  }
  class Trip {
    TripID id
    VehicleID vehicleID
    String origin
    String destination
    Date startedAt
    Date endedAt
    Measurement~UnitLength~ distance
    Double? energyKWh
    Int? startPercent
    Int? endPercent
    Double? consumptionKWhPer100Km
  }
  class TripSummary {
    Measurement~UnitLength~ distance
    Int count
    Double? averageKWhPer100Km
    make(trips) TripSummary
  }
  class TripReading {
    [Trip] trips
    Date readAt
    Bool isFromCache
  }
  class PublicCharger {
    ChargerID id
    String name
    Coordinate coordinate
    PublicChargerKind kind
    Double powerKW
    [String] connectors
    Int? freeSpots
    Int totalSpots
    Date readAt
  }
  class PublicChargerKind {
    <<enumeration>>
    fastDC
    ac
  }
  class Destination {
    DestinationID id
    String name
    Coordinate coordinate
    Measurement~UnitLength~ roadDistance
    [RouteCharger] stops
  }
  class RouteCharger {
    ChargerID chargerID
    Measurement~UnitLength~ distanceFromStart
  }
  class ChargerMap {
    [PublicCharger] chargers
    [Destination] destinations
    Date readAt
    Bool isFromCache
  }
  class ReachabilityEstimate {
    Verdict verdict
    Int? arrivalPercent
    ChargeStop? stop
    make(charge, range, destination, chargers, spec) ReachabilityEstimate
  }
  class Verdict {
    <<enumeration>>
    reachable
    tight
    stopNeeded
    chargeFirst
    moreThanOneStop
    rangeUnavailable
  }
  class ChargeStop {
    PublicCharger charger
    Measurement~UnitLength~ distanceFromStart
    Int arrivalPercent
    Int targetPercent
    Duration chargingTime
  }
  class TripRepository {
    <<protocol>>
    trips(for VehicleID) TripReading
  }
  class ChargerRepository {
    <<protocol>>
    chargerMap() ChargerMap
  }
  class ChargingCurve {
    power(percent, charger, spec, capKW) Double
    duration(from, to, charger, spec, speed, capKW) Duration?
  }
  VehicleStatus --> VehicleLocation
  VehicleLocation --> Coordinate
  TripReading --> Trip
  TripSummary ..> Trip
  ChargerMap --> PublicCharger
  ChargerMap --> Destination
  Destination --> RouteCharger
  PublicCharger --> PublicChargerKind
  ReachabilityEstimate --> Verdict
  ReachabilityEstimate --> ChargeStop
  ChargeStop --> PublicCharger
  ReachabilityEstimate ..> ChargingCurve
```

- **Compatibilidade:**
  - `VehicleStatus.location` é opcional, com o padrão `nil` no `init`;
  - `ChargingCurve.power` e `duration` ganham `capKW: Double? = nil` no fim. Sem teto, os resultados da fase 2 não mudam;
  - `TripID`, `ChargerID` e `DestinationID` seguem o padrão do `VehicleID` (`RawRepresentable` de `String`, `Hashable`, `Sendable`, `Codable`); o `ChargerID` também é `Identifiable` (`id` = `rawValue`), para a folha do carregador abrir por `.sheet(item:)`.
- **Tipos:** todos são `struct` ou `enum` `Sendable` e `Hashable`, sem `Codable` no domínio; os DTOs do `TaycanCompanionData` fazem a ponte.
- **Consumo:** `consumptionKWhPer100Km` é calculado (energia ÷ km × 100), `nil` sem energia ou com distância zero.
- **`Coordinate.distance(to:)`:** haversine com raio de 6.371 km, em quilômetros.
- **`PublicChargerKind`:**
  - `fastDC` usa a curva `fastDC` com o teto `powerKW`;
  - `ac` usa a curva `homeAC` com o teto `min(powerKW, maxACChargingKW)`.
- **`TaycanCompanionError`:** sem caso novo. O BFF usa os mesmos `offline`, `timeout`, `server` e `decoding`.

## Approach

1. **Estratégia da solução:**
   - O domínio ganha as viagens, os carregadores, os destinos e a regra pura do alcance até o destino, que reaproveita a `ChargingCurve` com um teto de potência.
   - O BFF simulado serve as fixtures novas por rotas `GET`, põe a posição no status e recalcula o alcance pela carga simulada.
   - O `TaycanCompanionData` lê tudo pelo `BFFClient` e salva no mesmo cache.
   - Duas features novas mostram as abas:
     - `FeatureTrips`, com o Swift Charts;
     - `FeatureMap`, com o `Map` do SwiftUI e a lista.
   - O `AppShell` liga as abas, os links e os repositórios. A Vehicle e a Charging ganham só a ligação para o Map.
2. **Decisões:**
   - **Dados de exemplo no BFF e MapKit só para o mapa base** (escolha do Rafael na análise):
     - a regra 14 da constituição é reescrita no mesmo commit do ADR aceito;
     - descartados o Open Charge Map, o `MKLocalSearch` e o `MKDirections`.

     ADR: [`docs/adr/0009-sample-chargers-and-destinations-in-the-simulated-bff.md`](../../docs/adr/0009-sample-chargers-and-destinations-in-the-simulated-bff.md).
   - **Sem Core Location** (escolha do Rafael na análise): o mapa centra no carro, e nenhuma chave `NSLocation*` entra no projeto. A linha "sem permissão" da matriz da análise fica fora desta fase.
   - **Duas abas, Trips e Map, entre Charging e Settings** (porta veto, mantida): cinco abas, o limite da barra do iPhone sem "More". No iPad, a barra lateral.
   - **Alcance até o destino pelo alcance estimado do carro** (porta veto, mantida). O mesmo número da Vehicle, proporcional à carga:
     - km por ponto = alcance ÷ carga;
     - % na chegada = carga − distância ÷ km por ponto.
   - **Reserva de 10%.** Segue o padrão dos planejadores:
     - o Charging Planner da Porsche deixa a pessoa definir a carga mínima nas paradas e no destino ([Porsche Newsroom](https://newsroom.porsche.com/christophorus/en/2024/413/porsche-charging-planner.html), [ask.porsche.com](https://ask.porsche.com/us/en-US/charging-planner/));
     - o ABRP tem o "Charger arrival SoC" mínimo ([ABRP](https://abrp.featurebase.app/articles/3809687-charger-arrival-soc)).

     Aqui a reserva é fixa em 10%, sem ajuste.
   - **Uma parada no máximo:**
     - a escolhida é a parada mais distante no caminho que ainda se alcança com a reserva;
     - carrega até o necessário para chegar com 10%;
     - o tempo vem da curva com o teto do carregador.

     O planejador de várias paradas fica fora.
   - **Mapa:**
     - o `Map(position:selection:)` do SwiftUI com `Marker`, interativo (zoom e arrasto);
     - os marcadores no estilo do app, com os tokens `concept*` (HIG de [Maps](https://developer.apple.com/design/human-interface-guidelines/maps): mapas interativos, anotações no estilo do app);
     - a câmera enquadra o carro, o destino e a parada com `MapCameraPosition.rect`.

     O mapa de carregadores do My Porsche mostra a disponibilidade e tem filtros ([porsche.com](https://www.porsche.com/usa/aboutporsche/e-performance/charging-and-range/charging/charging-on-the-go/)). A demo segue a ideia sem copiar o layout.
   - **Lista como alternativa ao mapa:**
     - no iPhone compacto, um botão na barra que alterna entre "List" e "Map" (a auditoria do plugin proíbe `Picker` segmentado);
     - com largura para o lado a lado, os dois em metades iguais;
     - offline, a aba abre na lista.
   - **Detalhe da viagem pelo `Route`:** o `Route` do `FeatureCore` ganha o caso da viagem, que carrega a própria `Trip` e a hora do cache (`trip(Trip, cachedAt:)`), porque o destino da pilha e o inspetor não herdam o model da aba. Ele abre pela `TaycanCompanionNavigation`:
     - na pilha da aba, no compacto;
     - no inspetor ao lado, com largura (`opensBeside`).

     Isso divide a raiz e a rota na dobra, como manda o `adaptive-layout.md` §7.2.2.
   - **Ligações por link:** as features não se importam. A Vehicle abre `taycancompanion://map/reach`, e a Charging abre `taycancompanion://map`. A `TaycanCompanionNavigation` ganha `opensReach`, que o `MapScreen` consome para abrir a folha.
   - **Gráfico:** Swift Charts (`BarMark` por viagem, `RuleMark` na média), com o `accessibilityChartDescriptor` e sem animação de entrada com Reduzir movimento. É do sistema, sem dependência nova.
   - **Disponibilidade fixa:** as vagas vêm da fixture com a hora da leitura (porta reversível). Não há simulação de ocupação.
   - **Viagens dos últimos 30 dias:**
     - as datas das fixtures são relativas, em dias atrás e na hora do dia;
     - o BFF as converte pela hora da leitura, para a demo nunca envelhecer.
   - **Alcance que acompanha a carga:** o status passa a devolver o alcance da fixture vezes a carga simulada, dividido pela carga da fixture e arredondado.
     - Corrige a Vehicle, que hoje mostra 452 km com qualquer carga.
     - É mudança de comportamento da fase 1, registrada aqui e no `spdd-sync` do `TCC-001` na operação 11.
3. **Padrões de `defaults.md` e da constituição aplicados:** 10 idiomas, Swift Testing, `AdaptiveList`, rodapés que explicam, nunca anel, toolbar sem `.fill`, Reduzir movimento e um target por feature.

## Structure

Targets (regra: features não se importam; só o `AppShell`, o app, o `TaycanCompanionMock` e os testes importam o `TaycanCompanionData`):

| Target | Muda | Depende de |
| --- | --- | --- |
| `TaycanCompanionDomain` | Ganha `Values/Coordinate`; `Vehicle/VehicleLocation` e `VehicleStatus.location`; `Trips/` (`Trip` com o `TripID`, `TripSummary`, `TripReading`, `TripRepository`); `Chargers/` (`PublicCharger` com o `ChargerID` e o `PublicChargerKind`, `Destination` com o `DestinationID` e o `RouteCharger`, `ChargerMap`, `ChargerRepository`, `ReachabilityEstimate` com o `Verdict` e o `ChargeStop`); `ChargingCurve` com `capKW`; `ChargerID` `Identifiable` | nada |
| `TaycanCompanionData` | Ganha `Trips/` (`HTTPTripRepository`, `TripDTO`) e `Chargers/` (`HTTPChargerRepository`, `ChargerMapDTO` com os DTOs de carregador e destino no mesmo arquivo); `VehicleStatusDTO` com `location`; `VehicleSnapshotCache` com `trips-<id>.json` e `charger-map.json`, gravados com `.completeFileProtection` | Domain |
| `TaycanCompanionMock` | Fixtures `taycan-4s-trips.json`, `macan-4-electric-trips.json`, `chargers.json` e `destinations.json`; `location` nas fixtures de status; `MockBFF` com as rotas novas (`MockBFF+Places`), o alcance pela carga e as datas relativas das viagens | Domain |
| `FeatureCore` | `AppSection.trips` (`road.lanes`) e `.map` (`map`), na ordem `vehicle`, `charging`, `trips`, `map`, `settings`; `Route` com o caso `trip(Trip, cachedAt:)`; `TaycanCompanionNavigation.opensReach`; `SessionModel` com `trips` e `chargers` | Domain, DesignSystem, Resource |
| `TaycanCompanionDesignSystem` | Token `.chartHeight` (160) em `Tokens/Size.swift`, para o gráfico de consumo | nada |
| `FeatureTrips` (novo) | `TripsModel`, `TripsModel+Text`, `TripsScreen`, `TripsSummarySection` (com o gráfico), `TripsListSection`, `TripDetailScreen`, `TripsStateViews` | Domain, DesignSystem, FeatureCore |
| `FeatureMap` (novo) | `MapModel`, `MapModel+Text`, `MapModel+Reach`, `MapScreen`, `ChargerMapView`, `ChargerListView`, `ChargerSheet`, `ReachSheet`, `ReachResultView`, `MapStateViews` | Domain, DesignSystem, FeatureCore |
| `FeatureVehicle` | `VehicleScreen` com a seção "Can I make it?"; `VehicleModel+Text` com o rodapé do alcance | Domain, DesignSystem, FeatureCore |
| `FeatureCharging` | `ChargingStateViews` com "Find a charger" no `ChargingUnpluggedView` | Domain, DesignSystem, FeatureCore |
| `AppShell` | `TaycanCompanionServices` com o `HTTPTripRepository` e o `HTTPChargerRepository`; `TaycanCompanionWindow` e `SessionModel`; `SectionScreen` com o `TripsModel` e o `MapModel`; `RouteScreen` com o detalhe da viagem; `DeepLink` com `trips`, `map` e `map/reach` | todas as features, Data, Mock |
| App `TaycanCompanion` | `TaycanCompanionApp` entrega os repositórios novos à janela; nada no `Info.plist` | `TaycanCompanionKit` |

Árvore de arquivos criados e alterados:

- **Raiz:**
  - `TaycanCompanionKit/Package.swift`: targets `FeatureTrips` e `FeatureMap`, os test targets `FeatureTripsTests` e `FeatureMapTests`, e os dois no `AppShell`;
  - `.byescaleira-sdd.json` só se a auditoria pedir os alvos novos.
- **`TaycanCompanionDomain/`:** `Values/Coordinate.swift`, `Vehicle/VehicleLocation.swift`, `Vehicle/VehicleStatus.swift`, `Trips/` e `Chargers/` com os tipos de Entities, e `Charging/ChargingCurve.swift`.
- **`TaycanCompanionData/`:** `Trips/`, `Chargers/`, `Vehicles/VehicleStatusDTO.swift` e `Vehicles/VehicleSnapshotCache.swift`.
- **`TaycanCompanionMock/`:**
  - `MockBFF.swift` (a rota de `vehicles/{id}/trips` e o alcance);
  - `MockBFF+Places.swift` (`chargers`, `destinations` e as datas relativas);
  - as fixtures novas e as duas de status.
- **`FeatureCore/Navigation/`:** `AppSection`, `Route`, `TaycanCompanionNavigation`; `FeatureCore/Session/SessionModel`.
- **Features:** `FeatureTrips/` e `FeatureMap/` com os arquivos da tabela; `FeatureVehicle/VehicleScreen.swift` e `VehicleModel+Text.swift`; `FeatureCharging/ChargingStateViews.swift`.
- **`AppShell/`:** `TaycanCompanionServices`, `TaycanCompanionWindow`, `SectionScreen`, `RouteScreen`, `DeepLink`, `DeepLinks`.
- **`TaycanCompanion/TaycanCompanion/`:** `TaycanCompanionApp.swift` e `Localizable.xcstrings`.
- **Testes:**
  - `TaycanCompanionDomainTests`: `CoordinateTests.swift`, `TripTests.swift` (com a suíte `TripSummaryTests`) e `ReachabilityEstimateTests.swift` (com a suíte `ChargingCurveCapTests`);
  - `TaycanCompanionMockTests`: `MockBFFPlacesRoutesTests.swift`, com as suítes `MockBFFPlacesRoutesTests`, `MockBFFRangeTests` e `TripFixturesTests` (a coerência das fixtures);
  - `TaycanCompanionDataTests`: `HTTPPlacesRepositoryTests.swift`, com as suítes `HTTPTripRepositoryTests`, `HTTPChargerRepositoryTests` e `VehicleStatusLocationTests`;
  - `FeatureTripsTests` (alvo novo): `TripsModelTests`, `TripsModelTextTests`, `TripsFixtures`;
  - `FeatureMapTests` (alvo novo): `MapModelTests`, `MapModelTextTests`, `MapModelReachTests`, `MapFixtures`;
  - `FeatureCoreTests`: `NavigationTests`, com a ordem e os símbolos das abas e o `opensReach`;
  - `FeatureVehicleTests`: `VehicleReachLinkTests`, e `VehicleChargingLineTests` com a ordem nova das abas;
  - `AppShellTests`: `DeepLinkTests`;
  - `TaycanCompanionUITests`: `LaunchTests`, que confere as cinco abas (o teste do template procurava "Home").
- **Documentos:**
  - `README.md`: Trips e Map no stack e no estado das fases;
  - `docs/architecture.md`, `docs/design-system.md` (marcadores, veredito e gráfico), `docs/validation.md`, `docs/backlog.md`, `docs/roadmap.md`, `CHANGELOG.md`;
  - `docs/constitution.md`: a regra 14;
  - `docs/adr/0009-sample-chargers-and-destinations-in-the-simulated-bff.md` e o índice;
  - `spdd/README.md` e `docs/evidence/TCC-003/`.

## Operations

1. **Domínio das viagens e dos lugares:**
   - criar `Coordinate(latitude:longitude:)` com `distance(to:) -> Measurement<UnitLength>` por haversine (raio 6.371 km);
   - criar `VehicleLocation(coordinate:name:)` e acrescentar `location: VehicleLocation?` ao `VehicleStatus`, com o padrão `nil`;
   - criar, em `Trips/`:
     - `TripID`;
     - `Trip`, com os campos de Entities e o `consumptionKWhPer100Km` calculado;
     - `TripSummary.make(trips: [Trip]) -> TripSummary`: a distância de todas, a contagem e a média das que têm energia, ponderada pela distância;
     - `TripReading(trips:readAt:isFromCache:)`;
     - `protocol TripRepository: Sendable` com `trips(for: VehicleID) async throws -> TripReading`.
   - criar, em `Chargers/`:
     - `ChargerID` (também `Identifiable`), `PublicChargerKind` e `PublicCharger`;
     - `DestinationID`, `RouteCharger` e `Destination`;
     - `ChargerMap(chargers:destinations:readAt:isFromCache:)`, com `nearest(to: Coordinate, kind: PublicChargerKind?, limit: Int = 20) -> [PublicCharger]`, ordenado pela distância e desempatado pelo nome;
     - `protocol ChargerRepository: Sendable` com `chargerMap() async throws -> ChargerMap`.
   - Testes:
     - a distância Home → Glòries Fast Hub entre 2,2 e 2,4 km;
     - o consumo de 3,9 kWh em 18,4 km = 21,2;
     - sem energia e com distância zero, `nil`;
     - o resumo do Taycan (448,2 km, 20,6) e o do Macan (97,8 km, 19,5 com 6 viagens);
     - a ordem e o filtro do `nearest`.

   Verificação: `scripts/test.sh --affected`.
2. [P] **Teto na curva e alcance até o destino:**
   - `ChargingCurve.power(percent:charger:spec:capKW:)` devolve `min(curva, capKW)` quando há teto. `duration` repassa o teto. Sem teto, nada muda.
   - `ReachabilityEstimate.make(charge: StateOfCharge, range: Measurement<UnitLength>, destination: Destination, chargers: [PublicCharger], spec: VehicleSpec) -> ReachabilityEstimate`:
     - com carga 0 ou alcance 0: `rangeUnavailable`;
     - km por ponto = alcance ÷ carga;
     - chegada = carga − distância ÷ km por ponto;
     - com chegada de 10 ou mais, `reachable`; de 0 a menos de 10, `tight`. O `arrivalPercent` é o piso da chegada;
     - abaixo de 0, procura as paradas do destino antes do destino (distância da parada menor que a do destino) cuja chegada na parada seja de 10 ou mais, e fica com a mais distante;
     - sem nenhuma, `chargeFirst`;
     - com parada, alvo = teto de (10 + (distância do destino − distância da parada) ÷ km por ponto);
     - com alvo acima de 100, `moreThanOneStop`;
     - senão `stopNeeded`, com o `ChargeStop` (chegada na parada pelo piso, o alvo e a duração da curva DC com o teto do carregador, arredondada para cima ao minuto);
     - o `arrivalPercent` do destino é o piso de alvo − trecho.
   - Testes de cada exemplo de Requirements:
     - Taycan: Sitges 70%, Valencia 17%, Madrid por Zaragoza com chegada de 25%, alvo de 65%, de 7 a 10 min e 10% no destino, e Lisbon com mais de uma parada;
     - Macan: Sitges 10% `reachable` (borda), Montserrat 6% `tight` e Girona `chargeFirst`;
     - carga 0 e alcance 0;
     - a curva com teto: Macan de 18% a 80% num carregador de 150 kW entre 23 e 27 min, e de 300 kW igual à fase 2 (18 min);
     - os testes da fase 2 da `ChargingCurve` intactos.

   Depende de: 1. Verificação: `scripts/test.sh --affected`.
3. [P] **BFF com viagens, carregadores e destinos:**
   - **Fixtures de status:** ganham `"location": {"latitude": 41.3917, "longitude": 2.1649, "name": "Home · Eixample"}` nos dois carros.
   - **`<id>-trips.json`:** cada viagem tem `id`, `days_ago`, `start_time` ("08:10"), `duration_minutes`, `origin`, `destination`, `distance_km`, `energy_kwh` (opcional), `start_percent` e `end_percent`.
     - **Taycan, 8 viagens:**
       - Home → Office: 0 dia, 08:10, 32 min, 18,4 km, 3,9 kWh, 82 → 78;
       - Office → Home: 1 dia, 18:05, 35 min, 19,0 km, 3,7 kWh;
       - Home → Sitges: 2 dias, 10:00, 41 min, 42,0 km, 8,6 kWh;
       - Sitges → Home: 2 dias, 18:30, 44 min, 41,6 km, 8,1 kWh;
       - Home → Girona: 5 dias, 09:00, 68 min, 102,0 km, 21,4 kWh;
       - Girona → Home: 5 dias, 19:00, 70 min, 101,4 km, 20,9 kWh;
       - Home → Montserrat: 9 dias, 09:30, 58 min, 61,8 km, 13,6 kWh;
       - Montserrat → Home: 9 dias, 16:00, 55 min, 62,0 km, 12,2 kWh.
     - **Macan, 6 viagens:**
       - Home → Gym e volta: 1 dia, 6,2 e 6,0 km, 1,4 e 1,2 kWh;
       - Home → Castelldefels e volta: 4 dias, 24,5 e 24,8 km, 4,6 e 4,9 kWh;
       - Home → Sant Cugat: 12 dias, 21,0 km, 4,0 kWh;
       - Home → Badalona: 20 dias, 15,3 km, sem energia.
     - Os percentuais de início e fim batem com a energia ÷ bateria útil, com no máximo 1 ponto de diferença.
   - **`chargers.json`:** 13 carregadores, com `id`, `name`, `latitude`, `longitude`, `kind` (`fast_dc` ou `ac`), `power_kw`, `connectors`, `free_spots` (opcional) e `total_spots`:
     - Glòries Fast Hub: 41.4036, 2.1874; DC 300 kW; CCS2; 4 de 6;
     - Diagonal Mar Fast: 41.4108, 2.2163; DC 150; CCS2; 2 de 4;
     - Sants Station: 41.3791, 2.1402; AC 22; Type 2; 3 de 8;
     - Port Vell Parking: 41.3770, 2.1830; AC 22; Type 2; 0 de 6;
     - Zona Franca Fast: 41.3505, 2.1395; DC 350; CCS2; 5 de 8;
     - Sant Cugat Fast: 41.4720, 2.0860; DC 150; CCS2; 1 de 2;
     - Badalona Retail Park: 41.4410, 2.2390; AC 11; Type 2; sem `free_spots`, 4 no total;
     - Tarragona A-7 Fast: 41.1340, 1.2150; DC 300;
     - Castellón AP-7 Fast: 39.9860, -0.0510; DC 150;
     - Lleida A-2 Fast: 41.6040, 0.6100; DC 350;
     - Zaragoza A-2 Fast: 41.6560, -0.8770; DC 300;
     - Medinaceli A-2 Fast: 41.1700, -2.4330; DC 150;
     - Maçanet AP-7 Fast: 41.7740, 2.7480; DC 150.

     Os DC de estrada são CCS2, com vagas de 2 a 6.
   - **`destinations.json`:**
     - Sitges: 42 km, sem paradas;
     - Montserrat: 62 km, sem paradas;
     - Girona: 102 km, Maçanet a 70 km;
     - Andorra la Vella: 200 km, sem paradas;
     - Valencia: 350 km, Tarragona a 95 e Castellón a 270;
     - Madrid: 620 km, Lleida a 165, Zaragoza a 305 e Medinaceli a 460;
     - Lisbon: 1.250 km, com as mesmas paradas de Madrid.

     Cada destino tem coordenadas reais aproximadas.
   - **`MockBFF`:**
     - `GET vehicles/{id}/trips` responde `{"vehicle_id", "read_at", "trips": [...]}`, com `started_at` e `ended_at` em ISO 8601 calculados a partir de `now()`, no fuso do calendário do BFF (injetável nos testes);
     - `GET chargers` e `GET destinations` respondem a fixture com `read_at`;
     - um carro desconhecido recebe 404;
     - qualquer outro método recebe 405;
     - os cenários de rede valem para as rotas novas.
   - **No status:** `estimated_range_km` = arredondamento de (alcance da fixture × carga viva ÷ carga da fixture), só quando há leitura viva da simulação.
   - Testes:
     - rotas, 404 e 405;
     - as datas relativas a um relógio fixo;
     - o alcance a 80% (464 km);
     - a coerência das fixtures (percentuais × energia, viagens dentro de 30 dias, odômetro maior que a soma).

   Depende de: 1. Verificação: `scripts/test.sh --affected`.
4. **Repositórios e cache:**
   - `TripDTO`, `ChargerMapDTO` (o carregador, o destino e o `RouteChargerDTO`) e a `location` no `VehicleStatusDTO`: `Codable`, `snake_case` pelo `VehicleJSON`, com a localização opcional.
   - `HTTPTripRepository(client:cache:)`:
     - lê `vehicles/{id}/trips` e mapeia para `Trip`;
     - salva em `trips-<id>.json`;
     - offline, devolve o cache com `isFromCache` verdadeiro;
     - sem cache, lança `offline`.
   - `HTTPChargerRepository(client:cache:)`:
     - lê `chargers` e `destinations` em paralelo (`async let`);
     - monta o `ChargerMap` com o `read_at` mais velho;
     - salva em `charger-map.json`, como as viagens, com `.completeFileProtection`;
     - offline, igual ao de viagens.
   - Testes:
     - o mapeamento;
     - o offline com e sem cache;
     - o tempo esgotado;
     - o 500;
     - a localização presente e ausente;
     - o cache da fase 1 sem `location` continua lido.

   Depende de: 1, 3. Verificação: `scripts/test.sh --affected`.
5. **Navegação e sessão:**
   - `AppSection` com `trips` ("Trips", `road.lanes`) e `map` ("Map", `map`) entre `charging` e `settings`;
   - `Route` passa a carregar um `enum` com `trip(Trip, cachedAt: Date?)` e o atalho `Route.trip(_:cachedAt:)`; o `init()` vazio sai;
   - `TaycanCompanionNavigation.opensReach: Bool`;
   - `SessionModel` com `trips: any TripRepository` e `chargers: any ChargerRepository`.
   - Testes:
     - a ordem e os símbolos das abas;
     - o `opensReach` ligado e consumido.

   Verificação: `scripts/test.sh --affected`.
6. **Feature Trips:**
   - `TripsModel` (`@MainActor @Observable`):
     - `repository`, `garage` e a seleção salva, como o `ChargingModel`;
     - `phase`, `reading`, `load()`, `refresh()` e `select(_:)`, que confere o id antes de publicar;
     - `summary`.
   - `TripsModel+Text`:
     - o resumo, as linhas, o rótulo do VoiceOver e os rodapés de offline e de erro;
     - as datas com "Today" e "Yesterday" pelo `Date.FormatStyle` relativo ao calendário, e a data curta com a hora nas outras;
     - distância e consumo pelo `FormatStyle` com `Locale.app`; o consumo com uma casa decimal e a unidade "kWh/100 km", ou "kWh/100 mi" quando a localidade usa milhas;
     - o detalhe, por `TripsModel.detail(_:cachedAt:locale:calendar:now:)`, estático, para o `TripDetailScreen` montar o texto sem o model;
     - a contagem de viagens numa chave só (`"%lld trips"`) com plural por variação.
   - Views:
     - `TripsScreen`: `AdaptiveList`, o `toolbarTitleMenu` dos carros, `refreshable` e `.task(id: selectedID)`;
     - `TripsSummarySection`, com o resumo combinado e o `Chart` (`BarMark` e `RuleMark`, cor `conceptPrimary` e a média tracejada em `conceptContrastHigh`, com `accessibilityChartDescriptor` em categorias pela data, que é única);
     - `TripsListSection`: as linhas abrem `open(model.route(for:), in: .trips)` pelo `@Environment(\.open)`;
     - `TripDetailScreen`;
     - `TripsStateViews`: o vazio e o erro.
   - Testes do model com repositório falso:
     - os textos en-US e de-DE (`20,6 kWh/100 km`);
     - en-GB e en-US com milhas;
     - vazio, erro, offline com e sem cache, troca de carro no meio da leitura e o rótulo do VoiceOver.

   Depende de: 1, 5. Verificação: `scripts/verify.sh --quick`.
7. **Feature Map:**
   - `MapModel` (`@MainActor @Observable`):
     - `chargers`, `garage` e a seleção do carro, como o `TripsModel`; trocar de carro só zera o `status`, e o `.task(id: selectedID)` da tela relê;
     - `phase`, `map: ChargerMap?` e `status: VehicleReading?`, lidos juntos; sem a posição do carro, a lista ordena por nome; se a leitura do carro falha, o `status` fica nulo e o resultado diz "Range unavailable";
     - `filter` (`all` ou `fastDC`) e `layout` (`map` ou `list`), com `list` forçado no offline;
     - `selectedCharger`;
     - `destination` e `estimate`;
     - `load()`, `refresh()`, `select(_:)`, `openReach()` e `filterSubtitle`.
   - `MapModel+Text`: as linhas e a folha (tipo, potência, distância, vagas, "80% in … here" pela curva com o teto, "Already above 80%"), os rodapés de exemplo, de offline, de erro e de filtro vazio, e os rótulos dos marcadores.
   - `MapModel+Reach`: a lista de destinos e o resultado de cada veredito, com o rodapé da reserva e o rótulo do cache.
   - Views:
     - `MapScreen`:
       - o botão "List" e "Map" só no compacto e nos tamanhos de acessibilidade, que usam uma coluna;
       - o filtro ativo em `navigationSubtitle`, `badge` e `accessibilityValue`;
       - o menu de filtro sem `.fill` (`line.3.horizontal.decrease`);
       - "Can I make it?" por `safeAreaInset(edge: .bottom)`;
       - com largura para o lado a lado, a lista e o mapa em metades iguais;
       - consome o `navigation.opensReach`.
     - `ChargerMapView`:
       - `Map(position:selection:)` com o `Marker` do carro, os dos carregadores e, no resultado, o destino e a parada;
       - a câmera muda com animação só sem Reduzir movimento.
     - `ChargerListView`.
     - `ChargerSheet`: `presentationDetents([.medium, .large])`, só `.large` nos tamanhos de acessibilidade, com "Open in Maps" por `MKMapItem(location:address:)` e `openInMaps()`.
     - `ReachSheet`, com a lista e o resultado na mesma pilha.
     - `ReachResultView`, com o veredito em `Label` de símbolo e texto e a cor de sucesso ou de aviso.
     - `MapStateViews`: a faixa de erro e o aviso do offline, num `AdaptiveRow` que empilha em AX.
   - Testes do model:
     - a ordem e o filtro;
     - o filtro vazio;
     - os textos da folha, com o Macan a 18% (25 min, 18 min e 5 h 22 min);
     - "Already above 80%";
     - cada veredito com a carga e o alcance do status;
     - offline forçando a lista;
     - erro com e sem cache;
     - `opensReach`;
     - de-DE;
     - os rótulos do VoiceOver.

   Depende de: 2, 4, 5. Verificação: `scripts/verify.sh --quick`.
8. **Ligar o app:**
   - `TaycanCompanionServices` cria o `HTTPTripRepository` e o `HTTPChargerRepository` sobre o mesmo `BFFClient` e o mesmo cache.
   - `TaycanCompanionWindow` e `TaycanCompanionApp` entregam os repositórios ao `SessionModel`.
   - `SectionScreen` monta o `TripsModel` e o `MapModel`, e o `RouteScreen` mostra o `TripDetailScreen`.
   - `DeepLink` trata:
     - `trips` e `map`;
     - `map` com o caminho `/reach`, que escolhe a aba e liga o `opensReach`.
   - Na Vehicle:
     - a seção "Can I make it?" abaixo do herói (`DisclosureLink` ou linha com indicador) abre `taycancompanion://map/reach` por `openURL`;
     - o rodapé do herói ganha "Range is the car's estimate.".
   - Na Charging: "Find a charger" no `ChargingUnpluggedView` abre `taycancompanion://map`.
   - Testes de `DeepLink`, da linha da Vehicle e da ordem das abas.

   Depende de: 6, 7. Verificação: `scripts/verify.sh --quick`.
9. **Textos nos 10 idiomas:**
   - `scripts/build.sh Debug ios` e `scripts/strings.sh`;
   - a tradução de cada chave nova em pt-BR, es, de, fr, it, ja, ko, zh-Hans e ru;
   - terminologia fixa (`localization.md`): "charger", "charging stop", "range", "consumption", "on arrival" e "reserve";
   - os nomes de lugar e de carregador vêm da fixture e não são traduzidos.

   Depende de: 8. Cobre: a linha dos textos. Verificação: `scripts/audit.sh` e `bin/audit`.
10. **ADR e constituição:**
    - o ADR 0009 em **Aceito** e no índice;
    - a regra 14 da constituição reescrita ("nenhum dado do app sai do aparelho; o mapa base vem da Apple pelo MapKit, sem nenhum dado do app"), com a linha "Revisada em" atualizada, no mesmo commit.

    Verificação: `grep -n "MapKit" docs/constitution.md`.
11. **Documentos e sincronia:**
    - README (Trips e Map no stack e no estado das fases);
    - `docs/architecture.md` (`FeatureTrips`, `FeatureMap` e os repositórios);
    - `docs/design-system.md` (marcadores, veredito e gráfico);
    - `docs/validation.md`, `docs/backlog.md` (preço da energia, várias paradas, Core Location e API real como itens), `docs/roadmap.md` e `CHANGELOG.md` (`Unreleased`);
    - o `spdd-sync` do canvas `TCC-001` pela `location` no status e pelo alcance que acompanha a carga, com o plano aprovado pelo Rafael;
    - `spdd/README.md`.

    Depende de: 1 a 10. Verificação: `grep -rn "FeatureMap" docs/architecture.md README.md`.
12. **Validação da fase e PR:**
    - `scripts/verify.sh --full` e `scripts/ui-test.sh` (as abas novas mudam a barra);
    - capturas pelo sim-monitor em `docs/evidence/TCC-003/`, reduzidas com `sips -Z 1200`:
      - Trips, o detalhe, o Map no mapa e na lista, a folha do carregador e os vereditos "Reachable", "Tight" e "Charging stop needed";
      - em claro, escuro e AX3;
      - a barra no AX5;
      - o dobrável aberto;
    - roteiros de VoiceOver, Reduzir movimento, offline e iPad em `docs/evidence/TCC-003/qa.md`, com "não executável aqui" no que pedir toque sem acesso;
    - `spdd-code-review` e `/byescaleira-workspace:review` juntos sobre o diff, com as correções pelo caminho certo;
    - PR para a `development` no modelo da skill `sdd` e merge depois dos checks e dos revisores.

    Depende de: 11. Cobre: as linhas visuais de Requirements, a do dobrável e iPad e a de acessibilidade.

## Norms

- **Constituição, regra 3:**
  - um target por feature;
  - a `FeatureTrips`, a `FeatureMap`, a `FeatureVehicle` e a `FeatureCharging` não se importam, nem importam o `TaycanCompanionData` ou o `TaycanCompanionMock`;
  - a navegação entre elas é só pelos links `taycancompanion://`, pelo `AppSection` e pelo `Route`;
  - os models são `@MainActor @Observable`, injetados por `@Environment(Tipo.self)`, com `@Bindable var model = model` dentro do `body`;
  - toda regra, cálculo, texto e formatação mora no model ou no domínio;
  - cada view tem uma seção.
- **Constituição, regra 4, e `code-style.md`:**
  - zero comentários e zero warnings no Swift 6 estrito;
  - nenhum `@unchecked Sendable`, `nonisolated(unsafe)` ou `@preconcurrency` novo;
  - nada de `DispatchQueue`, `Timer` nem `Task.detached`;
  - tokens do design system em vez de números soltos, inclusive no gráfico e nos marcadores.
- **Concorrência:**
  - entidades e DTOs são `Sendable`;
  - os repositórios são `Sendable` sem estado mutável;
  - o cache continua `actor`;
  - o `MapModel` confere o id do carro antes de publicar;
  - o `MKMapItem` só é criado na main actor, no toque.
- **Constituição, regra 5, ADR 0002, `design-components.md` e HIG de Maps:**
  - tokens `concept*` para toda cor, nos marcadores também;
  - nunca anel nem progresso circular. O veredito é texto e símbolo, sem medidor;
  - toolbar sem `.fill` (`road.lanes`, `map`, `line.3.horizontal.decrease`); o `bolt.fill` só nos marcadores;
  - o mapa sempre interativo;
  - rodapés que explicam;
  - `AdaptiveList` nas listas;
  - nada cruza a dobra (`adaptive-layout.md` §7.2.2).
- **`accessibility.md`:**
  - o resumo combinado num elemento, com o rótulo da definição de pronto;
  - o gráfico com `accessibilityChartDescriptor`;
  - um elemento por linha;
  - os marcadores com rótulo;
  - o veredito com símbolo e texto;
  - alvos de 44 pt;
  - AX5 sem corte;
  - Reduzir movimento na câmera e no gráfico.
- **Constituição, regra 6, e `localization.md`:**
  - `Text("Key")` nas telas e `String(appLocalized:)` nos models;
  - distância, energia, consumo, duração e hora por `FormatStyle` com `Locale.app`;
  - plurais por variação ("1 trip" e "8 trips");
  - 10 idiomas `translated`.
- **`testing.md`:**
  - Swift Testing, um alvo de teste por alvo;
  - relógio, calendário, fuso, pasta do cache e repositórios injetados;
  - cada teste com o próprio `MockBFF`;
  - nomes que dizem o cenário.
- **`architecture.md`, "Receita: adicionar uma feature":** `FeatureTrips` e `FeatureMap` no `Package.swift`, no `AppShell`, no `AppSection` e no `docs/architecture.md`, no mesmo commit.
- **Git e processo (constituição, regras 2 e 8):**
  - commits na `feature/tcc-003-trips-chargers`, cada um com `Canvas: spdd/prompt/TCC-003-202611301137-[Feat]-trips-chargers.md` no corpo;
  - a análise e este canvas no primeiro commit de código;
  - nada fora deste canvas; ideia nova vai para o `docs/backlog.md`.

## Safeguards

- **Funcional:**
  - **Números:**
    - o % na chegada e o alvo da parada ficam sempre entre 0 e 100;
    - a chegada mostrada é sempre arredondada para baixo, e o alvo e a duração para cima;
    - a Vehicle, o Map e a folha nunca usam cargas ou alcances diferentes da mesma leitura.
  - **Veredito:**
    - nunca aparece "Reachable" com menos de 10% na chegada;
    - nenhuma parada é sugerida se não se alcança com 10% de reserva;
    - nenhum plano tem mais de uma parada.
  - **Leituras:**
    - a resposta de um carro nunca aparece na tela de outro;
    - nenhuma falha abre alerta;
    - uma falha nunca apaga a lista na tela.
  - **Mapa e lista:** mostram sempre os mesmos carregadores, na mesma ordem e com o mesmo filtro.
- **Valores de produto desta demo:**
  - **Reserva:** 10%.
  - **Listas:** até 20 carregadores; viagens dos últimos 30 dias.
  - **Posição do carro:** 41.3917, 2.1649 ("Home · Eixample").
  - **Exemplos com o Taycan a 78% e 452 km:**
    - Sitges 70%;
    - Valencia 17%;
    - Madrid pela Zaragoza A-2 Fast, chegando a 25%, carregando até 65% de 7 a 10 min e chegando com 10%.
  - **Exemplos com o Macan a 18% e 98 km:**
    - Sitges 10%;
    - Montserrat 6%;
    - Girona `chargeFirst`.
  - **Tempos no Macan a 18%:**
    - 18% → 80% num DC de 150 kW: 23 a 27 min;
    - num de 300 kW: 18 min, o mesmo da fase 2.
  - **Consumo médio das fixtures:**
    - Taycan: 20,6 kWh/100 km;
    - Macan: 19,5 kWh/100 km.

    Faixa do WLTP publicado pela Porsche: 17,6 a 20,2 no Taycan 4S e 17,8 a 20,4 no Macan 4 Electric ([porsche.com](https://www.porsche.com/international/models/macan/macan-electric-models/macan-4-electric/)). Uso real um pouco acima, marcado como exemplo.
  - **Alcance:** acompanha a carga na proporção da fixture (452 km a 78%, 98 km a 18%).
- **Desempenho:**
  - o resultado do "Can I make it?" aparece em menos de 100 ms (cálculo local);
  - nenhum placeholder aparece numa releitura com dado na tela;
  - o build Debug iOS do CI não passa de 15 min.
- **Segurança e privacidade:**
  - nenhum pedido do app sai do aparelho: as rotas novas são do mesmo `MockBFF` de host `.invalid`;
  - o MapKit só baixa o mapa base;
  - nada de `MKLocalSearch`, `MKDirections`, `CLLocationManager` ou chave `NSLocation*`;
  - nenhum dado da pessoa é coletado, salvo ou logado;
  - o `PrivacyInfo.xcprivacy` não muda;
  - nenhum operador, marca ou logotipo real de rede de recarga, e nenhum asset da Porsche.
- **Integração e compatibilidade:**
  - não há versão publicada, então nada quebra para pessoas.
  - **QUEBRA** no repositório:
    - a barra passa a Vehicle, Charging, Trips, Map, Settings;
    - o `estimated_range_km` do status passa a acompanhar a carga simulada, com o mesmo valor da fixture na primeira abertura;
    - a regra 14 da constituição muda pelo ADR 0009.
  - As rotas novas são aditivas em `/api/v1`, e a `location` é opcional.
  - O cache da fase 1 continua lido sem migração.
  - A `ChargingCurve` sem teto dá os mesmos resultados, com os testes da fase 2 intactos.
- **Fora do escopo:**
  - Core Location e qualquer permissão;
  - API real de carregadores, `MKLocalSearch` e `MKDirections`;
  - rota desenhada, trânsito e altimetria;
  - mais de uma parada;
  - reserva ajustável;
  - preço, pagamento e reserva de carregador;
  - ocupação simulada mudando;
  - viagem criada pela demo;
  - widgets e Live Activity novos;
  - testes de snapshot (fase 4);
  - Mac e visionOS;
  - dependência nova;
  - o ícone do app.
