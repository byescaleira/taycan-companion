## Requirements

Quem avalia o Rafael abre o repositório e quer ver, em poucos minutos:
- o app;
- como ele é testado;
- que o CI protege cada PR.

Quem usa o app quer que ele funcione com o VoiceOver, no maior tamanho de texto e no iPad.

Esta fase fecha a 1.0 da demo:
- **snapshots** das telas nos estados principais, comparados no CI;
- **testes de interface** dos fluxos principais, rodados no CI;
- a **auditoria automática de acessibilidade** de cada aba, com as correções;
- a **passada manual** dos roteiros que ficaram sem prova nas fases 1 a 3;
- o **ícone próprio**;
- o **"What's New"** da `1.0.0`;
- as **capturas no README** e a seção de testes;
- o **`CHANGELOG.md`** com as entradas da `1.0.0` em `Unreleased`, datadas só com a tag;
- as **correções que a auditoria achou**, listadas em Approach.
- a decisão **sem Fastlane**, escrita (ADR 0011).

Fica de fora desta fase:
- o merge na `main` e a tag `v1.0.0`, pedidos ao Rafael no fim, depois do PR (parada 5);
- snapshots da Live Activity e do mapa do MapKit;
- Fastlane;
- tela, fluxo ou dado novo;
- Mac e visionOS;
- o 11.º idioma;
- o iPhone físico, que é do Rafael.

### Definição de pronto

#### Snapshots

Valores fixos para todos os snapshots:
- **Data:** 30/11/2026 às 10:00, fuso `America/New_York`.
- **Locale:** `en_US@measure=metric`.
- **Aparelho de referência:** iPhone 17 Pro, com o runtime iOS 26 do CI (ADR 0010).
- **Tamanho:** iPhone em 402 × 874 pt, na escala 3x do aparelho de referência. O iPad fica com as capturas reais do job de UI, porque a captura sem app hospedeiro desenha o iPad em escala errada.
- **Dados:** os mesmos fixtures do BFF simulado, com latência zero.

Cenários:

- **Comparação.**
  - **Given** uma referência gravada em `__Snapshots__`
  - **When** `scripts/test.sh` roda no aparelho de referência e a tela desenha igual
  - **Then** o teste passa.
  - **Given** uma mudança que altera um pixel além da tolerância (`precision` 0,99, `perceptualPrecision` 0,98) **When** o teste roda **Then** ele falha e anexa a referência, a imagem nova e o diff ao `.xcresult`.
- **Fora do aparelho de referência.**
  - **Given** o `scripts/test.sh` no iPhone Duo com iOS 27 da máquina do Rafael
  - **When** a suíte de snapshot roda
  - **Then** ela é pulada com o motivo "Snapshots run on the reference simulator: iPhone 17 Pro, iOS 26.5". A máquina do Rafael nunca ganha runtime nem simulador novo para os snapshots.
  - **Given** o CI com `TEST_RUNNER_TAYCANCOMPANION_SNAPSHOTS=required` **When** o aparelho não é o de referência **Then** a suíte falha com o mesmo motivo, em vez de pular.
- **Gravação, pelo CI.**
  - **Given** uma tela mudada de propósito e a branch no GitHub
  - **When** o agente dispara o workflow "CI" pela `workflow_dispatch` com `record_snapshots: true`
  - **Then** o job grava as referências no aparelho de referência e sobe a pasta `__Snapshots__` como artefato `snapshot-references`, por 14 dias, sem falhar por causa da gravação.
  - **When** o agente roda `scripts/snapshot.sh --download <run-id>` **Then** o script baixa o artefato com o `gh`, copia as referências para `TaycanCompanionKit/Tests/TaycanCompanionSnapshotTests/__Snapshots__/` e lista os arquivos mudados, para o commit.
  - **Given** o script sem o `<run-id>` ou sem o artefato **When** ele roda **Then** ele para com a mensagem do que falta e não copia nada.
- **Vehicle** (as células da matriz de `TCC-001`, com as mudanças de `TCC-002` e `TCC-003`):
  - **Conteúdo:** o Taycan 4S a 78% e 452 km, lido 5 min antes da hora da tela, com o herói, "Can I make it?", a linha da carga e os detalhes. Em claro, escuro e AX3.
  - **Parcial:** a mesma leitura, com a tela 3 h depois, mostra "Last reading 3 h ago" e "Refresh".
  - **Carregando:** o placeholder no cenário "Slow", sem leitura salva.
  - **Erro:** "Couldn't reach your car" com "Try Again", no cenário "Server error", sem leitura salva.
  - **Offline:** "Offline. Showing the reading from 9:55 AM", com a leitura salva e o cenário "Offline".
- **Charging** (as células de `TCC-002` e `TCC-003`):
  - **Carregando:** o Taycan carregando no carregador de casa, com o herói, a barra até 80%, o tempo até o limite e "Stop charging". Em claro, escuro e AX3.
  - **Conectado parado:** "Start charging", o limite e a programação "Ready by 7:30 AM · 80%".
  - **Desconectado:** o Macan com "Plug in to charge" e "Find a charger".
  - **Concluída:** "Charged to 80%" depois de avançar o relógio na velocidade rápida.
  - **Interrompida:** "Charging stopped. The car was unplugged."
  - **Folha Schedule:** 7:30 AM, 80% e a estimativa.
  - **Carregando a tela, erro e offline:** no padrão da Vehicle.
- **Trips** (as células de `TCC-003`):
  - **Conteúdo:** o Taycan com "20.6 kWh/100 km", "448 km · 8 trips", o gráfico e as viagens. Em claro, escuro e AX3.
  - **Parcial:** o Macan com "15.3 km · Unavailable".
  - **Vazio:** "No trips in the last 30 days".
  - **Carregando, erro e offline:** no padrão da Vehicle.
  - **Detalhe:** "Home → Office" com distância, duração, energia, consumo e bateria.
