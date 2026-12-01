# Fundação e estado do carro (fase 1)

## Requirements

Quem dirige um Taycan ou um Macan Electric quer saber em segundos quanto o carro tem e até onde vai, e saber se o dado é de agora. Quem avalia o Rafael quer ver, no código e no CI, o stack da vaga da Porsche Digital Barcelona. Esta fase entrega as duas coisas: a fundação técnica (projeto gerado pelo XcodeGen, CI no GitHub Actions, template aparado, design system inspirado no Porsche Design System, rede REST contra um BFF simulado com cache) e a aba Vehicle, que mostra o estado e a bateria do carro escolhido e troca entre os dois carros de exemplo.

Fica de fora desta fase: iniciar, parar e programar a carga, a Live Activity, viagens, carregadores, mapa, trancar e destrancar, climatização remota, widgets, testes de snapshot e de interface, Fastlane, Mac e visionOS.

Definição de pronto:

- **Given** o cenário de rede `NetworkScenario.normal` e o carro escolhido "Taycan 4S" (fixture com 78%, 452 km, `PlugState.pluggedIn`, `LockState.locked`, 21 °C, 12 480 km, leitura de agora) **When** a aba "Vehicle" abre **Then** o título é "Taycan 4S", o herói mostra "78%" e "452 km" com o `ProgressBar` em 0,78, os chips "Locked" e "Plugged in" aparecem, os detalhes mostram "Odometer" com "12,480 km" e "Cabin" com "21 °C", e o rodapé do herói diz "Updated just now".
- **Given** o carro "Macan 4 Electric" (fixture com 18%, 98 km, `PlugState.unplugged`, `LockState.unlocked`) **When** a aba abre **Then** os chips "Unlocked" e "Low battery" aparecem, o "Low battery" na cor de atenção com o símbolo `battery.25percent`, e nenhum chip de tomada aparece.
- **Given** uma leitura com `PlugState.charging` **When** a aba mostra o carro **Then** o chip "Charging" aparece no lugar de "Plugged in".
- **Given** a carga em 20% **When** o model calcula os chips **Then** "Low battery" aparece; **Given** 21% **Then** não aparece.
- **Given** a fixture do Macan sem a pressão do pneu traseiro direito **When** a seção "Tires" aparece **Then** as três rodas com leitura mostram o valor ("2.5 bar") e a traseira direita mostra "Unavailable", sem derrubar o resto da tela.
- **Given** uma leitura de 5 min atrás **When** a aba abre **Then** o rodapé do herói diz "Updated 5 min ago"; **Given** de exatamente 15 min **Then** diz "Updated 15 min ago"; **Given** de 3 h atrás **Then** diz "Last reading 3 h ago" e o botão "Refresh" aparece no herói (`ReadingFreshness.stale`).
- **Given** a primeira abertura com `NetworkScenario.slow` (3 s de latência) e nenhum cache **When** a aba abre **Then** a forma do herói e dos detalhes aparece como placeholder (`redacted(reason: .placeholder)`) até a resposta, e nenhum texto de erro aparece.
- **Given** a aba com uma leitura na tela **When** a pessoa puxa para atualizar ou toca "Refresh" na toolbar **Then** o conteúdo antigo continua visível até a leitura nova chegar, sem placeholder, e o rodapé passa a "Updated just now".
- **Given** `NetworkScenario.serverError` (HTTP 500) e nenhum cache **When** a aba abre **Then** a tela mostra "Couldn't reach your car" com "Try Again", sem alerta; tocar "Try Again" com o cenário de volta a `normal` mostra a leitura.
- **Given** uma leitura na tela e `NetworkScenario.serverError` **When** a pessoa atualiza **Then** a leitura continua e o rodapé do herói diz "Couldn't refresh. Showing the last reading."
- **Given** uma resposta que passa do tempo limite de 10 s **When** a leitura falha **Then** a mensagem é "This is taking too long. Try again." no lugar de "Couldn't reach your car".
- **Given** `NetworkScenario.offline` e uma leitura do Taycan salva no cache às 10:42 **When** a aba abre, inclusive numa abertura a frio **Then** a lista de carros e a leitura do cache aparecem com "Offline. Showing the reading from 10:42" (`ReadingFreshness.offline`) e sem alerta.
- **Given** `NetworkScenario.offline` e nenhum cache do carro **When** a aba abre **Then** aparece "Couldn't reach your car" com "Try Again".
- **Given** o Taycan carregando com `NetworkScenario.slow` **When** a pessoa toca no título e escolhe "Macan 4 Electric" **Then** a leitura do Taycan é cancelada e só a do Macan aparece; a resposta do Taycan nunca chega à tela.
- **Given** a pessoa escolheu "Macan 4 Electric" **When** o app é encerrado e aberto de novo **Then** a aba abre no Macan; **Given** um `id` salvo que não existe na lista **Then** a aba abre no "Taycan 4S", o primeiro da lista.
- **Given** a localidade `en_US` **When** o herói mostra 452 km **Then** aparece "281 mi", a cabine em "70°F" e os pneus em psi; **Given** `de_DE` **Then** "452 km", "21 °C" e os pneus em bar.
- **Given** o VoiceOver ligado e a localidade `en_US` **When** o foco chega ao herói **Then** ele é um elemento só, lido "Taycan 4S. Battery, 78 percent. Estimated range, 281 miles. Updated just now."; cada chip é lido pelo texto, sem o nome do símbolo, e o botão "Refresh" do herói é um elemento à parte.
- **Given** o tamanho de texto AX5 **When** a aba abre no iPhone **Then** o herói, os chips e os detalhes quebram em linhas sem cortar nem sobrepor texto, e a tela rola.
- **Given** Reduzir movimento ligado **When** a aba abre **Then** a barra de carga aparece já no valor, sem preencher animada, e os números trocam sem `numericText`.
- **Given** Ajustes › "Demo" › "Network" **When** a pessoa escolhe "Normal", "Slow", "Offline" ou "Server error" **Then** a próxima leitura usa esse cenário, e o rodapé explica "Simulates the car's connection. No data leaves this device."
- **Given** Ajustes › "About" **When** a tela abre **Then** ela mostra "Unofficial concept made for a job interview, not affiliated with Porsche." e "Vehicle data is sample data served by a simulated API inside the app."
- **Given** um clone novo do repositório sem `Assets/Porsche/` **When** `scripts/generate.sh` e `scripts/build.sh Debug ios` rodam **Then** o projeto é gerado, compila sem warnings e as telas usam a fonte do sistema; **Given** a pasta `Assets/Porsche/Fonts/` com a Porsche Next na máquina **Then** o build a embute e o design system a registra, e `git status` não mostra nada dessa pasta.
- **Given** um PR para a `development` no GitHub **When** o workflow `CI` roda **Then** os passos lint, generate, build iOS, testes e auditoria passam, e o job falha se qualquer um falhar.
- **Given** o catálogo `Localizable.xcstrings` **When** a fase fecha **Then** toda chave nova está `translated` nos 10 idiomas e nenhuma chave do exemplo `Item` sobra.

