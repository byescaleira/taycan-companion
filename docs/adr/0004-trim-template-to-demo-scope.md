# 0004. Aparar o template ao escopo da demo

- **Estado:** Aceito
- **Data:** 2026-11-28
- **Mudança:** [`TCC-001`](../../spdd/prompt/TCC-001-202611281410-[Feat]-foundation-vehicle-status.md)

## Contexto

O `bin/new-app` entrega um produto de loja completo: assinatura e loja (StoreKit, `TaycanCompanion.storekit`, `TaycanCompanionStoreTests`, schemes `Production` e `Sandbox`), SwiftData com CloudKit (`iCloud.taycancompanion`), flags remotas e atualização obrigatória lidas do CloudKit público, site público, ponte cifrada e painel admin na VPS, textos e mídia da App Store, e o exemplo `Item` com um App Intent. O Taycan Companion Concept é um app demo para entrevista: não vai à loja, não tem conta nem dado da pessoa, e quem lê o repositório julga o que vê. Código que nunca roda pesa na leitura, no build e no CI. O Rafael pediu, em 2026-11-28, que o que não serve à demo fique desligado ou fora do escopo, com a decisão registrada; o padrão do Fiscal (`monetization.md`, "App gratuito, sem StoreKit") já mostra como remover a loja.

## Decisão

Remova do repositório, na fase 1, num commit:

- **Loja e assinatura:** o `TaycanCompanion.storekit`, o `StoreKit.xctestplan`, o alvo `TaycanCompanionStoreTests`, o scheme `Sandbox`, `scripts/store-test.sh`, `scripts/sandbox-tester.py`, `docs/subscription-sandbox.md`, o roteiro de compras do `docs/validation.md` e as permissões deles no `.claude/settings.json`. Não há Pro nem portão.
- **iCloud e CloudKit:** os entitlements de iCloud, CloudKit, ubiquidade e `aps-environment`; `TaycanCompanionDatabase+CloudSchema`, `CloudKitFlagSource`, `CloudKitAppReleaseSource`. As `FeatureFlags` ficam só com os valores locais.
- **Atualização obrigatória:** `AppUpdateModel`, `UpdateHoldModel`, `UpdateRequiredScreen`, o domínio `Update/` e `docs/force-update.md` (sem loja, não há versão a bloquear).
- **Web, ponte e admin:** `site/`, `bridge/`, `admin/`, `docs/web.md`, `docs/web-test-vector-v2.json`, `docs/admin.md`, `scripts/site-server.mjs`, `scripts/site-i18n.py`, `scripts/web-vector.mjs`, a configuração `site` do `.claude/launch.json` e os passos `web` e `admin` do `scripts/verify.sh`.
- **Loja da Apple:** `docs/app-store/`, `scripts/asc.py`, `scripts/store-media.py`.
- **Exemplo do template:** `Item`, `ItemRepository`, `ItemEntity`, `SwiftDataItemRepository`, `ShowcaseData`, o `FeatureHome` inteiro, o `NewItemIntent` e o atalho dele, e as `Route` e chaves de texto do exemplo.
- **Banco local:** o `TaycanCompanionDatabase` e o schema SwiftData saem enquanto nenhuma fase guardar dado em banco; o último estado lido de cada carro fica num arquivo JSON local (ADR [0005](0005-simulated-bff-for-vehicle-data.md)). Se uma fase futura precisar de SwiftData, ele volta por ADR, sem CloudKit.

Mantenha: a arquitetura do pacote (Domain, Data, DesignSystem, Resource, FeatureCore, features, AppShell), Ajustes (Aparência, Idioma, Guias, Sobre), os guias com Lottie, as `FeatureFlags` locais, os deep links, os 10 idiomas, o lint, a auditoria e os scripts de build, teste, formatação, ícones, animações e simulador.

## Consequências

- O repositório mostra só o que roda; build e CI ficam mais curtos; o rótulo de privacidade é "Data Not Collected" sem esforço, porque nada sai do aparelho.
- Sem assinatura de aparelho com iCloud: o app instala no iPhone com qualquer perfil de desenvolvimento, e o CI compila sem assinar.
- O `.byescaleira-sdd.json` perde o catálogo `AppShortcuts.xcstrings` se o atalho sumir, e a pasta `TaycanCompanionStoreTests` sai do `.swiftlint.yml`; `AGENTS.md`, `CLAUDE.md`, `README.md`, `docs/architecture.md`, `docs/validation.md` e `docs/backlog.md` mudam no mesmo commit.
- A constituição, regras 9 (deploy do schema do CloudKit, site e VPS) e 13 (tag de versão da loja), muda no mesmo commit que aceita este ADR.
- Tudo o que sai continua no histórico do git (commit inicial do template) para quem quiser ver.

## Alternativas consideradas

- **Deixar tudo e desligar por flag:** quem lê o repositório veria um app de finanças com loja, web e admin por baixo de um app de carro.
- **Recriar o app sem o template:** perderia o design system, os scripts, a auditoria e a história do processo, que fazem parte do que a demo mostra.
- **Manter o SwiftData para o cache:** um banco com schema versionado para guardar duas leituras é peso sem ganho; o JSON local basta e é trocável.