- **Map**, sempre em lista (o mapa do MapKit fica fora, ADR 0010):
  - **Lista:** os carregadores do Taycan na ordem da distância, de Port Vell 2.2 km a Badalona com "Unavailable". Em claro, escuro e AX3.
  - **Filtro vazio:** o "Fast (DC)" sem resultado, com "All".
  - **Carregando, erro e offline:** o erro é "Couldn't load chargers" com "Try Again". O offline é "The map needs a connection. Showing the list." com a hora do cache.
  - **Folhas:**
    - o carregador "Diagonal Mar Fast", com "80% in 2 min here";
    - os 7 destinos;
    - o resultado de Madrid ("Charging stop needed", Zaragoza A-2 Fast, "Charge to 65% · 9 min");
    - o resultado de Valencia ("Reachable · 17%").
- **Settings:**
  - a raiz;
  - Sobre, com o aviso "Unofficial concept made for a job interview, not affiliated with Porsche.";
  - o "What's New" da `1.0.0`.
- **Contagem:** 43 referências, em PNG 3x, cerca de 9 MB (no máximo 15 MB).
- **Limitação conhecida:** no iOS 26.5, a captura sem app hospedeiro desenha o título e os botões da barra sem a vibrância do vidro, mais claros que na tela real. A comparação continua valendo para o conteúdo.

#### Testes de interface e auditoria

- **Cenário de teste.**
  - **Given** um build Debug aberto com `-taycancompanion.test.reset YES`
  - **When** o app começa
  - **Then** ele apaga a simulação da carga, o cache, o carro escolhido e o link de depuração salvo (`taycancompanion.developer.openURL`) antes da primeira leitura, e abre como na primeira vez.
  - **Given** `-taycancompanion.test.network offline` (também `normal`, `slow` e `serverError`) **When** o app começa **Then** o BFF usa esse modo desde a primeira leitura.
  - **Given** `-taycancompanion.test.speed fast` **When** o app começa **Then** a carga simulada usa a velocidade rápida.
  - **Given** um valor desconhecido **When** o app começa **Then** ele é ignorado e vale o padrão.
  - **Given** o build Release **When** ele é aberto com os mesmos argumentos **Then** nada muda, e o binário Release não contém a cadeia `taycancompanion.test`.
- **Abas** (`LaunchTests`, já existe): as cinco abas aparecem e Settings abre.
- **Troca de carro.**
  - **Given** o app limpo no Taycan 4S
  - **When** o teste toca o título e escolhe "Macan 4 Electric"
  - **Then** o título passa a "Macan 4 Electric", e a escolha vale ao abrir Charging.
- **Carga.**
  - **Given** o app limpo, a velocidade rápida e o Taycan conectado em casa
  - **When** o teste toca "Start charging"
  - **Then** aparece "Stop charging" em até 10 s.
  - **When** toca "Stop charging" **Then** "Start charging" volta em até 10 s.
- **Mapa.**
  - **Given** o app limpo
  - **When** o teste abre Map, toca "List", toca "Glòries Fast Hub" e fecha a folha
  - **Then** a folha mostrou "Fast (DC)".
  - **When** toca "Can I make it?" e "Madrid" **Then** aparece "Charging stop needed" e "Zaragoza A-2 Fast".
- **Viagens.**
  - **Given** o app limpo
  - **When** o teste abre Trips e toca a primeira viagem
  - **Then** o detalhe mostra "Home → Office" e "Distance", e voltar mostra a lista.
- **Offline.**
  - **Given** uma primeira abertura normal, que salva o cache
  - **When** o app reabre com `-taycancompanion.test.network offline`, sem `reset`
  - **Then** a Vehicle mostra o rótulo "Offline. Showing the reading from".
  - **Given** `reset` e `offline` juntos **When** o app abre **Then** a Vehicle mostra "Couldn't reach your car" e "Try Again".
- **Auditoria de acessibilidade.**
  - **Given** cada aba no estado de conteúdo, e as folhas Schedule, carregador, destinos e resultado
  - **When** o teste chama `performAccessibilityAudit()` com todas as categorias
  - **Then** nenhum problema sobra.
  - As exceções ficam numa lista no próprio teste (`AuditExceptions.list`), cada uma com o elemento (rótulo, tipo ou classe), a categoria (ou todas, só para o mapa do MapKit e o link legal dele) e o motivo:
    - o `Map` e o `MKAttributionLabel`, que o MapKit desenha;
    - os botões de vidro "Done", "Cancel", "Save" e "Can I make it?", e o título "Charging stop", em contraste, porque a auditoria mede o fundo atrás do vidro;
    - os botões da barra em Dynamic Type, que usam o Large Content Viewer;
    - o `staticText` em Dynamic Type, porque a auditoria não lê a escala dos nós do SwiftUI, com a prova das capturas AX5.
    - no iOS 26.5 do CI, os rodapés "Sample chargers and destinations for this demo.", "Sample destinations and road distances for this demo.", o rodapé da reserva e o cabeçalho "Help", em contraste, porque ficam sob o desfoque de borda do fim da tela (o token passa 5,0:1, provado em `ConceptColorTests`);
    - o rodapé da reserva e o título "Charging stop", em texto cortado, porque o snapshot `mapReachMadrid.ax3` mostra os dois inteiros.
  - Achados sem elemento só são aceitos nos testes em que a causa foi vista, com o motivo daquele teste: o mapa atrás de uma folha média ou da lista, a lista atrás da folha Schedule e as prévias de tema escondidas do VoiceOver.
  - Se um problema real aparecer (contraste, alvo menor que 44 pt, texto cortado, elemento sem rótulo), ele é corrigido no código da tela, e o snapshot daquela tela é regravado no mesmo commit.
- **Capturas da vitrine, pelo CI.**
  - **Given** o job "UI tests (iOS)" do CI
  - **When** ele roda `ShowcaseCaptureTests` no iPhone 17 Pro e no iPad Pro 13" (M5) do runner, com o app limpo
  - **Then** as capturas vão no artefato `ui-test-results`.
  - **When** o agente roda `scripts/screenshots.sh <run-id>` **Then** o script baixa o artefato e grava em `docs/screenshots/` estas capturas, sem a Porsche Next:
    - `iphone-vehicle-light.png`;
    - `iphone-charging-light.png`;
    - `iphone-trips-light.png`;
    - `iphone-map-light.png`;
    - `iphone-reach-light.png`;
    - `iphone-vehicle-dark.png`;
    - `ipad-trips-light.png`, com a lista e o detalhe lado a lado;
    - `ipad-map-light.png`, com a lista e o mapa lado a lado.