## Entities

```mermaid
classDiagram
  class Vehicle {
    VehicleID id
    String displayName
    String modelLine
    Int modelYear
    VehicleSpec spec
  }
  class VehicleSpec {
    Double grossBatteryKWh
    Double usableBatteryKWh
    Double maxDCChargingKW
    Double maxACChargingKW
  }
  class VehicleStatus {
    VehicleID vehicleID
    Date readAt
    StateOfCharge charge
    Measurement~UnitLength~ estimatedRange
    PlugState plug
    LockState lock
    CabinState cabin
    Measurement~UnitLength~ odometer
    TirePressures tires
    Date? chargingEndsAt
    VehicleLocation? location
  }
  class VehicleLocation {
    Coordinate coordinate
    String name
  }
  class StateOfCharge {
    Int percent
    Bool isLow
  }
  class CabinState {
    Measurement~UnitTemperature~ temperature
    Bool isClimateOn
  }
  class TirePressures {
    Measurement~UnitPressure~? frontLeft
    Measurement~UnitPressure~? frontRight
    Measurement~UnitPressure~? rearLeft
    Measurement~UnitPressure~? rearRight
  }
  class PlugState {
    <<enumeration>>
    unplugged
    pluggedIn
    charging
  }
  class LockState {
    <<enumeration>>
    locked
    unlocked
  }
  class ReadingFreshness {
    <<enumeration>>
    current
    stale
    offline
  }
  class VehicleRepository {
    <<protocol>>
    vehicles() [Vehicle]
    status(VehicleID) VehicleReading
  }
  class VehicleReading {
    VehicleStatus status
    Bool isFromCache
  }
  class NetworkScenario {
    <<enumeration>>
    normal
    slow
    offline
    serverError
  }
  Vehicle "1" --> "1" VehicleSpec
  VehicleStatus --> StateOfCharge
  VehicleStatus --> PlugState
  VehicleStatus --> LockState
  VehicleStatus --> CabinState
  VehicleStatus --> TirePressures
  VehicleReading --> VehicleStatus
  VehicleRepository ..> Vehicle
  VehicleRepository ..> VehicleReading
```

Todas as entidades são `struct` ou `enum` `Sendable` e `Equatable` no `TaycanCompanionDomain`, sem SwiftData. `VehicleID` é um valor `String` encapsulado. `StateOfCharge` aceita só 0 a 100 e é baixa com 20 ou menos. `ReadingFreshness` não é guardado: o model calcula a partir de `readAt`, de `isFromCache` e de um relógio injetável. `NetworkScenario` mora no `TaycanCompanionMock` e não chega ao domínio; a `FeatureSettings` tem o `DemoNetwork`, espelho dele pelo `rawValue`, para não importar o Mock. Saem do domínio `Item`, `ItemRepository`, `Repositories`, `RepositoryProvider`, `RemoteFlag` e `Update/`; não há schema salvo, então não há migração.

## Approach

