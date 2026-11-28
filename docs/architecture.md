# Arquitetura

O Taycan Companion Concept segue a arquitetura padrão dos apps do Rafael (skill `byescaleira-sdd`, `references/architecture.md`): um projeto Xcode fino, gerado pelo XcodeGen, que entrega a janela ao pacote `TaycanCompanionKit`, com um target por feature. As features não se importam; navegam pedindo uma `Route` ao `AppShell`. Models `@MainActor @Observable` chegam às telas pelo `Environment`. As decisões estão em [adr/](adr/README.md); o que muda em cada fase, em [spdd/](../spdd/README.md).

- **Plataformas:** iPhone e iPad, iOS e iPadOS 26 ou mais novo ([ADR 0006](adr/0006-iphone-and-ipad-only.md)).
- **Swift:** 6 com concorrência estrita; o app tem isolamento padrão na main actor e o pacote, `nonisolated`, com `@MainActor` explícito em models e telas.
- **Dependências externas:** só o Lottie (`lottie-spm`), no `FeatureCore`.
- **Dados:** nenhum dado da pessoa. O estado do carro vem de uma API REST simulada dentro do app ([ADR 0005](adr/0005-simulated-bff-for-vehicle-data.md)); a última leitura boa de cada carro fica num JSON na Application Support, e o carro escolhido, no `UserDefaults`.

## Repositório

```text
taycan-companion/
├── project.yml                          projeto do app para o XcodeGen (scripts/generate.sh)
├── project-porsche-fonts.yml            inclusão opcional de Assets/Porsche/Fonts (fora do git)
├── TaycanCompanion.xcworkspace          projeto gerado + pacote; scheme TaycanCompanionKitTests
├── TaycanCompanion/
│   ├── TaycanCompanion.xcodeproj        gerado, fora do git
│   ├── TaycanCompanion/                 TaycanCompanionApp.swift, Info.plist, Assets, ícone, catálogos de texto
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
    Shell --> Settings[FeatureSettings]
    Shell --> Guides[FeatureGuides]
    Shell --> Data[TaycanCompanionData]
    Shell --> Mock[TaycanCompanionMock]
    Vehicle --> Core[FeatureCore]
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
| `TaycanCompanionDomain` | Entidades do carro (`Vehicle`, `VehicleSpec`, `VehicleStatus`, `StateOfCharge`, `PlugState`, `LockState`, `CabinState`, `TirePressures`, `VehicleReading`), o protocolo `VehicleRepository`, `TaycanCompanionError`, `AppLanguage`/`String(appLocalized:)` | nada |
| `TaycanCompanionData` | `HTTPVehicleRepository` (`URLSession`, DTOs `Codable`, erros tipados), `VehicleSnapshotCache` (`actor`, JSON na Application Support), `GarageSelectionStore` (`UserDefaults`) | Domain |
| `TaycanCompanionMock` | BFF simulado: `MockBFF` (cenário de rede num `Mutex`, latência, `baseURL` própria), `MockBFFProtocol` (`URLProtocol` que responde às rotas `/api/v1`) e as fixtures JSON | Domain |
| `TaycanCompanionDesignSystem` | Tokens `concept*` inspirados no Porsche Design System, `ConceptFont` (Porsche Next opcional, fonte do sistema por padrão), estilos, layouts e componentes sem regra de negócio | nada |
| `TaycanCompanionResource` | Prévia do ícone e animações Lottie embutidas | nada |
| `FeatureCore` | `SessionModel` (o repositório do carro), navegação (`Route`, `AppSection`, `TaycanCompanionNavigation`), `FeatureFlag`/`FeatureFlags` locais, guias (`Guide*`), `EmptyStateView`, `errorAlert`, `TaycanCompanionAnimationView` | Domain, DesignSystem, Resource, Lottie |
| `FeatureVehicle` | Aba Vehicle: `VehicleModel` (carga, troca de carro, frescor da leitura, textos e unidades em `VehicleDisplay`) e as telas | Domain, DesignSystem, FeatureCore |
| `FeatureGuides` | `GuideScreen` e as páginas dos tutoriais | Domain, DesignSystem, FeatureCore |
| `FeatureSettings` | Ajustes: Aparência (tema), Idioma, Demo (rede simulada), Guias, Sobre (aviso de marca), Desenvolvedor (flags, só em Debug) | Domain, DesignSystem, Resource, FeatureCore |
| `AppShell` | `TaycanCompanionWindow`, `MainScreen`, `SectionStack`, `SectionScreen`, `RouteScreen`, `InspectorScreen`, `SplashScreen`/`LaunchProgress`, `DeepLinks`, `TaycanCompanionServices` (o BFF simulado e o repositório) | todas as features, Data, Mock |

`Route` é uma `struct` sem destinos até a fase 2 trazer a primeira rota (a programação da carga); a infraestrutura de navegação continua compilando e testada.

## Rede e dados

1. `TaycanCompanionServices` cria um `MockBFF`, que registra uma `baseURL` própria (`https://<id>.bff.taycancompanion.invalid/api/v1`) no `MockBFFProtocol`.
2. O `HTTPVehicleRepository` chama `GET /vehicles` e `GET /vehicles/{id}/status` pela `URLSession` que o BFF configura (só o `MockBFFProtocol`, 10 s de tempo limite). Nada sai do aparelho.
3. Status fora de 200 a 299 vira `TaycanCompanionError.server`, tempo esgotado vira `.timeout`, falta de rede vira `.offline` e JSON inválido, `.decoding`. Em `.offline`, o repositório devolve a última leitura do cache, marcada `isFromCache`.
4. O `VehicleModel` mostra a leitura, guarda a última boa quando uma atualização falha e ignora a resposta de um carro que não é mais o escolhido.
5. Ajustes › Demo troca o cenário do BFF (`normal`, `slow`, `offline`, `serverError`).

## Links

| Link | Abre |
| --- | --- |
| `taycancompanion://vehicle` | Aba Vehicle |
| `taycancompanion://settings` | Ajustes |

## Integração contínua

GitHub Actions (`.github/workflows/ci.yml`, [ADR 0003](adr/0003-github-actions-and-xcodegen-instead-of-xcode-cloud.md)) em pull request para `development` e `main` e em push na `development`: lint (`swift-format` e SwiftLint estrito), geração do projeto pelo XcodeGen 2.46.0, build iOS, a suíte `TaycanCompanionKitTests` num simulador de iPhone e a auditoria. O runner usa o Xcode mais novo instalado nele (26.6 em 2026-11-28); API só do SDK 27 fica atrás de `#if compiler(>=6.4)` e `#available(iOS 27, *)`.

## Receita: nova feature

Siga `references/architecture.md › Receita: adicionar uma feature` da skill `byescaleira-sdd`: domínio, dados, target `Feature<Nome>` com model e telas, `Package.swift`, `Route`/`AppSection`, flag se não estiver pronta, testes e `TestableReference` no scheme `TaycanCompanionKitTests`, textos nos 10 idiomas. Mudança de alvo do app (uma extensão, por exemplo) entra no `project.yml`. A mudança começa pela análise e pelo REASONS Canvas em `spdd/` (ok do usuário antes do código), e as decisões duradouras viram ADR em `docs/adr/`.