#### CI

- **Job atual.**
  - **Given** um PR para `development` ou `main`
  - **When** o CI roda
  - **Then** o job "Lint, build and test (iOS)" escolhe o "iPhone 17 Pro" no iOS 26 mais novo do runner, imprime o runtime e roda os snapshots como obrigatórios.
  - **Given** um snapshot diferente **When** o job roda **Then** ele falha, e o artefato `test-results` traz o diff.
- **Job novo "UI tests (iOS)".**
  - **Given** o mesmo PR
  - **When** o CI roda
  - **Then** esse job roda em paralelo, executa `scripts/ui-test.sh` no "iPhone 17 Pro" sem a `AccessibilityAuditTests` e depois só `ShowcaseCaptureTests` no "iPad Pro 13-inch (M5)", e sobe o `.xcresult` e as capturas como artefato `ui-test-results` por 14 dias.
  - **A auditoria fica fora do CI enquanto o runner usar o iOS 26.5:** ali ela acusa como "contraste falhou" textos de 5,8:1 (provados em `ConceptColorTests`) e muda de uma versão de sistema para outra. Ela é o portão local da fase, no iPhone Duo com iOS 27, e volta ao CI com o Xcode 27 no runner (backlog).
- **Gravação dos snapshots.** A `workflow_dispatch` ganha a entrada `record_snapshots` (padrão `false`). Com ela, o job atual roda só o alvo de snapshot em modo de gravação e sobe o artefato `snapshot-references`.
  - O tempo do job fica abaixo de 40 min.
- **Os dois jobs** são obrigatórios para o merge do PR da fase.

#### Passada manual

Feita no iPhone Duo já instalado, reservado pelo `scripts/simulator.sh`, sem criar simulador, e registrada em `docs/evidence/TCC-004/qa.md`. O iPad é visto pelas capturas do CI. Cada linha termina em `passou`, `corrigido`, `backlog` ou `não executável aqui`, com captura.

- **AX5.**
  - **Given** o tamanho de texto AX5 no iPhone
  - **When** cada aba abre
  - **Then**:
    - nenhum texto é cortado nem sobrepõe outro;
    - a barra mostra as cinco abas sem "More";
    - os botões principais continuam tocáveis.
- **VoiceOver.**
  - **Given** o VoiceOver ligado
  - **When** a pessoa percorre cada aba
  - **Then**:
    - o herói é lido numa frase;
    - o gráfico tem o resumo de áudio;
    - cada carregador da lista é lido com nome, tipo, potência, distância e vagas;
    - nenhum elemento decorativo é lido.
- **Reduzir movimento.**
  - **Given** Reduzir movimento ligado
  - **When** o gráfico aparece, a câmera do mapa troca e o guia abre
  - **Then** nada anima além do fade do sistema.
- **iPad.**
  - **Given** as capturas `ipad-*.png` do job de UI do CI, em retrato
  - **When** Trips e Map aparecem
  - **Then** o detalhe da viagem fica ao lado da lista, e a lista e o mapa ficam lado a lado. A paisagem do iPad fica "não executável aqui".
- **Dobrável.**
  - **Given** o iPhone Duo aberto
  - **When** cada aba abre
  - **Then** nada atravessa a dobra.
  - Sem o fluxo de postura nesta sessão, a linha fica "não executável aqui", com o motivo.
- **Toques que faltavam:** "Find a charger" com o Macan, a linha de uma viagem e "Open in Maps" (que abre o Mapas da Apple no simulador).

#### Vitrine e versão

- **Ícone.**
  - **Given** o app instalado
  - **When** a tela de início aparece, em claro, escuro e tingido
  - **Then** o ícone é o novo da demo:
    - fundo grafite;
    - uma barra de carga horizontal em verde `conceptSuccess`, a cerca de 3/4;
    - um corte de raio na barra;
    - sem texto, sem brasão, sem silhueta de carro e sem círculo.
  - O `Media.xcassets/AppIcon` do Sobre é regerado pelo `scripts/icons.sh`.
- **"What's New".**
  - **Given** Settings › About › What's New
  - **When** a tela abre
  - **Then** a `1.0.0` lista nesta ordem:
    - "Vehicle Status";
    - "Charging" com "Start, stop and schedule charging, with a Live Activity.";
    - "Trips" com "Recent drives with their consumption and a chart.";
    - "Chargers Map" com "Sample chargers near the car and a reach check.";
    - "Guides";
    - "Ten Languages".

    Os textos novos estão nos 10 idiomas, e o herói mostra as cinco primeiras.
- **README.**
  - **Given** a página do repositório no GitHub
  - **When** quem avalia a abre
  - **Then** vê, logo depois da descrição:
    - uma galeria com as capturas de `docs/screenshots/` e o aviso de concept não oficial;
    - a seção "How it is tested", com:
      - os alvos de lógica;
      - os snapshots e o aparelho de referência;
      - os testes de interface;
      - a auditoria;
      - o que o CI roda.
  - A linha Testing da tabela aponta para os snapshots e os testes de interface.
  - A linha CI/CD diz por que não há Fastlane, em uma frase com o link do ADR 0011.
  - O status mostra a fase 4 como "Done".
- **CHANGELOG.**
  - **Given** o `CHANGELOG.md`
  - **When** a fase fecha
  - **Then** `Unreleased` traz o que esta fase acrescenta e muda, com a nota de que a `1.0.0` sai dali com o ok da tag (constituição, regra 13);
  - `MARKETING_VERSION` continua `1.0.0` em todos os alvos.
- **Documentos.**
  - `docs/architecture.md` e `docs/validation.md` descrevem os alvos de teste novos e os comandos.
  - `docs/roadmap.md` marca a fase 4 como entregue.
  - `docs/backlog.md`:
    - perde o ícone e os roteiros feitos;
    - fica com o iPhone físico;
    - ganha o que a passada mandou para o backlog.

