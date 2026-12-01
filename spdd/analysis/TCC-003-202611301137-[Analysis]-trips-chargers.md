# SPDD Analysis: Viagens e carregadores (fase 3)

## Original Requirement

Pedido do Rafael em 2026-11-30, depois do merge da fase 2 (PR #2):

> ok, pode seguir para fase 3

**Escopo desta fase** (do [roadmap](../../docs/roadmap.md), eixo "Viagens e carregadores"):
- viagens recentes com consumo;
- carregadores próximos no mapa (MapKit);
- "dá para chegar?" com o alcance atual.

O roadmap deixa para esta análise a escolha entre dados de exemplo e API pública. A tecnologia prevista é MapKit, Core Location (só com permissão) e API pública ou fixtures. Tamanho **M**.

Critérios de aceite, do roadmap, do brief ("onde carregar no caminho") e da constituição:
- a pessoa vê as viagens recentes de cada carro, com distância, energia e consumo;
- a pessoa vê os carregadores perto do carro num mapa e numa lista, com potência e disponibilidade;
- a pessoa escolhe um destino e vê se chega com a carga atual e, se não chega, onde parar e por quanto tempo;
- os números das três telas nunca discordam da Vehicle e da Charging;
- o CI fica verde e o projeto continua saindo do `project.yml`;
- zero warnings no Swift 6 estrito;
- Swift Testing na lógica nova;
- VoiceOver, Dynamic Type, Reduzir movimento e 10 idiomas, com uma alternativa em lista ao mapa.

## Domain Concept Identification

### Existing Concepts

- **Carro e ficha** (`Vehicle`, `VehicleSpec` em `TaycanCompanionDomain/Vehicle`): a bateria útil e as potências máximas AC e DC.
  - Taycan 4S: 97 kWh e 320 kW DC.
  - Macan 4 Electric: 95 kWh e 270 kW DC.
- **Estado do carro** (`VehicleStatus`): a carga, o alcance estimado (`estimatedRange`), a tomada e o odômetro.
  - Ainda não tem a posição do carro, que esta fase acrescenta como campo opcional.
  - O alcance é o do carro, e é ele que o "dá para chegar?" usa, para a resposta nunca discordar da Vehicle.
- **Curva de carga** (`ChargingCurve`): dá a potência e a duração por carregador (`ChargerKind`: casa AC ou rápido DC) e pela ficha.
  - No DC, usa sempre o máximo do carro.
  - Um carregador público de 150 kW limita a potência abaixo do máximo do Taycan. A curva ganha um teto opcional de potência, sem mudar o que a fase 2 calcula.
- **BFF simulado** (`MockBFF`, `MockBFFProtocol`, `ChargingSimulator`, fixtures em `TaycanCompanionMock/Resources/Fixtures`):
  - serve `/api/v1` com os cenários de rede (`NetworkScenario`);
  - guarda a simulação da carga em JSON.

  Ganha rotas só de leitura para viagens, carregadores e destinos.
- **Cliente e cache** (`BFFClient`, `VehicleSnapshotCache` no `TaycanCompanionData`): o mesmo cliente REST, os mesmos erros (`TaycanCompanionError`) e o mesmo cache em JSON para mostrar o último dado offline.
- **Seções e links** (`AppSection` com `vehicle`, `charging` e `settings`; `DeepLink` no `AppShell`): ganham as abas novas.
- **Composição** (`TaycanCompanionServices`): cria o BFF e os repositórios uma vez. Os repositórios novos entram ali.
- **Design system:**
  - componentes: `ProgressBar`, `Chip`, `StatusCircle`, `IconRow`, `TintedCard`, `SegmentedBar`, `AdaptiveList`, `EmptyStateView`, `MissingDataView`;
  - tokens `concept*`.
- **Projeto:** `project.yml` com o app, a extensão e os testes de interface. O `InfoPlist.xcstrings` já existe, e o `PrivacyInfo.xcprivacy` declara só `UserDefaults` e a data de arquivo.

### New Concepts Required

- **Viagem** (`Trip`): uma viagem passada de um carro, com:
  - a data e a hora de início e fim;
  - os nomes da origem e do destino;
  - a distância, a energia gasta e a velocidade média.

  O consumo em kWh/100 km é calculado, nunca guardado.
- **Resumo das viagens** (`TripSummary`): a distância total e o consumo médio das viagens da lista, ponderado pela distância.
- **Posição do carro** (`VehicleLocation`): coordenada e um nome curto ("Home · Eixample"), vinda do estado do carro.
- **Carregador público** (`PublicCharger`), com:
  - nome, operador de exemplo e coordenada;
  - tipo (rápido DC ou AC de destino) e a potência máxima em kW;
  - os conectores (CCS2, Type 2);
  - as vagas livres e totais, e a hora da leitura.
- **Destino** (`Destination`): um lugar de exemplo com:
  - o nome e a coordenada;
  - a distância por estrada a partir do carro;
  - os carregadores rápidos no caminho, cada um com a distância desde a saída.
- **Alcance até o destino** (`ReachabilityEstimate`), regra pura do domínio e testada:
  - o veredito: chega, chega no limite (menos de 10% na chegada) ou precisa parar;
  - o % e o alcance na chegada;
  - a parada sugerida, quando precisa (`ChargeStop`): o carregador, até que % carregar e por quanto tempo, pela curva com o teto do carregador.
- **Repositórios** (protocolos do domínio, HTTP no `TaycanCompanionData`, com o mesmo cache e os mesmos erros):
  - `TripRepository`: lê as viagens de um carro;
  - `ChargerRepository`: lê os carregadores e os destinos.
- **Rotas novas do BFF**, todas `GET` em `/api/v1`:
  - `/vehicles/{id}/trips`;
  - `/chargers`;
  - `/destinations`.

  O `/vehicles/{id}/status` ganha o campo opcional `location`.
- **Feature Trips** (`FeatureTrips`, model `TripsModel`): a aba com o resumo e a lista de viagens, e o detalhe da viagem.
- **Feature Map** (`FeatureMap`, model `MapModel`):
  - a aba com o mapa e a lista dos carregadores;
  - o filtro;
  - a folha do carregador;
  - o "Can I make it?".

### Key Business Rules

- **Consumo da viagem:** energia ÷ distância × 100, em kWh/100 km, formatado pela localidade.
  - Distância zero não tem consumo ("Unavailable").
  - A unidade de distância segue a localidade (km ou mi), como na Vehicle.
- **Resumo:** as viagens dos últimos 30 dias, do mais recente para o mais antigo. O consumo médio é a energia total ÷ a distância total.
- **Carregadores perto do carro:**
  - ordenados pela distância em linha reta até o carro;
  - mostra até 20;
  - o filtro "Fast (DC)" ou "All" muda o mapa e a lista juntos.
- **Tempo até 80% num carregador:**
  - a curva da fase 2 com o teto `min(potência do carregador, máximo do carro)`;
  - a partir da carga atual do carro selecionado;
  - já acima de 80%: "Already above 80%".
- **"Dá para chegar?":**
  - usa o alcance estimado do carro, o mesmo da Vehicle. O % na chegada = carga atual × (1 − distância ÷ alcance);
  - **Chega:** 10% ou mais na chegada ("Reachable · 24% on arrival");
  - **No limite:** entre 0% e 10% ("Tight · 6% on arrival"), com ícone além da cor;
  - **Precisa parar:** abaixo de 0%.
    - A parada é o carregador mais distante no caminho que ainda se alcança com 10% de reserva.
    - Carregar até o % que leva ao destino com 10% na chegada, no mínimo 20% e no máximo 100%.
    - O tempo vem da curva com o teto do carregador.
  - **Mais de uma parada:** "Needs more than one stop", sem plano; o planejador de várias paradas fica fora desta fase.
- **Exemplos** (Taycan com 78% e 452 km de alcance):
  - **Sitges**, cerca de 40 km: chega com cerca de 71%.
  - **Valência**, cerca de 350 km: chega com cerca de 18%.
  - **Madri**, cerca de 620 km: precisa parar. Os números exatos ficam nos Safeguards do canvas, com teste.
- **As abas nunca discordam:**
  - a carga e o alcance vêm do mesmo estado do carro que a Vehicle lê;
  - durante uma carga simulada, eles mudam juntos.
- **Os dados são de exemplo:** o rodapé da lista e do resultado diz "Sample chargers and destinations for this demo."

## Strategic Approach

### Solution Direction

O BFF simulado ganha viagens, carregadores e destinos de exemplo em fixtures, servidos por rotas `GET`. O estado do carro ganha a posição.

Duas abas novas leem esses dados pelos mesmos cliente, cache e erros da fase 1:
- **Trips:** o resumo e a lista de viagens com consumo.
- **Map:** os carregadores perto do carro no MapKit e numa lista, a folha do carregador com o tempo até 80% pela curva da fase 2, e o "Can I make it?" com a lista de destinos.

A regra do alcance até o destino e a escolha da parada ficam no domínio, puras e testadas. O mapa só mostra, e a mesma informação existe na lista para VoiceOver e para o modo offline.

### Experience Map

Do agente `ux-designer` (2026-11-30), revisto com as decisões desta análise. As células que ele deixou "sem regra" foram preenchidas por uma decisão registrada em Key Design Decisions, que fica citada na célula.

**Referência de mercado:** pendente (`design-principles.md` §4). Nenhum relatório de pesquisa chegou ao agente. Antes do canvas, uma pesquisa curta cita as referências do mapa de carregadores e do planejador nas Approach: My Porsche, ABRP, Chargemap e a HIG de Maps. As telas não copiam nenhum layout.

**Jornada.**
- **Entrada:**
  - as abas Trips e Map;
  - os links `taycancompanion://trips` e `taycancompanion://map`;
  - o alcance no herói da Vehicle, que hoje não leva a lugar nenhum;
  - a Charging com o carro desconectado ("Find a charger").
- **Objetivo:** "quero saber se chego ao destino e, se não chegar, onde carregar no caminho".
- **Fim:**
  - a pessoa vê "Reachable · 24% on arrival" ou "Stop at <carregador> · 18 min", e o resultado cabe numa tela;
  - ela volta ao Map ou à Vehicle sem perder o destino escolhido (`ux.md` §2.1, último estado).

**Fluxos.**

| Fluxo | Passo | Tela | O que a pessoa faz | Saída |
| --- | --- | --- | --- | --- |
| A. Ver viagens | 1 | Trips | Abre a aba | O resumo (consumo médio e distância) no topo, o gráfico e uma linha por viagem |
| | 2 | Trips | Toca numa viagem | O detalhe: distância, duração, energia, consumo e a carga no início e no fim |
| | 3 | Detalhe | Volta | A lista na mesma posição de rolagem. É só leitura: nada a desfazer nem a confirmar |
| B. Achar carregador | 1 | Map | Abre a aba | O mapa centrado no carro, com os carregadores |
| | 2 | Map | Troca entre "Fast (DC)" e "All", ou entre "Map" e "List" | O filtro vale no mapa e na lista ao mesmo tempo |
| | 3 | Map ou List | Toca num carregador | A folha com a potência, os conectores, as vagas livres e "80% in 21 min here" |
| | 4 | Folha | Fecha (arrasta ou "Done"), ou toca "Open in Maps" | Volta ao mapa com a seleção limpa, ou abre o Mapas da Apple |
| C. Dá para chegar? | 1 | Map | Toca "Can I make it?" | A folha com os destinos de exemplo e a distância de cada um |
| | 2 | Escolha | Toca num destino | O resultado: o veredito, o % na chegada e a reserva de 10% dita no rodapé. O destino e a parada aparecem no mapa |
| | 3 | Resultado | Se precisa parar, toca na parada sugerida | A folha do carregador, com o tempo de carga até o % do plano |
| | 4 | Resultado | "Change destination", ou fecha | Fechar limpa o destino. Não há ação destrutiva nesta fase |

**Matriz de estados.** A coluna Limite do Pro é "não se aplica: não há Pro" em todas as linhas (ADR 0004).

| Tela | Conteúdo | Parcial | Vazio | Carregando | Erro | Sem permissão | Offline | Limite do Pro |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Trips (lista) | O resumo no topo: o consumo médio e a distância dos últimos 30 dias. O gráfico de barras e as viagens da mais nova para a mais velha; cada linha tem a data, a rota, a distância e o consumo (`ux.md` §2.1; `AdaptiveList`) | Viagem sem distância: "Unavailable" no consumo da linha (§2.2), como as linhas da Vehicle (`VehicleModel+Text.swift:19`) | Carro sem viagens no período: `EmptyStateView` "No trips in the last 30 days", com uma linha de exemplo e o rodapé que diz que as viagens aparecem depois de dirigir. Não há ação que crie viagem na demo (§2.3, primeiro uso) | Placeholder `redacted(reason: .placeholder)` na forma da lista, como na Vehicle (§2.4; `VehicleScreen.swift:45`) | Sem leitura nem cache: "Couldn't reach your car" com "Try Again", como na Charging (`ChargingStateViews.swift`; §2.5). Com cache, a lista fica e o erro vai para o rodapé (§2.2) | não se aplica: não usa dado da pessoa | Cache rotulado com a hora ("Last updated 10:42"), sem alerta (§2.7) | não se aplica |
| Detalhe da viagem | Distância, duração, energia, consumo e a carga no início e no fim (§2.1) | Campo sem leitura: "Unavailable" na linha (§2.2) | não se aplica: o detalhe só existe com uma viagem | não se aplica: o detalhe usa a viagem já lida pela lista | não se aplica: não há nova leitura | não se aplica: sem dado da pessoa | O mesmo rótulo de cache da lista (§2.7) | não se aplica |
| Map (mapa) | O mapa centrado no carro, um pino por carregador (o símbolo e a cor dizem DC ou AC, com rótulo do VoiceOver), o carro, o filtro, o seletor "Map" e "List" e "Can I make it?" (§2.1) | Carregador sem vagas lidas: o pino fica, e a folha diz "Unavailable" (§2.2) | Filtro sem resultado: o mapa fica, a contagem vai a zero e o rodapé diz por quê, com "All" para limpar (§2.3, sem resultado) | O mapa aparece na hora, centrado no carro. Os pinos entram quando a leitura chega; de 1 a 10 s, um indicador indeterminado só na barra do filtro (§2.4, um módulo) | BFF falhou sem cache: uma faixa "Couldn't load chargers" com "Try Again" sobre o mapa, que nunca troca a tela (§2.2, §2.5) | não se aplica na opção recomendada, sem Core Location (Key Design Decisions). Na outra opção, vale a última linha desta matriz | Os blocos do mapa vêm da Apple. Sem rede, a aba abre na lista com "The map needs a connection. Showing the list.", e os pinos do cache continuam (§2.7). O comportamento exato do MapKit sem rede é conferido no aparelho | não se aplica |
| Map (lista) | Os mesmos carregadores em lista, na mesma ordem e com o mesmo filtro: nome, tipo, potência, distância até o carro e vagas. É a alternativa para o VoiceOver e para o offline (decisão "Alternativa ao mapa") | "Unavailable" nas vagas, igual ao mapa (§2.2) | Igual ao mapa filtrado (§2.3) | Placeholder na forma da lista (§2.4) | "Couldn't load chargers" com "Try Again"; com cache, o erro vai para o rodapé (§2.5) | Igual ao mapa | Sempre disponível, porque não depende dos blocos do mapa. Cache rotulado (§2.7) | não se aplica |
| Folha do carregador | Nome, operador de exemplo, chip "Fast (DC)" ou "AC", potência, conectores, vagas livres com a hora da leitura, distância até o carro, "80% in 21 min here" pela curva com o teto do carregador, e "Open in Maps" (§2.1) | Sem vagas lidas ou sem carga do carro: "Unavailable" no lugar (§2.2). Já acima de 80%: "Already above 80%" | não se aplica: a folha só abre com um carregador | Estimativa local, abaixo de 1 s: nada (§2.4) | não se aplica: a folha usa o carregador já lido | não se aplica: sem dado da pessoa | O rótulo de cache, com a hora das vagas (§2.7) | não se aplica |
| Can I make it? (escolha) | Os destinos de exemplo, com a distância por estrada até cada um; um toque escolhe (§2.1). O rodapé diz que os destinos são de exemplo | não se aplica: os destinos vêm completos na mesma leitura | Sem destinos na resposta: `EmptyStateView` "No sample destinations" (§2.3) | Placeholder da lista, junto com a leitura dos carregadores (§2.4) | Igual ao Map: "Try Again" (§2.5) | não se aplica: não usa localização | Cache rotulado (§2.7) | não se aplica |
| Can I make it? (resultado) | O veredito com ícone além da cor: "Reachable · 24% on arrival", "Tight · 6% on arrival" ou "Charging stop needed". Na parada: o carregador, "Charge to 62% · 18 min" e o % no destino. O rodapé explica a reserva de 10% e que o alcance é o estimado pelo carro, o mesmo da Vehicle (§2.1) | Carga ou alcance sem leitura: "Unavailable" no lugar do cálculo, com "Try Again" (§2.2) | não se aplica: o resultado só existe com um destino escolhido | Cálculo local: nada (§2.4) | Sem parada que resolva: "Needs more than one stop" ou "No fast charger on the way", com "Change destination" como saída (§2.5) | não se aplica: sem dado da pessoa | O cálculo usa o último alcance do cache, rotulado com a hora (§2.7) | não se aplica |
| Vehicle (muda) | O herói e os chips como hoje. Logo abaixo do herói, uma linha "Can I make it?" abre o Map nessa folha, sem repetir o número. O rodapé do herói diz que o alcance é estimado. A linha da carga continua (§2.1) | Igual à fase 1 | não se aplica | Igual à fase 1 | Igual à fase 1 | não se aplica | Igual à fase 1 | não se aplica |
| Charging, desconectado (muda) | "Plug in to charge" ganha "Find a charger", que abre o Map (crítica abaixo) | Igual à fase 2 | Igual à fase 2 | Igual à fase 2 | Igual à fase 2 | não se aplica | Igual à fase 2 | não se aplica |
| Map, sem permissão de localização (só na opção com Core Location) | Pedido ao tocar "Show my location", nunca na abertura, com uma explicação antes do alerta do sistema (§2.6). Com permissão: o pino da pessoa e a distância até ela | Só a posição aproximada: o mapa a usa sem insistir (§2.6) | não se aplica | Esperando a posição: o mapa fica no carro (§2.4) | Posição não resolvida: segue no carro, sem alerta (§2.5) | Negada: o mapa continua no carro, e o rodapé diz "Location is off. Turn it on in Settings › Taycan Companion Concept.", sem pedir de novo (§2.6) | não se aplica: o GPS não usa rede | não se aplica |

**Por plataforma.**
- **iPhone:** uma coluna. O Map é o mapa em tela cheia com folhas de detalhe e de escolha.
  - Dobrável fechado: igual.
  - Aberto ou meio aberto: a lista de um lado e o mapa do outro, divididos na dobra. Nenhuma folha, botão ou pino de leitura cruza a dobra (`adaptive-layout.md` §7.2.2).
- **iPad:**
  - Trips com a lista e o detalhe lado a lado.
  - Map com a lista na coluna lateral e o mapa no detalhe, e as folhas como popover ou folha média.
  - Funciona em todas as orientações, em Split View e em Slide Over (`adaptive-layout.md` §7.2).

**Crítica da versão atual.**

| Defeito | Onde | Problema |
| --- | --- | --- |
| Beco sem saída | `VehicleHero.swift:21` | O "Estimated range" é o dado de que mais se precisa, e não leva a ação nenhuma |
| Estado que pode mentir | `VehicleHero.swift:21`, `VehicleModel+Text.swift:39` | O alcance é uma estimativa única. Sem explicação, o resultado do "Can I make it?" pareceria contradizê-lo. O rodapé do herói só fala da atualização |
| Beco sem saída | `ChargingStateViews.swift:29-41` | Desconectado, "Plug in to charge" não oferece caminho para achar um carregador |

A direção responde a cada um:
- o alcance leva ao "Can I make it?";
- o rodapé do herói e o do resultado explicam a mesma estimativa;
- o estado desconectado ganha "Find a charger".

**O que o agente não sabia, resolvido aqui:**
- **Contrato:** a posição do carro, os carregadores e os destinos entram no BFF por rotas novas, e o ADR 0009 complementa o 0005.
- **Distância:** é a distância por estrada da fixture, não a linha reta.
- **Alcance:** é o estimado pelo carro, não a média das viagens.
- **Viagens na demo:** as fixtures trazem as viagens dos dois carros. O vazio só aparece se o BFF não mandar nenhuma.
- **No aparelho:** o MapKit sem rede e o dobrável meio aberto ficam para o QA.

### Key Design Decisions

| Decisão | Escolha | Trade-off | Porta |
| --- | --- | --- | --- |
| Fonte dos carregadores e destinos | Fixtures no BFF simulado, com nomes e operadores de exemplo e posições na região de Barcelona. O MapKit só desenha o mapa base. ADR 0009 novo; a regra 14 da constituição passa a dizer que nenhum dado do app sai do aparelho, e que só o mapa base vem da Apple | Determinístico, offline e sem chave. Mostra o mesmo contrato REST. Não é dado real de carregador | pergunta |
| Localização da pessoa | O mapa centra no carro, com a posição vinda do BFF, sem Core Location nem pedido de permissão | Sem dado da pessoa e sem tela de permissão; perde o "carregadores perto de mim" | pergunta |
| Onde ficam as telas | Duas abas novas entre Charging e Settings: "Trips" (`road.lanes`) e "Map" (`map`), com `taycancompanion://trips` e `taycancompanion://map` | Cinco abas, o máximo da barra no iPhone. No iPad, a barra lateral | veto |
| "Can I make it?" | Dentro da aba Map: escolher um destino de uma lista de exemplo, ver o resultado e a rota até a parada sugerida no mapa | Sem busca de endereço (MKLocalSearch mandaria o texto para a Apple). A lista mostra os casos chega, no limite e precisa parar | veto |
| Ligações das abas existentes | Uma linha "Can I make it?" logo abaixo do herói da Vehicle (o herói continua um elemento só para o VoiceOver), e a Charging desconectada ganha "Find a charger", os dois abrindo o Map. O rodapé do herói diz que o alcance é estimado | Fecha os dois becos sem saída da crítica. Muda duas telas aprovadas nas fases 1 e 2 | veto |
| Alcance usado | O alcance estimado do carro, o mesmo da Vehicle, proporcional à carga | Nunca discorda da Vehicle. Não usa o consumo das viagens nem a altimetria | veto |
| Parada sugerida | Uma parada no máximo, no carregador mais distante alcançável, carregando até 10% de reserva no destino (mínimo 20%) | Simples e explicável. Viagens de duas paradas dizem "Needs more than one stop" | veto |
| Teto de potência na curva | `ChargingCurve` ganha um teto opcional; sem teto, o resultado da fase 2 é o mesmo | Reaproveita a curva testada. Muda a assinatura pública de forma compatível | veto |
| Alternativa ao mapa | Um seletor "Map" e "List" na aba, com a mesma ordem e os mesmos filtros | Acessível e útil offline; um controle a mais | veto |
| Disponibilidade das vagas | Fixa nas fixtures, com a hora da leitura | Não simula ocupação mudando. Mostra o dado velho e o offline | reversível |
| Período das viagens | Os últimos 30 dias, até 20 viagens por carro | Lista curta e legível. Sem paginação | reversível |
| Gráfico de consumo | Uma barra por viagem no resumo (Swift Charts, `BarMark`), com o consumo médio em linha | Mostra o consumo de relance. Pede o gráfico acessível (`accessibilityChartDescriptor`) | reversível |
| Abrir no Mapas | "Open in Maps" no carregador, com `MKMapItem.openInMaps` | É um gesto da pessoa e sai do app. Nenhum dado do app vai junto, só a coordenada do carregador | reversível |
| Preço por kWh | Fora desta fase | Dado de dinheiro sem fonte; fica no backlog | reversível |

### Alternatives Considered

- **API pública de carregadores ([Open Charge Map](https://openchargemap.org/site/develop/api)):**
  - Dado real e atualizado.
  - Pede chave, manda a região consultada para um terceiro e tem licença de atribuição (CC BY 4.0).
  - Quebra o "nada sai do aparelho" da constituição.
  - A resposta muda a cada leitura, e os testes deixam de ser determinísticos.
  - Fica como alternativa documentada no ADR 0009.
- **Core Location com permissão "quando em uso":**
  - Mostra os carregadores perto da pessoa e o estado "sem permissão" da matriz.
  - Coleta um dado da pessoa (a constituição diz que não há dado da pessoa) e pede o texto do pedido em 10 idiomas.
  - Num companion de carro, a referência é o carro, não o telefone.
- **Busca de destino por endereço (`MKLocalSearch` e `MKDirections`):**
  - Rota e distância reais.
  - Manda o texto e a rota para a Apple, depende de rede, e o resultado muda com o trânsito, o que tira o determinismo.
- **Uma aba só ("Trips" com o mapa dentro):** quatro abas, mas o mapa precisa de tela cheia e de um destino estável para o link. A lista de viagens ficaria abaixo de um mapa.
- **Alcance pelo consumo médio das viagens:** liga as duas abas, mas discordaria do alcance da Vehicle.

## Risk & Gap Analysis

| Critério de aceite | Coberto pela direção? | Lacuna ou risco |
| --- | --- | --- |
| Viagens recentes com distância, energia e consumo | sim | Os números são de exemplo. As fixtures ficam coerentes com a ficha e o odômetro, conferido em teste |
| Carregadores perto do carro no mapa e na lista | sim | O mapa base precisa de rede (tiles da Apple). Offline, a lista e o cache seguem, e o mapa avisa |
| "Dá para chegar?" e a parada | sim | A distância por estrada é da fixture, não de uma rota calculada. O rodapé diz que é exemplo |
| As abas nunca discordam | sim | O alcance e a carga vêm do estado do carro. Durante uma carga simulada, a aba Map relê ao voltar à tela |
| CI verde pelo `project.yml` | sim | Dois alvos novos no pacote. O MapKit e o Swift Charts são do sistema, sem dependência nova |
| Zero warnings no Swift 6 estrito | sim | `MKMapItem` e o `Map` do SwiftUI na main actor. Os tipos do domínio são `Sendable` |
| Swift Testing na lógica nova | sim | Consumo, resumo, ordenação, filtro, alcance e parada, com relógio e fixtures |
| VoiceOver, Dynamic Type, Reduzir movimento e 10 idiomas | sim | O mapa é pouco acessível com o VoiceOver: a lista é a alternativa, e cada anotação tem rótulo. O gráfico leva `accessibilityChartDescriptor` |

- **Riscos:**
  - **Cinco abas:**
    - a barra do iPhone mostra cinco abas sem "More";
    - nos tamanhos de acessibilidade, os rótulos encurtam ou somem;
    - conferir no AX5 e no dobrável fechado.
  - **Mapa e dobra:** com o dobrável aberto, o mapa não pode atravessar a dobra.
    - A aba divide a lista e o mapa na dobra, como as outras abas dividem a raiz e a rota.
    - No iPad, a lista fica na coluna lateral.
  - **Mapa sem rede:** o MapKit mostra a grade sem tiles. A aba troca sozinha para a lista e avisa, sem tela de erro.
  - **Dado velho:** a disponibilidade tem hora de leitura. O cache offline mostra a lista com "Last updated 10:42", como a Vehicle.
  - **Reduzir movimento:** a câmera do mapa troca sem animação, e o gráfico não anima a entrada das barras.
  - **Prova visual:** o mapa, a folha e as cinco abas pedem o toque no simulador ou o iPhone. Sem isso, a interação fica em "não executável aqui", como nas fases 1 e 2.
- **Lacunas:**
  - A fonte dos dados e a localização da pessoa foram decididas pelo Rafael em 2026-11-30: fixtures no BFF (ADR 0009) e o mapa centrado no carro, sem Core Location. A linha "sem permissão" da matriz fica fora do canvas.
  - **Referência de mercado:** está pendente. Uma pesquisa curta antes do canvas cita, em Approach, o mapa de carregadores e o planejador do My Porsche, do ABRP e do Chargemap, e a HIG de Maps.
  - Os consumos de exemplo das viagens são calibrados contra o WLTP publicado pela Porsche, conferidos na geração e marcados como exemplo.
- **Quebra:**
  - **Pessoas:** nenhuma, porque não há versão publicada.
  - **Repositório:**
    - a barra passa a ter Vehicle, Charging, Trips, Map e Settings;
    - o `/vehicles/{id}/status` ganha `location` opcional, e a fase 1 continua decodificando sem ele;
    - a `ChargingCurve` ganha um parâmetro opcional;
    - a regra 14 da constituição é reescrita pelo ADR 0009, se aceito.
