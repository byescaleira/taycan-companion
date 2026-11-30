# Arquitetura

O Taycan Companion Concept segue a arquitetura padrão dos apps do Rafael (skill `byescaleira-sdd`, `references/architecture.md`): um projeto Xcode fino, gerado pelo XcodeGen, que entrega a janela ao pacote `TaycanCompanionKit`, com um target por feature. As features não se importam; navegam pedindo uma `Route` ao `AppShell`. Models `@MainActor @Observable` chegam às telas pelo `Environment`. As decisões estão em [adr/](adr/README.md); o que muda em cada fase, em [spdd/](../spdd/README.md).

- **Plataformas:** iPhone e iPad, iOS e iPadOS 26 ou mais novo ([ADR 0006](adr/0006-iphone-and-ipad-only.md)).
- **Swift:** 6 com concorrência estrita; o app tem isolamento padrão na main actor e o pacote, `nonisolated`, com `@MainActor` explícito em models e telas.
- **Dependências externas:** só o Lottie (`lottie-spm`), no `FeatureCore`.
- **Dados:** nenhum dado da pessoa. O estado do carro e a carga vêm de uma API REST simulada dentro do app ([ADR 0005](adr/0005-simulated-bff-for-vehicle-data.md)); a última leitura boa de cada carro e a sessão de carga ficam em JSON na Application Support, e o carro escolhido, no `UserDefaults`.
- **Live Activity:** a extensão `TaycanCompanionWidgets` mostra a carga na tela bloqueada e na Dynamic Island, atualizada só pelo app, sem push nem servidor ([ADR 0008](adr/0008-local-live-activity-without-push.md)).

## Repositório

```text
taycan-companion/
├── project.yml                          projeto do app para o XcodeGen (scripts/generate.sh)
├── project-porsche-fonts.yml            inclusão opcional de Assets/Porsche/Fonts (fora do git)
├── TaycanCompanion.xcworkspace          projeto gerado + pacote; scheme TaycanCompanionKitTests
├── TaycanCompanion/
│   ├── TaycanCompanion.xcodeproj        gerado, fora do git
│   ├── TaycanCompanion/                 TaycanCompanionApp.swift, Info.plist, Assets, ícone, catálogos de texto
│   ├── TaycanCompanionWidgets/          extensão da Live Activity da carga (WidgetKit, catálogo próprio)
│   ├── Shared/                          StopChargingIntent, compilado no app e na extensão
│   └── TaycanCompanionUITests/          testes de interface (fase 4)
├── TaycanCompanionKit/                  Package.swift, Sources/<Target>, Tests/<Target>Tests
├── .github/workflows/ci.yml             GitHub Actions: lint, geração, build, testes e auditoria
├── scripts/                             generate, build, test, lint, format, strings, icons, animations, simulator
├── spdd/                                README.md (índice), analysis/, prompt/ (canvases), review/, requirements/
└── docs/                                brief, constituição, ADRs, evidências, este arquivo, design system, backlog, roadmap
```

## Camadas

```mermaid
flowchart TD
    App[TaycanCompanion app] --> Shell[AppShell]
    Shell --> Vehicle[FeatureVehicle]
    Shell --> Charging[FeatureCharging]
    Shell --> Settings[FeatureSettings]
    Shell --> Guides[FeatureGuides]
    Shell --> Data[TaycanCompanionData]
    Shell --> Mock[TaycanCompanionMock]
    Vehicle --> Core[FeatureCore]
    Charging --> Core
    Widgets[TaycanCompanionWidgets] --> Domain
    Widgets --> DS
    Settings --> Core
    Guides --> Core
    Core --> Domain[TaycanCompanionDomain]
    Core --> DS[TaycanCompanionDesignSystem]
    Core --> Resource[TaycanCompanionResource]
    Data --> Domain
    Mock --> Domain
```

## Targets