## Entities

```mermaid
classDiagram
    class ScreenClock {
        <<FeatureCore, EnvironmentValue>>
        +Date? fixedDate
    }
    class ScreenTimeline {
        <<FeatureCore, View>>
        +init(content: (Date) -> Content)
    }
    class LaunchScenario {
        <<AppShell, só DEBUG>>
        +Bool reset
        +String? network
        +String? speed
        +init(arguments: [String], defaults: UserDefaults)
        +apply(to: TaycanCompanionServices)
    }
    class TaycanCompanionServices {
        <<AppShell, existente>>
        +MockBFF bff
        +setNetwork(String)
        +setSpeed(String)
    }
    class ReleaseNote {
        <<FeatureSettings, existente>>
        +firstVersion: [ReleaseNote]
    }
    class SnapshotScene {
        <<TaycanCompanionSnapshotTests>>
        +SnapshotClock clock
        +MockBFF bff
        +SessionModel session
        +init(scenario: NetworkScenario, now: Date)
        +host(view, variant) UIViewController
    }
    class SnapshotVariant {
        <<TaycanCompanionSnapshotTests>>
        +ColorScheme scheme
        +DynamicTypeSize size
        +Width width
    }
    class SnapshotDevice {
        <<TaycanCompanionSnapshotTests>>
        +isReference: Bool
        +isRequired: Bool
    }
    class TestLaunch {
        <<TaycanCompanionUITests>>
        +taycanCompanion(reset, network, speed) XCUIApplication
    }
    ScreenTimeline --> ScreenClock
    LaunchScenario --> TaycanCompanionServices
    SnapshotScene --> SnapshotVariant
    SnapshotScene --> SnapshotDevice
    SnapshotScene --> ScreenClock
```

- **`ScreenClock` e `ScreenTimeline`:** as telas que hoje usam `TimelineView(.periodic(from: .now, by: 60))` (Vehicle e Charging) passam a usar a `ScreenTimeline`.
  - Sem data fixa no ambiente, ela é o mesmo `TimelineView`.
  - Com data fixa (só nos snapshots), ela entrega essa data.
  - Nada muda para quem usa o app.
- **`LaunchScenario`:** lê os argumentos `-taycancompanion.test.reset`, `-taycancompanion.test.network` e `-taycancompanion.test.speed`. O `UserDefaults` já recebe esses argumentos pelo domínio de argumentos.
  - Ele só existe em `#if DEBUG`.
  - Os valores válidos são os `rawValue` de `NetworkScenario` e `ChargingSpeed`.
- **`ReleaseNote.firstVersion`:** passa de 3 para 6 notas.
- **`flatControls`** (design system, chave de ambiente, padrão `false`): com ela ligada, `prominentButton()` desenha uma cápsula no token primário e `surface`/`clearSurface` um fundo sólido. Só a cena de snapshot a liga, porque a captura sem app hospedeiro não desenha o vidro (ADR 0010).
- **Tipos só de teste:**
  - `SnapshotScene`, `SnapshotVariant` e `SnapshotDevice` vivem no alvo de snapshot;
  - `SnapshotClock` é a data mutável, atrás de um `Mutex`, que o `MockBFF` lê e o teste avança;
  - `TestLaunch` é a extensão de `XCUIApplication` no alvo de interface.
- **Contratos que não mudam:** nenhum tipo do domínio nem do BFF muda, e nenhum contrato REST muda.

## Approach

1. **Snapshots num alvo próprio, com dependência só de teste** (ADR [0010](../../docs/adr/0010-snapshot-tests-on-a-pinned-simulator.md), Aceito com o ok do canvas).
   - `TaycanCompanionSnapshotTests` depende das features, do `AppShell` (para nada além de tipos públicos), do `TaycanCompanionMock` e do `SnapshotTesting`.
   - Usa `@testable import` só para as views internas das folhas (`ChargerSheet`, `ReachSheet`, `ChargingScheduleSheet`).
   - As referências são gravadas e comparadas só no CI, no aparelho de referência do runner (plano B do ADR 0010, revisado a pedido do Rafael: nada de runtime ou simulador novo na máquina dele). Localmente, a suíte compila e pula.
   - Cada tela é montada pela `SnapshotScene`:
     - um `MockBFF` com o relógio fixo, latência zero e a simulação da carga numa pasta temporária;
     - os repositórios HTTP de verdade, com um `VehicleSnapshotCache` também numa pasta temporária;
     - o model da feature, já carregado com `await model.load()`;
     - a tela dentro de um `NavigationStack`, com o locale, o esquema de cor, o tamanho de texto e a `ScreenClock` no ambiente;
     - um `UIHostingController` de tamanho fixo, gravado com `.wait(for: 0.3)`, para a `.task` da tela terminar.

     Assim o snapshot usa os mesmos fixtures, o mesmo contrato e o mesmo cache do app, e não um segundo jogo de dados.
   - Os estados vazios que os fixtures não têm usam um stub de repositório pequeno, no próprio alvo:
     - viagens vazias;
     - só carregadores AC, para o filtro vazio.
2. **Determinismo por construção, sem peso local:**
   - o vidro sai chapado nos snapshots (`flatControls`), a versão do app é fixa (`1.0.0 (1)`) e a espera é de 1,3 s, para a barra do herói terminar de encher;
   - o modo `preview` (`TEST_RUNNER_TAYCANCOMPANION_SNAPSHOTS=preview`) desenha as imagens no Duo numa pasta temporária, sem comparar;
   - relógio, fuso (`NSTimeZone.default` no início de cada suíte) e locale fixos;
   - latência zero;
   - pastas temporárias por teste;
   - o mapa do MapKit fora.

   A tolerância de 98% absorve só o antialiasing. O aparelho de referência é pinado, e fora dele a suíte pula (ou falha no CI).
3. **Gancho de teste mínimo no app.** O `LaunchScenario` é aplicado no `TaycanCompanionServices.init`, antes de criar o simulador e o cache.
   - O `reset` apaga as pastas em Application Support e a escolha do carro.
   - O modo de rede e a velocidade usam os mesmos `setNetwork` e `setSpeed` de Ajustes › Demo.

   É Debug apenas. O Release é conferido pelo `strings` do binário.
