# Arquitetura

O TaycanCompanion segue a arquitetura padrão dos apps do Rafael (skill `byescaleira-sdd`, `references/architecture.md`): um projeto Xcode fino que abre o banco e entrega a janela ao pacote `TaycanCompanionKit`, com um target por feature. As features não se importam; navegam pedindo uma `Route` ao `AppShell`. Models `@MainActor @Observable` chegam às telas pelo `Environment`.

## Repositório

```text
taycancompanion/
├── TaycanCompanion.xcworkspace          projeto + pacote; scheme compartilhado TaycanCompanionKitTests
├── TaycanCompanion/
│   ├── TaycanCompanion.xcodeproj        target TaycanCompanion (pasta sincronizada); scheme Production
│   └── TaycanCompanion/                 TaycanCompanionApp.swift, Info.plist, entitlements, Assets, TaycanCompanionIcon.icon, Localizable.xcstrings
├── TaycanCompanionKit/                  Package.swift, Sources/<Target>, Tests/<Target>Tests
├── scripts/                     build, lint, format, test, strings, icons, animations, simulator
├── ci_scripts/                  Xcode Cloud
├── spdd/                        README.md (índice), analysis/, prompt/ (canvases), review/, requirements/
└── docs/                        constitution, adr/, evidence/, este arquivo, design-system, backlog, roadmap
```

## Targets

| Target | Responsabilidade | Depende de |
| --- | --- | --- |
| `TaycanCompanionDomain` | Entidades (`Item`), valores (`YearMonth`), protocolos de repositório, `TaycanCompanionError`, `AppLanguage`/`String(appLocalized:)`, `RemoteFlag` | nada |
| `TaycanCompanionData` | `TaycanCompanionDatabase` (SwiftData + CloudKit `iCloud.taycancompanion`, arquivo `TaycanCompanion.store` na Application Support do app, nunca no App Group), `TaycanCompanionStore` (`@ModelActor`), entidades `@Model`, schema versionado, repositórios, `CloudKitFlagSource` | Domain |
| `TaycanCompanionDesignSystem` | Tokens, estilos, modifiers, layouts e componentes sem regra de negócio | nada |
| `TaycanCompanionResource` | Prévia do ícone e animações Lottie embutidas (`TaycanCompanionResourceAnimation`) | nada |
| `FeatureCore` | `SessionModel`, navegação (`Route`, `AppSection`, `TaycanCompanionNavigation`, `\.open`, `\.close`), `FeatureFlag`/`FeatureFlags`, guias (`Guide*`), `EmptyStateView`, `MonthPicker`, editor (`EditorStatus`, `EditorActions`, `editorLifecycle`), `errorAlert`, cores retrô, `TaycanCompanionAnimationView` | Domain, DesignSystem, Resource, Lottie |
| `FeatureHome` | Início: herói, lista e estado vazio; editor de exemplo (`ItemEditorModel`) | Domain, DesignSystem, FeatureCore |
| `FeatureGuides` | `GuideScreen` e páginas dos tutoriais | Domain, DesignSystem, FeatureCore |
| `FeatureSettings` | Ajustes: Aparência (tema, cor de destaque), Idioma, Guias, Sobre, Desenvolvedor (flags) | Domain, DesignSystem, Resource, FeatureCore |
| `AppShell` | `TaycanCompanionWindow`, `MainScreen`, `SectionStack`, `SectionScreen`, `RouteScreen`, `InspectorScreen`, `SplashScreen`/`LaunchProgress`, `DeepLinks`, `TaycanCompanionServices` | todas as features |

`Item` é o exemplo vertical que nasce com o template (domínio → dados → feature → testes). Renomeie para a primeira entidade real ou remova quando ela existir.

## Links

| Link | Abre |
| --- | --- |
| `taycancompanion://home` | Início |
| `taycancompanion://items/new` | Editor de item novo |
| `taycancompanion://items/<id>` | Editor do item |
| `taycancompanion://settings` | Ajustes |

## Receita: nova feature

Siga `references/architecture.md › Receita: adicionar uma feature` da skill `byescaleira-sdd`: domínio, dados, target `Feature<Nome>` com model e telas, `Package.swift`, `Route`/`AppSection`, flag se não estiver pronta, testes e `TestableReference` no scheme `TaycanCompanionKitTests`, textos nos 10 idiomas. A mudança começa pela análise e pelo REASONS Canvas em `spdd/` (ok do usuário antes do código), e as decisões duradouras, como o target novo, viram ADR em `docs/adr/`.