1. **Estratégia da solução:** fundação primeiro, tela depois, cada passo verde sozinho. O XcodeGen passa a gerar o projeto e o GitHub Actions roda os mesmos scripts do uso local; o template perde o que a demo não usa; o design system troca o magenta e a Bricolage por tokens neutros inspirados no PDS; o domínio define o carro e o contrato do repositório; um BFF simulado por `URLProtocol` responde às rotas REST; o `HTTPVehicleRepository` fala com ele por `URLSession` e guarda a última leitura num `actor`; a `FeatureVehicle` mostra o carro escolhido; os Ajustes ganham "Demo" e o aviso de marca; o README conta o processo.
2. **Decisões:**
   - Visual inspirado no PDS com tokens próprios, fonte do sistema e Porsche Next opcional em `Assets/Porsche/Fonts/` fora do git; o `tint` é o primário neutro e o seletor de cor de destaque sai de Aparência — pedido do Rafael; descartados o magenta e a cópia dos tokens do pacote do PDS. ADR: [`docs/adr/0002-porsche-inspired-visual-without-porsche-assets.md`](../../docs/adr/0002-porsche-inspired-visual-without-porsche-assets.md).
   - XcodeGen e GitHub Actions, `.xcodeproj` fora do git, `swift-format` cumprindo o papel do SwiftFormat — pedido do Rafael; descartados Xcode Cloud, Tuist e o projeto commitado ao lado do `project.yml`. ADR: [`docs/adr/0003-github-actions-and-xcodegen-instead-of-xcode-cloud.md`](../../docs/adr/0003-github-actions-and-xcodegen-instead-of-xcode-cloud.md).
   - Template aparado (loja, CloudKit, atualização obrigatória, web, ponte, admin, App Store, `Item`, banco SwiftData) — o repositório é lido por quem avalia; descartado desligar por flag. ADR: [`docs/adr/0004-trim-template-to-demo-scope.md`](../../docs/adr/0004-trim-template-to-demo-scope.md).
   - Dados por `HTTPVehicleRepository` contra BFF simulado por `URLProtocol` no `TaycanCompanionMock`, com fixtures JSON e cenários de rede — mostra rede, `Codable`, erros e testes determinísticos; descartados dados em memória e servidor local. ADR: [`docs/adr/0005-simulated-bff-for-vehicle-data.md`](../../docs/adr/0005-simulated-bff-for-vehicle-data.md).
   - iPhone e iPad só — a vaga é de iOS e a fase 2 é do iPhone; descartadas as quatro plataformas do template. ADR: [`docs/adr/0006-iphone-and-ipad-only.md`](../../docs/adr/0006-iphone-and-ipad-only.md), aceito com o ok do canvas.
   - Troca de carro pelo menu do título (`toolbarTitleMenu`) com os dois carros e a marca no atual — HIG: menu para poucas escolhas fixas; descartada a folha "Garage" sugerida pelo `ux-designer`, que volta se a garagem crescer. Não precisa de ADR.
   - Cache da última leitura boa por carro em JSON na Application Support, num `actor` — habilita o estado offline sem banco; descartado o SwiftData. Não precisa de ADR (coberto pelo 0004).
   - Leitura velha depois de 15 min, bateria baixa com 20% ou menos, tempo limite de 10 s por pedido, latência de 3 s no cenário lento, 0,3 s no normal — valores de produto desta demo, nos Safeguards.
   - Unidades por `Measurement` e `FormatStyle` com a localidade do app (uso `.road` para distância) — mostra localização de verdade (km ou mi, °C ou °F); descartado texto fixo "km".
   - Herói no padrão do template (`design-principles.md` §2.2, item 1): nome do carro no título, carga em destaque grande, `ProgressBar`, alcance e o frescor da leitura; chips do `Chip` para tranca, tomada e bateria baixa; detalhes em `AdaptiveList` (uma coluna no iPhone, duas no iPad). Referências estudadas: a tela de veículo do app My Porsche (hierarquia carga → alcance → estado, sem copiar o layout), o Tesla app e o Rivian app (carga como barra horizontal e estado em linhas curtas), e a HIG de "Charts" e "Gauges" (barra linear para capacidade). Nunca anel.
   - Uma captura `nonisolated(unsafe)` no `MockBFFProtocol.startLoading()`, a única exceção de concorrência: o `URLProtocol` não é `Sendable` e a `Task` que responde depois da latência precisa passá-lo ao `client`; descartados `@unchecked Sendable` (não resolve a análise de regiões) e `DispatchQueue` (proibido pelas Norms). ADR: [`docs/adr/0007-nonisolated-unsafe-capture-in-the-mock-url-protocol.md`](../../docs/adr/0007-nonisolated-unsafe-capture-in-the-mock-url-protocol.md).
   - Seção "Demo" em Ajustes também no Release, com o `Picker` do cenário de rede — é a forma de mostrar os estados na entrevista.
   - Os 10 idiomas do padrão (`defaults.md`); catalão fica no backlog.
3. **Tratamento de erros:** transporte sem rede (`URLError.notConnectedToInternet`) e o cenário `offline` viram `TaycanCompanionError.offline`; `URLError.timedOut` vira `.timeout`; status HTTP fora de 200 a 299 vira `.server(statusCode:)`; JSON inválido vira `.decoding`; qualquer outro `URLError` vira `.unexpected`; `URLError.cancelled` vira `CancellationError`. O repositório, diante de `.offline`, devolve a lista de carros e a leitura do cache (`VehicleReading` com `isFromCache` verdadeiro) e só lança se não houver cache. O model guarda a última leitura boa: com leitura na tela, o erro vai para o rodapé do herói; sem leitura, para o estado de erro da tela, com "Try Again". Cancelamento (`CancellationError`) nunca vira erro visível. Nenhum erro usa alerta.
4. **Riscos:** runner do GitHub sem o SDK do Mac do Rafael → `xcode-select` para a versão mais nova instalada, nada só do 27 nesta fase, o primeiro PR confirma; estado global do `URLProtocol` no Swift 6 → cada `MockBFF` tem host próprio e registro num `Mutex`, cenário num `Mutex`, uma instância por teste; remoção do banco mexe na composição → a remoção do `FeatureHome` e do banco acontece na mesma operação que entra a `FeatureVehicle`, com build verde antes de seguir; marcas da Porsche num repositório público → aviso em README, Sobre e rodapé, nada de logotipo, fonte ou ícone no git.