4. **Testes de interface em XCTest**, a exceção da skill para o alvo de interface. Localmente, só no iPhone Duo já instalado. No CI, no iPhone 17 Pro, e as capturas também no iPad Pro 13" do runner.
   - Todos abrem pelo auxiliar `XCUIApplication.taycanCompanion(reset:network:speed:)`, em inglês e em `en_US`.
   - Esperam por elemento, nunca por tempo.
   - Leem o estado pelo rótulo e pelo valor de acessibilidade.
   - As capturas usam `XCUIScreen.main.screenshot()` com `lifetime = .keepAlways`. O modo escuro vem de `XCUIDevice.shared.appearance`, sem gancho no app.
5. **Auditoria** com `performAccessibilityAudit(for: .all)` e um filtro de exceções nomeadas.
   - Cada exceção cita o elemento e o motivo.
   - Problema real é corrigido na tela, não filtrado. Correções que a auditoria e a passada pediram nesta fase:
     - **título em linha** na Vehicle, Charging e Trips: com o título grande, o menu de carro não era um botão nem para o VoiceOver;
     - **token `companion`** (contraste médio, 5,0:1 no claro e 6,3:1 no escuro) no lugar do `.secondary` do sistema (cerca de 4,4:1) nos textos secundários e nos rodapés das listas e dos Ajustes;
     - **fundo do `Chip`** de 20% para 12% (`Chip.backgroundOpacity`), para o texto passar de 4,5:1, com teste em `ConceptColorTests`;
     - **`IconRow`** empilha o valor sob o título nos tamanhos de acessibilidade, e os rótulos de tema não cortam em uma linha;
     - **`AdaptiveList`** monta as seções por `ForEach(sections:)` e não cria cabeçalho nem rodapé vazio; o herói da Charging só tem rodapé quando há texto;
     - **`reset`** também apaga o link de depuração salvo, que fazia o app abrir no Map.
6. **CI em dois jobs paralelos** no mesmo workflow.
   - O repositório é público, sem custo de minutos de macOS.
   - O job atual pina o aparelho de referência e exige os snapshots. O job novo roda os testes de interface.
   - As versões das actions continuam fixadas por SHA.