| Target | Responsabilidade | Depende de |
| --- | --- | --- |
| `TaycanCompanionDomain` | Entidades do carro (`Vehicle`, `VehicleSpec`, `VehicleStatus`, `StateOfCharge`, `PlugState`, `LockState`, `CabinState`, `TirePressures`, `VehicleReading`), a carga (`ChargingSession`, `ChargeLimit`, `DepartureSchedule`, `ChargerKind`, `ChargingCurve`, `ChargingEstimate`, `ChargingActivityPlan`, `ChargingActivityAttributes`, `ChargingCommands`), os protocolos `VehicleRepository` e `ChargingRepository`, `TaycanCompanionError`, `AppLanguage`/`String(appLocalized:)` | nada |
| `TaycanCompanionData` | `BFFClient` (`URLSession`, `GET`, `POST` e `PUT`, erros tipados, 409 e 422 lidos do corpo), `HTTPVehicleRepository` e `HTTPChargingRepository` (DTOs `Codable`), `VehicleSnapshotCache` (`actor`, JSON na Application Support), `GarageSelectionStore` (`UserDefaults`) | Domain |
| `TaycanCompanionMock` | BFF simulado: `MockBFF` (cenário de rede num `Mutex`, latência, `baseURL` própria, rotas de carga), `MockBFFProtocol` (`URLProtocol` que responde às rotas `/api/v1`), `ChargingSimulator` (`actor` com a sessão, o limite, a programação e o carregador de cada carro, salvo em JSON) e as fixtures JSON | Domain |
| `TaycanCompanionDesignSystem` | Tokens `concept*` inspirados no Porsche Design System, `ConceptFont` (Porsche Next opcional, fonte do sistema por padrão), estilos, layouts e componentes sem regra de negócio | nada |
| `TaycanCompanionResource` | Prévia do ícone e animações Lottie embutidas | nada |
| `FeatureCore` | `SessionModel` (o repositório do carro), navegação (`Route`, `AppSection`, `TaycanCompanionNavigation`), `FeatureFlag`/`FeatureFlags` locais, guias (`Guide*`), `EmptyStateView`, `errorAlert`, `TaycanCompanionAnimationView` | Domain, DesignSystem, Resource, Lottie |
| `FeatureVehicle` | Aba Vehicle: `VehicleModel` (carga, troca de carro, frescor da leitura, textos e unidades em `VehicleDisplay`) e as telas | Domain, DesignSystem, FeatureCore |
| `FeatureCharging` | Aba Charging: `ChargingModel` (comandos, programação, releitura a cada 10 s, plano da Live Activity), `ChargingActivityTracking` e o adaptador `ActivityKitChargingActivities`, e as telas | Domain, DesignSystem, FeatureCore |
| `FeatureGuides` | `GuideScreen` e as páginas dos tutoriais | Domain, DesignSystem, FeatureCore |
| `FeatureSettings` | Ajustes: Aparência (tema), Idioma, Demo (rede, carregador por carro e velocidade simulados), Guias, Sobre (aviso de marca), Desenvolvedor (flags, só em Debug) | Domain, DesignSystem, Resource, FeatureCore |
| `AppShell` | `TaycanCompanionWindow`, `MainScreen`, `SectionStack`, `SectionScreen`, `RouteScreen`, `InspectorScreen`, `SplashScreen`/`LaunchProgress`, `DeepLinks`, `TaycanCompanionServices` (o BFF simulado, os repositórios, o adaptador da Live Activity e o comando de parar da atividade) | todas as features, Data, Mock |

`Route` continua uma `struct` sem destinos: a programação da carga é uma folha da aba Charging, não uma rota. A Vehicle abre a Charging pelo link `taycancompanion://charging`, porque as features não se importam.

## Rede e dados

1. `TaycanCompanionServices` cria um `MockBFF`, que registra uma `baseURL` própria (`https://<id>.bff.taycancompanion.invalid/api/v1`) no `MockBFFProtocol`.
2. O `HTTPVehicleRepository` chama `GET /vehicles` e `GET /vehicles/{id}/status` pela `URLSession` que o BFF configura (só o `MockBFFProtocol`, 10 s de tempo limite). Nada sai do aparelho.
3. Status fora de 200 a 299 vira `TaycanCompanionError.server`, tempo esgotado vira `.timeout`, falta de rede vira `.offline` e JSON inválido, `.decoding`. Em `.offline`, o repositório devolve a última leitura do cache, marcada `isFromCache`.
4. O `VehicleModel` mostra a leitura, guarda a última boa quando uma atualização falha e ignora a resposta de um carro que não é mais o escolhido.
5. Ajustes › Demo troca o cenário do BFF (`normal`, `slow`, `offline`, `serverError`), o carregador de cada carro e a velocidade (`Real time` ou `Fast`, 60×).
6. A carga: `GET /vehicles/{id}/charging`, `POST .../charging/start` e `.../stop`, `PUT .../charging/settings`. O `ChargingSimulator` calcula a carga pela `ChargingCurve` desde a hora de início, para no limite, começa sozinho na hora da programação e é a fonte da carga e da tomada do `GET /status`. Comandos nunca usam o cache; 409 vira `notPluggedIn` ou `atLimit`, 422 vira `invalidLimit`.
7. Cada leitura da Charging passa pelo `ChargingActivityPlan` (`start`, `update`, `end` ou `keep`, nunca para trás), que o `ActivityKitChargingActivities` executa com `pushType: nil` e `staleDate` de 10 min. O botão "Stop" da atividade é o `StopChargingIntent`, que roda no processo do app pelo `ChargingCommands`. Na abertura, o app encerra as atividades de cargas que já terminaram.

## Links

| Link | Abre |
| --- | --- |
| `taycancompanion://vehicle` | Aba Vehicle |
| `taycancompanion://charging` | Aba Charging (também o destino da Live Activity) |
| `taycancompanion://settings` | Ajustes |

## Integração contínua

GitHub Actions (`.github/workflows/ci.yml`, [ADR 0003](adr/0003-github-actions-and-xcodegen-instead-of-xcode-cloud.md)) em pull request para `development` e `main` e em push na `development`: lint (`swift-format` e SwiftLint estrito), geração do projeto pelo XcodeGen 2.46.0, build iOS, a suíte `TaycanCompanionKitTests` num simulador de iPhone e a auditoria. O runner usa o Xcode mais novo instalado nele (26.6 em 2026-11-28); API só do SDK 27 fica atrás de `#if compiler(>=6.4)` e `#available(iOS 27, *)`.

## Receita: nova feature

Siga `references/architecture.md › Receita: adicionar uma feature` da skill `byescaleira-sdd`: domínio, dados, target `Feature<Nome>` com model e telas, `Package.swift`, `Route`/`AppSection`, flag se não estiver pronta, testes e `TestableReference` no scheme `TaycanCompanionKitTests`, textos nos 10 idiomas. Mudança de alvo do app (uma extensão, por exemplo) entra no `project.yml`. A mudança começa pela análise e pelo REASONS Canvas em `spdd/` (ok do usuário antes do código), e as decisões duradouras viram ADR em `docs/adr/`.