## Structure

Targets (regra: features não se importam; só o `AppShell`, o app, o `TaycanCompanionMock` e os testes importam o `TaycanCompanionData`):

| Target | Muda | Depende de |
| --- | --- | --- |
| `TaycanCompanionDomain` | Ganha `Vehicle/` (entidades, `VehicleRepository`); perde `Item`, `Repositories/`, `Flags/RemoteFlag`, `Update/`; `TaycanCompanionError` com os casos de rede | nada |
| `TaycanCompanionData` | Ganha `Network/BFFClient` (extraído na `TCC-002`) e `Vehicles/` (`HTTPVehicleRepository`, DTOs, `VehicleSnapshotCache`, `GarageSelectionStore`); perde `TaycanCompanionDatabase*`, `Store/`, `Showcase/`, `Services/CloudKit*`, `Repositories/SwiftDataItemRepository` | Domain |
| `TaycanCompanionMock` (novo) | `MockBFF` (`Sendable`, `baseURL` com host próprio, cenário num `Mutex`, `session()`), `MockBFFProtocol`, `NetworkScenario` com `Latencies`, fixtures em `Resources/Fixtures/*.json` | Domain |
| `TaycanCompanionDesignSystem` | Tokens de cor novos (`Color+Concept`), tipografia do sistema com `ConceptFont` (registro opcional da Porsche Next); `Chip` com `symbol` opcional; perde `Fonts/` (Bricolage), `Color+Enxame`, `Color+Retro`, `Typography+Emphasis` | nada |
| `FeatureCore` | `AppSection.vehicle` no lugar de `.home`; `Route` vira uma `struct` vazia até a fase 2 (um `enum` sem casos gera warnings); `GuideSheet` com `#if compiler(>=6.4)` para o Xcode 26 do runner; perde `Update/`, `Colors/` (retrô), `Components/Month*`, editor e exportação do exemplo | Domain, DesignSystem, Resource |
| `FeatureVehicle` (novo, no lugar de `FeatureHome`) | `VehicleModel`, `VehicleModel+Text`, `VehicleModel+Freshness`, `VehicleScreen`, `VehicleHero`, `VehicleChips`, `VehicleDetailsSection`, `VehicleTiresSection`, `VehicleErrorView` | Domain, DesignSystem, FeatureCore |
| `FeatureSettings` | `DemoNetwork` e `DemoSection` (cenário de rede), aviso no Sobre; perde `AccentColorSection` e o que lia o Pro e o iCloud | Domain, DesignSystem, Resource, FeatureCore |
| `FeatureGuides` | Textos dos tutoriais trocados para o carro | Domain, DesignSystem, FeatureCore |
| `AppShell` | Monta `VehicleModel` com o repositório; `TaycanCompanionServices` sem banco, cria o `MockBFF` e o repositório uma vez e troca o cenário por `setNetwork(_:)`; deep link `taycancompanion://vehicle` | todas as features, Data, Mock |
| App `TaycanCompanion` | `TaycanCompanionApp.swift` sem CloudKit, atualização e `NewItemIntent`; entitlements vazios; `Info.plist` com "Taycan Companion Concept" | `TaycanCompanionKit` |

Árvore de arquivos criados e alterados (fora as remoções do ADR 0004):