7. **Ícone** pelo Icon Composer: um `.icon` com camadas SVG, sem efeitos desenhados à mão, deixando o vidro, o brilho e a sombra para o sistema.
   - **Referências:**
     - a [HIG de ícones](https://developer.apple.com/design/human-interface-guidelines/app-icons): camadas separadas, sem fundo nem sombra desenhados na arte, um foco só;
     - [Icon Composer](https://developer.apple.com/icon-composer/) e "Create icons with Icon Composer" ([WWDC25, sessão 361](https://developer.apple.com/videos/play/wwdc2025/361)): SVG em tela cheia, propriedades de vidro por grupo, variações claro, escuro e tingido.
   - A ideia (uma barra de carga horizontal com um corte de raio) repete a linguagem das barras do app e respeita a regra "nunca anéis".
   - Nada lembra o brasão, a silhueta ou o nome da Porsche (ADR 0002).
8. **Sem Fastlane** (ADR [0011](../../docs/adr/0011-no-fastlane-in-the-demo.md), Aceito, decidido pelo Rafael na análise). As capturas da vitrine saem do teste de interface e do `scripts/screenshots.sh`.
9. **Decisões reversíveis da análise, registradas aqui:**
   - variações em claro, escuro e AX3 só no conteúdo;
   - capturas em inglês;
   - achado grande da passada vai para o backlog e é declarado no PR.

## Structure

- **`TaycanCompanionKit/Package.swift`:**
  - a dependência `swift-snapshot-testing` `from: "1.19.0"`;
  - o alvo de teste `TaycanCompanionSnapshotTests`, que depende de `FeatureCore`, `FeatureVehicle`, `FeatureCharging`, `FeatureTrips`, `FeatureMap`, `FeatureSettings`, `TaycanCompanionData`, `TaycanCompanionMock`, `TaycanCompanionDomain` e `SnapshotTesting`.
- **`TaycanCompanion.xcworkspace/xcshareddata/swiftpm/Package.resolved`:** fixa a versão.
- **`TaycanCompanionDesignSystem/Modifiers/ProminentButton.swift` e `Surface.swift`:** a chave `flatControls` e o estilo chapado.
- **`TaycanCompanionKit/Sources/FeatureCore/Components/ScreenTimeline.swift`:** a `ScreenClock` (chave de ambiente `screenDate`) e a `ScreenTimeline`.
- **`FeatureVehicle/VehicleScreen.swift` e `FeatureCharging/ChargingScreen.swift`:** trocam o `TimelineView` pela `ScreenTimeline`.
- **`AppShell/LaunchScenario.swift` (novo, `#if DEBUG`) e `AppShell/TaycanCompanionServices.swift`:** aplicam o cenário no `init`.
- **`FeatureSettings/ReleaseNote.swift`:** as seis notas.
- **Correções da auditoria:** `VehicleScreen`, `ChargingScreen` e `TripsScreen` (título), as telas com texto secundário (`.companion`), `Chip.swift`, `IconRow.swift`, `AdaptiveList.swift`, `ChargingHero.swift`, os rodapés dos Ajustes e `ConceptColorTests.swift`, sem tela nova.
- **`TaycanCompanionKit/Tests/TaycanCompanionSnapshotTests/`:**
  - `SnapshotScene.swift`, `SnapshotVariant.swift`, `SnapshotDevice.swift` e `SnapshotStubs.swift`;
  - `VehicleSnapshotTests.swift`, `ChargingSnapshotTests.swift`, `TripsSnapshotTests.swift`, `MapSnapshotTests.swift` e `SettingsSnapshotTests.swift`;
  - as referências em `__Snapshots__/`.
- **`TaycanCompanionKit/Tests/AppShellTests/LaunchScenarioTests.swift`** e **`FeatureCoreTests/ScreenTimelineTests.swift`**.
- **`TaycanCompanion/TaycanCompanionUITests/`:**
  - `XCUIApplication+TaycanCompanion.swift` (o auxiliar com o cenário);
  - `VehicleFlowTests.swift`, `ChargingFlowTests.swift`, `MapFlowTests.swift`, `TripsFlowTests.swift` e `OfflineFlowTests.swift`;
  - `AccessibilityAuditTests.swift` e `ShowcaseCaptureTests.swift`.

  `LaunchTests.swift` fica.
- **`TaycanCompanion.xcworkspace/xcshareddata/xcschemes/TaycanCompanionKitTests.xcscheme`:** ganha `TaycanCompanionSnapshotTests`.
- **Scripts:**
  - `scripts/snapshot.sh` (novo): `--download <run-id>` baixa o artefato `snapshot-references` e copia as referências para o alvo;
  - `scripts/screenshots.sh <run-id>` (novo): baixa o artefato `ui-test-results` e copia as oito capturas para `docs/screenshots/`;
  - `scripts/ui-test.sh`: aceita o destino por variável, como hoje, sem mudar o padrão.
- **`.github/workflows/ci.yml`:**
  - o passo de escolher o simulador pina o "iPhone 17 Pro" no iOS 26 mais novo e imprime o runtime;
  - `TEST_RUNNER_TAYCANCOMPANION_SNAPSHOTS: required`;
  - o job novo "UI tests (iOS)", com as capturas no iPhone e no iPad;
  - a entrada `record_snapshots` da `workflow_dispatch`.
- **Ícone:** `TaycanCompanion/TaycanCompanion/TaycanCompanionIcon.icon/`, com o `icon.json` e as camadas SVG novas no lugar de `Star.svg` e `Rectangle 2.svg`, e o `Media.xcassets/AppIcon` regerado.
- **Catálogo:** `TaycanCompanion/TaycanCompanion/Localizable.xcstrings`, com as chaves novas do "What's New" nos 10 idiomas.
- **Documentos:**
  - `README.md`, `CHANGELOG.md` e `docs/screenshots/`;
  - `docs/architecture.md`, `docs/validation.md`, `docs/roadmap.md` e `docs/backlog.md`;
  - `docs/adr/0010-*` e `0011-*`, com o índice;
  - `docs/evidence/TCC-004/`;
  - `spdd/README.md`.

## Operations

1. [P] **Relógio da tela:**
   - criar, em `FeatureCore`, a chave de ambiente `screenDate: Date?` (padrão `nil`) e a `ScreenTimeline<Content: View>(content: (Date) -> Content)`:
     - com `screenDate`, chama `content(screenDate)`;
     - sem ela, usa `TimelineView(.periodic(from: .now, by: 60))` e passa `context.date`;
   - trocar o `TimelineView` da `VehicleScreen` e da `ChargingScreen` pela `ScreenTimeline`;
   - teste: a `ScreenTimeline` com data fixa entrega a data, num `ImageRenderer`, ou pela função pura que escolhe a data.

   Verificação: `scripts/test.sh --affected`, com os testes de Vehicle e Charging iguais.
2. [P] **Cenário de execução** (`#if DEBUG`):
   - `LaunchScenario(arguments:defaults:)`:
     - `reset` = `defaults.bool(forKey: "taycancompanion.test.reset")`;
     - `network` e `speed` = a string da chave, aceita só se for um `rawValue` válido;
   - `apply(to:)`, chamado no começo do `TaycanCompanionServices.init`, antes de criar o `ChargingSimulator` e o `VehicleSnapshotCache`:
     - com `reset`, apaga as pastas deles em Application Support e a chave do `GarageSelectionStore`;
     - depois da criação, aplica `setNetwork` e `setSpeed`;
   - testes em `LaunchScenarioTests`, com um `UserDefaults(suiteName:)` próprio:
     - os três argumentos;
     - um valor inválido ignorado;
     - nada definido = padrão.

   Verificação: `scripts/test.sh AppShellTests`. Depois, o `scripts/build.sh Release ios` e `strings` do binário sem `taycancompanion.test`.
3. [P] **"What's New" da 1.0.0:**
   - `ReleaseNote.firstVersion` com as seis notas da definição de pronto:
     - "Charging" com o símbolo `bolt.car` e `.conceptSuccess`;
     - "Trips" com `road.lanes` e `.conceptInfo`;
     - "Chargers Map" com `map` e `.conceptWarning`, ou o token de destaque que já existe;
   - `scripts/build.sh Debug ios`, `scripts/strings.sh` e as traduções das chaves novas nos 10 idiomas, sem mudar as existentes;
   - teste: a `1.0.0` tem seis notas, na ordem.

   Verificação: `scripts/test.sh FeatureSettingsTests` e a conferência do catálogo (nenhuma chave nova sem tradução).
4. [P] **Ícone:**
   - trocar as camadas do `TaycanCompanionIcon.icon` por SVG em tela cheia 1024 × 1024:
     - `ChargeTrack.svg`: o trilho da barra, um retângulo arredondado horizontal;
     - `ChargeFill.svg`: o preenchimento a cerca de 3/4, com o corte do raio;
   - o `icon.json` com:
     - o fundo em gradiente grafite (claro e escuro);
     - o trilho num grupo com vidro;
     - o preenchimento em `conceptSuccess` num grupo próprio;
     - as especializações escura e tingida;
   - rodar `scripts/icons.sh` para regerar o `AppIcon` do Sobre;
   - exportar as três aparências pelo `ictool` para `docs/evidence/TCC-004/`.

   Verificação: build sem warning de ícone e as três exportações conferidas a olho, sem texto, sem círculo e sem forma de carro ou brasão.
5. **Infraestrutura de snapshot.** Depende de 1.
   - **Pacote e scheme:** a dependência e o alvo no `Package.swift`, o `Package.resolved` e o alvo no scheme `TaycanCompanionKitTests`. ADR 0010 fica Aceito com o ok do canvas.
   - **`SnapshotDevice`:**
     - `isReference` quando o modelo do simulador (`SIMULATOR_MODEL_IDENTIFIER` do ambiente) é o do iPhone 17 Pro e a `systemVersion` é a de referência;
     - `isRequired` quando `TAYCANCOMPANION_SNAPSHOTS == "required"`;
     - o trait da suíte pula com o motivo da definição de pronto, ou registra uma falha quando é obrigatória.
   - **`SnapshotVariant`:** `light`, `dark` e `ax3`, no tamanho do iPhone.
   - **`SnapshotClock`** e **`SnapshotScene`**, como em Approach, com `init(scenario:now:)`, `advance(by:)`, `primeCache()` (lê uma vez em modo normal e troca o modo) e `host(_:variant:)`.
   - **`SnapshotStubs`:** `EmptyTripRepository` e um `ChargerRepository` só com AC.
   - **`scripts/snapshot.sh --download <run-id>`:** baixa o artefato `snapshot-references` do run com `gh run download` (conta `byescaleira`, token só no comando), copia para `__Snapshots__/` e lista os arquivos mudados. Sem `<run-id>` ou sem artefato, para com a mensagem.
   - **Sem runtime nem simulador novo na máquina do Rafael:** localmente, a suíte compila e pula no iPhone Duo.

   Verificação: a suíte compila e pula no Duo. A gravação e a comparação de prova ficam com a operação 10, no CI.
6. **Snapshots de Vehicle e Charging.** Depende de 5.
   - `VehicleSnapshotTests`: as linhas da Vehicle na definição de pronto.
   - `ChargingSnapshotTests`:
     - carregando: o Taycan, com `start` pelo repositório;
     - conectado parado: com a programação salva pelo repositório;
     - desconectado: o Macan;
     - concluída: `setSpeed(.fast)`, `start` e o relógio avançado 2 h;
     - interrompida: `start` e `setCharger(.unplugged)`;
     - a folha Schedule;
     - carregando a tela, erro e offline.
   - Depois da operação 10, gravar pelo CI, baixar com `scripts/snapshot.sh --download`, olhar cada imagem e conferir contra os textos dos canvases `TCC-001` e `TCC-002`.

   Verificação: a suíte compila e pula no Duo. No CI, a comparação fica verde depois de gravar.
7. [P] **Snapshots de Trips, Map e Settings.** Depende de 3 e 5.
   - `TripsSnapshotTests`, `MapSnapshotTests` (lista: `model.layout = .list`; folhas pelo `selectedChargerID`, `openReach()` e `choose(_:)`) e `SettingsSnapshotTests` (raiz, Sobre e What's New), nas linhas da definição de pronto.

   Verificação: as 43 referências baixadas do CI e a comparação verde no CI.
8. **Testes de interface dos fluxos.** Depende de 2.
   - `XCUIApplication.taycanCompanion(reset: Bool = true, network: String? = nil, speed: String? = nil)` acrescenta os argumentos.
   - Os cinco arquivos de fluxo da definição de pronto, com `waitForExistence(timeout: 10)` em cada passo.
   - O `LaunchTests` passa a usar `reset: true`.

   Verificação: `scripts/ui-test.sh` no iPhone Duo já instalado, verde, e o job de UI do CI no iPhone 17 Pro, verde.
9. **Auditoria de acessibilidade e correções.** Depende de 8, 6 e 7.
   - `AccessibilityAuditTests`: um teste por aba e um por folha, cada um chamando `performAccessibilityAudit(for: .all)` com `AuditExceptions.ignores(issue, unmapped:)`.
   - `AuditExceptions.list` lista elemento, categoria e motivo. O `unmapped` traz o motivo dos achados sem elemento, só nos testes em que a causa foi vista.
   - Corrigir os problemas reais na tela, regravar pelo CI os snapshots afetados e registrar cada achado e a correção em `docs/evidence/TCC-004/qa.md`.

   Verificação: `scripts/ui-test.sh -only-testing:TaycanCompanionUITests/AccessibilityAuditTests` verde no Duo, e no CI.
10. **CI.** Depende de 5 e 8.
    - **Job atual:**
      - o passo de simulador escolhe `iPhone 17 Pro` no iOS 26 mais novo e falha se não achar;
      - `TEST_RUNNER_TAYCANCOMPANION_SNAPSHOTS: required` no passo Test.
    - **Job novo `ui`** ("UI tests (iOS)"), `macos-26`, `timeout-minutes: 40`, com:
      - checkout, Xcode e simulador como o job atual;
      - o cache das ferramentas;
      - `scripts/ui-test.sh -skip-testing:TaycanCompanionUITests/AccessibilityAuditTests` com `TAYCANCOMPANION_TEST_DESTINATION` no iPhone 17 Pro;
      - `scripts/ui-test.sh -only-testing:TaycanCompanionUITests/ShowcaseCaptureTests` no iPad Pro 13-inch (M5);
      - o upload de `UITests/*.xcresult` e das capturas como `ui-test-results`, por 14 dias.
    - **Gravação:** a entrada `record_snapshots` da `workflow_dispatch`. Com ela, o passo Test roda só `TaycanCompanionSnapshotTests` com `TEST_RUNNER_SNAPSHOT_TESTING_RECORD=all`, aceita a falha que a gravação reporta e sobe `__Snapshots__` como `snapshot-references`.
    - As actions continuam pinadas pelo mesmo SHA.

    Verificação: os dois jobs verdes no PR da fase, com os tempos anotados no `qa.md`.
11. **Passada manual e QA.** Depende de 4 a 9.
    - Reservar o iPhone Duo já instalado com `scripts/simulator.sh acquire`, sem criar simulador nem baixar runtime.
    - Executar as linhas da passada manual e registrar no `qa.md`, com as capturas em `docs/evidence/TCC-004/`.
    - Corrigir o que couber numa tela, com o snapshot regravado. O resto vai para o backlog, declarado no PR.
    - Devolver o simulador.

    Verificação: cada linha do `qa.md` com resultado e evidência.
12. **Vitrine, documentos e 1.0.0.** Depende de 4, 8 e 11.
    - **Capturas:** `ShowcaseCaptureTests` rodado no job de UI do CI e `scripts/screenshots.sh <run-id>`, que grava as oito capturas em `docs/screenshots/`.
    - **README:** a galeria, "How it is tested", as linhas Testing e CI/CD (com o porquê do Fastlane e o link do ADR 0011) e o status.
    - **CHANGELOG:** as entradas em `Unreleased`, com a nota da tag.
    - **Documentos:**
      - `docs/architecture.md` e `docs/validation.md`;
      - `docs/roadmap.md` com a fase 4 entregue no fechamento;
      - `docs/backlog.md`;
      - os ADRs 0010 e 0011 Aceitos com o ok do canvas.

    Verificação: `scripts/verify.sh --full`, `scripts/ui-test.sh` no Duo e a leitura do README renderizado no GitHub depois do push da branch.

## Norms

- **Processo:**
  - a análise, o canvas e os ADRs entram no primeiro commit de código;
  - todo commit traz `Canvas: spdd/prompt/TCC-004-202611301414-[Test]-quality-showcase.md`;
  - um commit que só regrava referências diz qual tela mudou e por quê.
- **Código:**
  - Swift 6 estrito, zero warnings, zero comentários e SwiftLint estrito;
  - tokens do design system nas correções de tela;
  - os testes de lógica novos são Swift Testing;
  - o alvo de interface continua em XCTest, a exceção da skill, com `@MainActor` nos métodos e na extensão.
- **Snapshots:**
  - cada snapshot nasce de dados dos fixtures ou de um stub do próprio alvo, nunca de uma imagem colada;
  - o nome do teste diz a tela, o estado e a variação (`vehicleContentDark`);
  - as referências ficam em `__Snapshots__/<Arquivo>/<teste>.png`.
- **Testes de interface:**
  - toda espera é por elemento com tempo limite;
  - nada de `sleep`, `Thread.sleep` ou `usleep`;
  - todo teste abre com `reset: true`, salvo o de offline com cache, que abre duas vezes de propósito;
  - as consultas usam o texto visível em inglês ou o rótulo de acessibilidade, sem `accessibilityIdentifier` novo, a menos que a auditoria peça.
- **Textos:** as chaves novas ficam no catálogo nos 10 idiomas, `translated`. Textos existentes não mudam.
- **Verificação:**
  - durante o trabalho, `scripts/verify.sh --quick`;
  - uma vez no fim, `scripts/verify.sh --full`, `scripts/ui-test.sh` no Duo e o CI verde;
  - um build pesado por vez;
  - o simulador só pelo `scripts/simulator.sh`, só os já instalados;
  - nunca criar simulador nem baixar runtime na máquina do Rafael (pedido dele em 2026-11-30); o que precisa de outro aparelho roda no CI.
- **Git:**
  - a branch `feature/tcc-004-quality-showcase` sai da `development`;
  - o PR da fase vai para a `development`, aberto e mergeado pelo agente depois dos dois jobs verdes e da revisão;
  - a `main` e a tag ficam com o Rafael.

## Safeguards

- **Funcional:**
  - **Marca:**
    - nenhuma captura, snapshot ou ícone mostra a Porsche Next, o brasão, um ícone da Porsche ou a silhueta de um carro da marca;
    - os snapshots e as capturas rodam sem a pasta `Assets/Porsche/Fonts/` no build;
    - o aviso "Unofficial concept made for a job interview, not affiliated with Porsche." fica junto da galeria do README.
  - **Gancho de teste:**
    - o `LaunchScenario` nunca existe no Release;
    - o binário Release não contém `taycancompanion.test`;
    - nenhum argumento de teste muda o que a pessoa vê sem ele.
  - **Snapshots:**
    - nunca dependem da hora real, da rede, do MapKit nem de animação;
    - `flatControls` nunca é ligado fora da cena de snapshot;
    - no CI, nunca passam sem comparar: fora do aparelho de referência, falham.
  - **Auditoria:** nenhuma categoria é desligada em bloco para todos os elementos; cada exceção nomeia o elemento (rótulo, tipo ou classe) e o motivo, e o achado sem elemento só passa nos testes com o motivo daquele teste.
  - **Comportamento:** o app não muda de comportamento nesta fase, salvo as correções de acessibilidade listadas em Approach e o conteúdo do "What's New". Todo snapshot regravado por correção é citado no PR.
  - **Ícone:** sem texto, sem círculo de progresso, sem brasão e sem forma de carro. Uma barra horizontal em `conceptSuccess` sobre grafite.
- **Máquina do Rafael:** nenhum simulador criado e nenhum runtime baixado nesta fase. Os testes locais usam só o iPhone Duo já instalado.
- **Valores desta fase:**
  - **Aparelho de referência:** iPhone 17 Pro, iOS 26.5 do runner do CI, escala 3x, `precision` 0,99 e `perceptualPrecision` 0,98.
  - **Tamanho:** iPhone em 402 × 874 pt.
  - **Data dos snapshots:** 30/11/2026 às 10:00 `America/New_York`, com `en_US@measure=metric`.
  - **Referências:** 43, até 15 MB.
  - **Capturas da vitrine:** 8, em `docs/screenshots/`.
  - **Esperas:** cada passo de interface até 10 s. O job `ui` até 40 min; o job atual mantém o limite de 45 min do workflow, com o build abaixo de 15 min.
  - **"What's New":** 6 notas na `1.0.0`, com 5 no herói.
- **Fora do escopo:**
  - **QUEBRA nenhuma:** não há versão publicada antes da `1.0.0`.
  - O que muda no repositório:
    - um alvo de teste e uma dependência de teste novos;
    - um job novo no CI;
    - argumentos de execução em Debug;
    - o ícone;
    - o "What's New".
  - Nenhum contrato REST, tipo do domínio ou chave de texto existente muda.
- **Segurança e privacidade:**
  - a dependência nova é só de teste, de fonte conhecida e fixada no `Package.resolved`;
  - nenhum segredo entra no CI, e o workflow continua com `permissions: contents: read`;
  - nenhum pedido do app sai do aparelho.
- **Aprovação humana:**
  - o merge da `development` na `main` e a tag `v1.0.0` são pedidos ao Rafael depois do PR da fase, a cada vez;
  - nada vai para a App Store nem para o TestFlight;
  - instalar no iPhone físico fica com o Rafael.