- Raiz: `project.yml`, `project-porsche-fonts.yml` e `.github/workflows/ci.yml` (novos); `.gitignore` com `TaycanCompanion/TaycanCompanion.xcodeproj/`, `Assets/Porsche/`, `**/PorscheNext*` e `**/Porsche*/Fonts/`.
- `scripts/`: `install-xcodegen.sh` e `generate.sh` (novos); `build.sh`, `test.sh`, `ui-test.sh`, `verify.sh` e `lint.sh` geram o projeto antes e aceitam só `ios`, sem web nem admin.
- `TaycanCompanionKit/Package.swift`: targets novos e removidos, `platforms` só iOS.
- `TaycanCompanionDomain/Vehicle/`: `Vehicle`, `VehicleSpec`, `VehicleStatus`, `StateOfCharge`, `PlugState`, `LockState`, `CabinState`, `TirePressures`, `VehicleReading`, `VehicleRepository`.
- `TaycanCompanionData/Network/BFFClient.swift` (extraído do `HTTPVehicleRepository` na `TCC-002`); `TaycanCompanionData/Vehicles/`: `HTTPVehicleRepository`, `VehicleDTO`, `VehicleStatusDTO`, `VehicleSnapshotCache`, `GarageSelectionStore`.
- `TaycanCompanionMock/`: `MockBFF`, `MockBFFProtocol`, `NetworkScenario`, `Resources/Fixtures/vehicles.json`, `taycan-4s-status.json`, `macan-4-electric-status.json` e `broken-status.json` (JSON inválido para os testes de decodificação).
- `TaycanCompanionDesignSystem/`: `Styles/Color+Concept`, `Tokens/Typography`, `Tokens/ConceptFont`, `Components/Chip` (símbolo opcional).
- `FeatureVehicle/`: `VehicleModel`, `VehicleModel+Text`, `VehicleModel+Freshness`, `VehicleScreen`, `VehicleHero`, `VehicleChips`, `VehicleDetailsSection`, `VehicleTiresSection`, `VehicleErrorView`.
- `FeatureSettings/`: `DemoNetwork` e `DemoSection` (novos), `AboutSections` (aviso).
- Testes: `TaycanCompanionDomainTests/StateOfChargeTests`, `VehicleStatusTests`; `TaycanCompanionMockTests/MockBFFProtocolTests` (alvo novo); `TaycanCompanionDataTests/HTTPVehicleRepositoryTests`, `VehicleSnapshotCacheTests`, `GarageSelectionStoreTests`; `TaycanCompanionDesignSystemTests/ConceptFontTests`, `ConceptColorTests`; `FeatureVehicleTests/VehicleModelTests`, `VehicleModelTextTests`, `VehicleModelFreshnessTests` (alvo novo, no lugar de `FeatureHomeTests`); `FeatureSettingsTests/DemoSectionTests`.
- App `TaycanCompanion/TaycanCompanion/`: `TaycanCompanionApp.swift`, `Info.plist`, `TaycanCompanion.entitlements`, `Localizable.xcstrings`, `InfoPlist.xcstrings`, `PrivacyInfo.xcprivacy`.
- Documentos: `README.md`, `AGENTS.md`, `CLAUDE.md`, `CHANGELOG.md`, `docs/architecture.md`, `docs/design-system.md`, `docs/validation.md`, `docs/backlog.md`, `docs/roadmap.md`, `docs/constitution.md`, `docs/adr/`, `spdd/README.md`.

## Operations

1. **Projeto pelo XcodeGen:** criar `project.yml` que reproduz o alvo `TaycanCompanion` e os alvos de teste que ficam (`TaycanCompanionUITests`) com os build settings da skill (`SWIFT_VERSION` 6.0, `SWIFT_DEFAULT_ACTOR_ISOLATION` `MainActor`, `SWIFT_APPROACHABLE_CONCURRENCY` e `SWIFT_UPCOMING_FEATURE_MEMBER_IMPORT_VISIBILITY` `YES`, `ENABLE_DEBUG_DYLIB` `NO`, `IPHONEOS_DEPLOYMENT_TARGET` 26.0, `SUPPORTED_PLATFORMS` `iphoneos iphonesimulator`, `TARGETED_DEVICE_FAMILY` `1,2`), o pacote local `TaycanCompanionKit`, a pasta `Assets/Porsche/Fonts` como recurso pelo `project-porsche-fonts.yml`, incluído com `enable: ${TAYCANCOMPANION_PORSCHE_FONTS}` só quando o `generate.sh` acha a Porsche Next (uma fonte `optional: true` ainda quebra o build sem a pasta), e os schemes compartilhados `Production` e `TaycanCompanionUITests`; criar `scripts/install-xcodegen.sh` (versão estável fixada com checksum SHA-256, binário em `.tools/`) e `scripts/generate.sh`; `build.sh`, `test.sh`, `ui-test.sh` e `verify.sh` chamam o `generate.sh` antes do `xcodebuild` e aceitam só `ios`; tirar o `TaycanCompanion.xcodeproj` do git e pôr no `.gitignore` com `Assets/Porsche/`. Verificação: `scripts/generate.sh && scripts/build.sh Debug ios`.
2. **Aparar o template (ADR 0004), sem tocar ainda no `FeatureHome`, no `Item` e no banco:** remover loja e assinatura, CloudKit (entitlements, `CloudKitFlagSource`, `CloudKitAppReleaseSource`, `+CloudSchema`, o `cloudSync` do banco, que passa a ser só local), atualização obrigatória (domínio, `FeatureCore/Update`, `UpdateRequiredScreen`, testes), `site/`, `bridge/`, `admin/`, `docs/app-store/`, os scripts de web, loja e App Store, a configuração `site` do `.claude/launch.json`, as permissões deles no `.claude/settings.json` e o `TaycanCompanionStoreTests` do `.swiftlint.yml`; `FeatureFlags` só com a fonte local. Depende de: 1. Verificação: `scripts/verify.sh --quick`.
3. **CI no GitHub Actions:** criar `.github/workflows/ci.yml` (nome `CI`; gatilhos `pull_request` para `development` e `main` e `push` na `development`; `runs-on: macos-26` ou o mais novo disponível; passos checkout, `xcode-select` para o Xcode mais novo do runner com `xcodebuild -version` no log, cache de `.tools/` e do SwiftPM, `scripts/lint.sh`, `scripts/generate.sh`, `scripts/build.sh Debug ios`, `scripts/test.sh`, `scripts/audit.sh`, upload do `.xcresult` como artefato; actions fixadas pelo SHA do commit; `permissions: contents: read`; sem segredos); apagar `ci_scripts/`. Depende de: 1. Verificação: `scripts/verify.sh --full` local e, com o remoto criado, o workflow verde no PR.
4. [P] **Design system inspirado no PDS (ADR 0002):** `Color+Concept` com os tokens `conceptPrimary`, `conceptBackground`, `conceptSurface`, `conceptContrastLow`, `conceptContrastMedium`, `conceptContrastHigh`, `conceptSuccess`, `conceptWarning`, `conceptError`, `conceptInfo`, cada um com valor claro e escuro e contraste AA (4,5:1) do texto sobre o fundo; `ConceptFont.register()` procura `PorscheNext-*.otf` no `Bundle.main` e registra por CoreText, e `Font.concept(_:weight:)` devolve a Porsche Next se registrada e a fonte do sistema caso contrário, sempre `relativeTo:` o estilo; `emphasisTitle(_:)` e os estilos de botão passam a usar `Font.concept`; o `Chip` ganha `symbol` opcional (símbolo oculto do VoiceOver ao lado do texto); remover a Bricolage, o `OFL.txt`, `Color+Enxame`, `Color+Retro`, `RetroColor*`, `ColorSection`, `AccentColorSection` e o `tint` escolhível de Aparência (o `appTint` fica o `conceptPrimary`); testes de contraste e de fallback sem a fonte. Verificação: `scripts/test.sh --affected`.
5. **Domínio do carro:** criar as entidades de Entities com `init` que valida (`StateOfCharge` recorta para 0 a 100 e expõe `isLow` com 20 ou menos), `VehicleRepository` com `vehicles() async throws -> [Vehicle]` e `status(for: VehicleID) async throws -> VehicleReading`, e os casos `offline`, `timeout`, `server(statusCode: Int)`, `decoding` e `unexpected` no `TaycanCompanionError`, com "This is taking too long. Try again." no `timeout` e "Couldn't reach your car" nos outros; testes dos limites 0, 20, 21 e 100 e da igualdade das entidades. Verificação: `scripts/test.sh --affected`.
6. [P] **BFF simulado (ADR 0005):** target `TaycanCompanionMock` com `NetworkScenario` (`normal`, `slow`, `offline`, `serverError`; `Latencies.standard` com 0,3 s e 3 s, `.instant` nos testes), o `MockBFF` (`Sendable`; `init(scenario:latencies:now:)`; cenário num `Mutex`; `baseURL` `https://<uuid>.bff.taycancompanion.invalid/api/v1`; `session()` efêmera com o `MockBFFProtocol` e `timeoutIntervalForRequest` de 10 s) e o `MockBFFProtocol` (subclasse de `URLProtocol` que acha o `MockBFF` pelo host num registro em `Mutex`, com a captura do ADR 0007) que responde `GET /api/v1/vehicles` e `GET /api/v1/vehicles/{id}/status` com as fixtures, `read_at` reescrito para a hora do pedido, 404 para `id` desconhecido, 405 para método que não é `GET`, 500 no `serverError`, `URLError.notConnectedToInternet` no `offline` e `URLError.timedOut` quando a latência passa do limite; fixtures do Taycan 4S e do Macan 4 Electric com os valores da análise e `broken-status.json`. Desde a `TCC-003`, as fixtures de status trazem a `location` do carro ("Home · Eixample"), e o status recalcula o `estimated_range_km` pela carga simulada, na proporção da fixture (452 km a 78% no Taycan, 98 km a 18% no Macan), quando a simulação da carga tem leitura viva. Testes de cada rota e cenário. Verificação: `scripts/test.sh --affected`.
7. **Repositório HTTP e cache:** `VehicleDTO` e `VehicleStatusDTO` `Codable` (`snake_case`, datas ISO 8601, unidades explícitas no JSON) com o mapeamento para o domínio, o `charging_ends_at` opcional no status desde a `TCC-002` e a `location` opcional desde a `TCC-003` (o cache sem ela continua lido); `HTTPVehicleRepository` (`Sendable`, recebe `baseURL`, `URLSession` e o cache, ou um `BFFClient` e o cache) que chama as rotas pelo `BFFClient` (`get`, o status HTTP e o mapeamento de `URLError`, extraídos na `TCC-002` sem mudar o comportamento), decodifica, grava a leitura boa no `VehicleSnapshotCache` e, em `.offline`, devolve o cache com `isFromCache`; e, em `.offline`, também devolve a lista de carros guardada; `VehicleSnapshotCache` é um `actor` que lê e grava `vehicle-<id>.json` e `vehicles.json` (e, desde a `TCC-002`, `charging-<id>.json`, pelo prefixo do arquivo; desde a `TCC-003`, `trips-<id>.json` e `charger-map.json`, gravados com `.completeFileProtection`) numa pasta injetável (Application Support no app, pasta temporária nos testes); `GarageSelectionStore` lê e grava o `id` escolhido em `UserDefaults` (chave `taycancompanion.garage.selectedVehicle`, suíte injetável). `URLError` que não é de conexão nem de tempo vira `.unexpected`. Testes contra o `MockBFF` para sucesso, 500, offline com e sem cache, abertura a frio offline com e sem cache, tempo esgotado (configuração com limite curto), JSON inválido e cancelamento. Depende de: 5, 6. Verificação: `scripts/test.sh --affected`.
8. **Feature Vehicle no lugar do exemplo:** criar `FeatureVehicle` com o `VehicleModel` (`@MainActor @Observable`; estado `vehicles`, `selectedID`, `reading`, `phase` carregando/pronto/erro, `refreshError`; ações `load()`, `refresh()` e `select(_:)`, que grava a escolha; a escolha salva inválida cai no primeiro carro no próprio model; a leitura só é publicada se o `id` ainda é o escolhido; relógio injetável), `VehicleModel+Text` (textos de herói, chips, detalhes, rótulo de VoiceOver, unidades pela `Locale.app`) e `VehicleModel+Freshness` (`current` até 15 min inclusive, `stale` depois, "N d ago" passadas 24 h, `offline` com cache), e as views `VehicleScreen` (`AdaptiveList`, `toolbarTitleMenu` com os carros, "Refresh" na toolbar, `refreshable`, `.task(id: selectedID)`, que cancela a leitura anterior na troca, e o placeholder lido como "Loading the car's status"), `VehicleHero`, `VehicleChips`, `VehicleDetailsSection`, `VehicleTiresSection` e `VehicleErrorView`; remover `FeatureHome`, `Item`, o banco SwiftData, `ShowcaseData`, `NewItemIntent` e o atalho, `Route.item` (o `Route` fica uma `struct` vazia) e o link `items`; `AppSection.vehicle` (símbolo `car.side`) e `taycancompanion://vehicle`; `AppShell` e `TaycanCompanionApp` montam o repositório com o `MockBFF`, o cache e o `GarageSelectionStore`; o `GuideSheet` ganha `#if compiler(>=6.4)` para compilar no Xcode 26 do runner. Testes do model cobrindo cada linha de Requirements que não é visual (chips, limites de bateria e de frescor, erro com e sem leitura, offline, troca durante a leitura, escolha lembrada e inválida, unidades en-US e de-DE, rótulo de VoiceOver). Depende de: 4, 7. Verificação: `scripts/verify.sh --quick`.
9. **Ajustes da demo:** `DemoNetwork` (espelho do `NetworkScenario`) e `DemoSection` com o `Picker` "Network" ("Normal", "Slow", "Offline", "Server error") ligado ao cenário do `MockBFF` pelo `SettingsModel.onNetworkChange` e o `TaycanCompanionServices.setNetwork(_:)`, e o rodapé "Simulates the car's connection. No data leaves this device."; Sobre com os dois textos de aviso e o rodapé do app com a linha curta; Aparência só com o tema (sistema, claro, escuro); tutoriais do `FeatureGuides` falando do carro e da demo. Testes do `SettingsModel` para o cenário. Depende de: 6, 8. Verificação: `scripts/test.sh --affected`.
10. **Textos nos 10 idiomas:** `scripts/build.sh Debug ios` e `scripts/strings.sh`; traduzir cada chave nova em pt-BR, es, de, fr, it, ja, ko, zh-Hans e ru pela terminologia fixa (`localization.md`), apagar as chaves sem uso, `InfoPlist.xcstrings` com o nome "Taycan Companion Concept", tirar o `AppShortcuts.xcstrings` e a linha dele do `.byescaleira-sdd.json` se não sobrar atalho. Depende de: 8, 9. Cobre: a linha do catálogo `translated`. Verificação: `scripts/audit.sh`.
11. **Documentos:** `README.md` reescrito em inglês (o que é, o aviso de marca, capturas, stack da vaga com onde cada item aparece no código, como rodar com `scripts/generate.sh`, a pasta opcional `Assets/Porsche/`, como foi feito com IA pelo SPDD com links para análise, canvas, revisão, ADRs e PR); `AGENTS.md` e `CLAUDE.md` com o CI, o XcodeGen, as plataformas e os comandos novos; `docs/architecture.md`, `docs/design-system.md` e `docs/validation.md` no estado novo; `docs/backlog.md`, `docs/roadmap.md`, `CHANGELOG.md` (`Unreleased`); ADRs 0002 a 0006 em **Aceito** e a constituição revisada no mesmo commit; `spdd/README.md` com a linha `TCC-001`. Depende de: 1 a 10. Verificação: `grep -rn "Xcode Cloud\|CloudKit\|Bricolage\|FeatureHome" AGENTS.md README.md docs/architecture.md docs/design-system.md` sem resultado fora do histórico.
12. **Validação da fase e PR:** `scripts/verify.sh --full`; capturas no simulador (pelo sim-monitor) da aba Vehicle do Taycan e do Macan, do estado de erro, do offline e dos Ajustes em claro, escuro e AX3, reduzidas com `sips -Z 1200`, em `docs/evidence/TCC-001/`, e no iPhone físico quando disponível; roteiros de VoiceOver, AX5 e Reduzir movimento em `docs/evidence/TCC-001/qa.md`; `spdd-code-review` e `/byescaleira-workspace:review` juntos sobre o diff; correções pelo caminho certo; PR para a `development` com o modelo da skill `sdd` (ou `docs/evidence/TCC-001/pr.md` e merge local sem remoto). Depende de: 11. Cobre: as linhas visuais de Requirements e a linha do CI.

## Norms

- Constituição, regra 3: um target por feature; `FeatureVehicle` e `FeatureSettings` não se importam e não importam o `TaycanCompanionData` nem o `TaycanCompanionMock`; o `VehicleModel` é `@MainActor @Observable`, injetado por `@Environment(VehicleModel.self)`, com `@Bindable var model = model` dentro do `body`; toda formatação, texto, unidade e regra de frescor mora no model; cada view com uma seção.
- Constituição, regra 4, e `code-style.md`: zero comentários, zero warnings no Swift 6 com concorrência estrita; nenhum `@unchecked Sendable`, `nonisolated(unsafe)` ou `@preconcurrency` sem um ADR (a única exceção é a do ADR 0007); nada de `DispatchQueue` nem de `Task.detached`; `async`/`await` de ponta a ponta; tokens do design system em vez de números soltos (espaços, raios, opacidades, tamanhos e cores).
- Concorrência: entidades e DTOs `Sendable`; o cache é `actor`; o estado mutável do `MockBFF` e do `MockBFFProtocol` fica num `Mutex` (`Synchronization`); o repositório é `Sendable` sem estado mutável próprio; na troca de carro a `.task(id:)` da tela cancela a leitura anterior e o model confere o `id` antes de publicar.
- Constituição, regra 5, e ADR 0002: tokens `concept*` para toda cor; `Font.concept` para toda ênfase, sempre com Dynamic Type; nenhum asset da Porsche; `ProgressBar` para a carga, nunca anel, nunca `ProgressView(value:)`; toolbar sem `.fill` (`arrow.clockwise` para "Refresh", `car.side` na aba); chips pelo `Chip`, com o símbolo pelo parâmetro `symbol`; rodapés que explicam; `AdaptiveList` para os detalhes; Reduzir movimento desliga o preenchimento da barra e o `numericText` (`motion-and-lottie.md`); layout de iPhone em retrato, paisagem e dobrável e de iPad em Split View (`adaptive-layout.md`).
- `accessibility.md`: herói combinado num elemento com o rótulo da definição de pronto; chips com rótulo de texto e símbolos `accessibilityHidden`; alvos de toque de 44 pt; estado de erro com o botão focável; contraste AA nos tokens; AX5 sem corte.
- Constituição, regra 6, e `localization.md`: `Text("Key")` nas telas e `String(appLocalized:)` nos models; números e unidades por `FormatStyle` com `Locale.app`; plurais por variação ("1 min ago", "5 min ago"); 10 idiomas `translated`; terminologia fixa para "state of charge", "range", "plugged in".
- `testing.md`: Swift Testing (`@Test`, `#expect`, `@Suite`), um alvo de teste por alvo, testes determinísticos (relógio, pasta de cache e `UserDefaults` injetados; cada teste com a própria `URLSessionConfiguration`), nomes que dizem o cenário da definição de pronto.
- `architecture.md`, "Receita: adicionar uma feature": `FeatureVehicle` no `Package.swift`, no `AppShell`, no `AppSection` e no `docs/architecture.md` no mesmo commit.
- Git e processo (constituição, regras 2 e 8): commits na `feature/tcc-001-foundation`, cada um com `Canvas: spdd/prompt/TCC-001-202611281410-[Feat]-foundation-vehicle-status.md` no corpo; a análise e este canvas no primeiro commit de código; nada fora deste canvas; ideia nova vai para o `docs/backlog.md`.

## Safeguards

- **Funcional:** a carga mostrada fica sempre entre 0% e 100%; "Low battery" aparece com 20% ou menos e nunca com 21% ou mais; a leitura é "Updated" até 15 min inclusive e "Last reading" depois; a resposta de um carro nunca aparece na tela de outro; uma falha de atualização nunca apaga a leitura que está na tela; nenhuma falha abre alerta; a escolha salva inválida nunca deixa a tela vazia.
- **Desempenho:** o cenário `normal` responde em 0,3 s e a tela mostra a leitura em menos de 1 s depois da resposta; nenhum placeholder aparece por menos de 1 s numa atualização com leitura na tela; o tempo limite por pedido é 10 s; o build Debug iOS do CI não passa de 15 min.
- **Segurança e privacidade:** nenhum pedido sai do aparelho (o `MockBFFProtocol` responde a todo pedido de um host `*.bff.taycancompanion.invalid` registrado, o domínio `.invalid` nunca resolve, e o app não tem outra `URLSession`); nenhum dado da pessoa é coletado, salvo ou logado; o `PrivacyInfo.xcprivacy` declara só as APIs de motivo obrigatório usadas (`UserDefaults`; o cache não lê data de arquivo) e "Data Not Collected"; o workflow tem `permissions: contents: read`, não usa segredos e não assina; `git ls-files` nunca lista nada em `Assets/Porsche/` nem arquivos `PorscheNext*`, e nenhum script ou agente baixa assets da Porsche.
- **Integração e compatibilidade:** não há versão publicada, então nada quebra para pessoas. **QUEBRA** no repositório: o `.xcodeproj` sai do git (quem clona roda `scripts/generate.sh`, passo no README), o link `taycancompanion://items` e o atalho "New Item" deixam de existir, as chaves do exemplo saem do catálogo e o banco SwiftData some, sem migração porque nunca guardou dado de ninguém. As rotas do BFF são `/api/v1/...` desde já.
- **Fora do escopo:** iniciar, parar ou programar a carga; Live Activity, widgets, App Intents e atalhos; viagens, carregadores, MapKit e localização; trancar, destrancar e climatização remota; conta, login e qualquer API real; SwiftData e CloudKit; Mac e visionOS; testes de snapshot e de interface novos, Fastlane, SwiftFormat de terceiros e qualquer dependência nova além do Lottie que já existe; o idioma catalão; o ícone do app novo (fica o do template até uma mudança própria).
