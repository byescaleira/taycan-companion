# 0003. GitHub Actions e XcodeGen no lugar do Xcode Cloud e do projeto commitado

- **Estado:** Aceito
- **Data:** 2026-11-28
- **Mudança:** [`TCC-001`](../../spdd/prompt/TCC-001-202611281410-[Feat]-foundation-vehicle-status.md)

## Contexto

O padrão do Rafael é o Xcode Cloud com os scripts de `ci_scripts/`, nenhum GitHub Actions, e o `.xcodeproj` commitado com pastas sincronizadas (constituição, regra 12; skill `sdd`, `defaults.md`, "CI", decisão de 2026-10-22). A vaga de iOS Engineer da Porsche Digital Barcelona pede GitHub Actions, XcodeGen, Fastlane, SwiftLint e SwiftFormat, e o Taycan Companion Concept existe para mostrar esse stack; por pedido do Rafael em 2026-11-28, esta demo foge do padrão aqui. O app não vai para a App Store nem para o TestFlight, então o Xcode Cloud não tem archive para fazer, e quem avalia o repositório espera ver os checks no próprio PR do GitHub.

## Decisão

- **XcodeGen gera o projeto.** O `project.yml` na raiz descreve o alvo do app (e, a partir da fase 2, a extensão da Live Activity), os build settings da skill (`SWIFT_VERSION = 6.0`, `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor` no app, `ENABLE_DEBUG_DYLIB = NO`, versão mínima 26.0), o pacote local `TaycanCompanionKit` e os schemes compartilhados. O `TaycanCompanion/TaycanCompanion.xcodeproj` sai do git e entra no `.gitignore`; o `TaycanCompanion.xcworkspace` continua commitado e aponta para o projeto gerado.
- **Uma versão fixa do XcodeGen,** instalada por `scripts/install-xcodegen.sh` com versão e checksum, no mesmo modelo do `scripts/install-swiftlint.sh`; `scripts/generate.sh` roda o `xcodegen generate`, e `build.sh`, `test.sh` e `verify.sh` chamam o `generate.sh` antes do `xcodebuild`.
- **GitHub Actions é o CI.** Um workflow `.github/workflows/ci.yml`, em pull request para `development` e `main` e em push na `development`, num runner `macos` hospedado pelo GitHub, roda: o `scripts/lint.sh` (formatação e SwiftLint estrito), o `scripts/generate.sh`, o `scripts/build.sh Debug` das plataformas da 1.0 com `CODE_SIGNING_ALLOWED=NO`, o `scripts/test.sh` inteiro no simulador e o `scripts/audit.sh`. Os resultados do `xcodebuild` vão como artefato do job. Sem segredos, sem assinatura, sem archive, sem deploy.
- **`ci_scripts/` sai do repositório.** O Xcode Cloud não é usado nesta demo.
- **Formatação continua no `swift-format` do Xcode** (`scripts/format.sh`), que cumpre o papel do SwiftFormat pedido na vaga sem dependência nova; o README diz isso por extenso. Fastlane fica para a análise da fase 4.

## Consequências

- O PR de cada fase mostra os checks verdes do GitHub, o que é exatamente o que a vaga pede ver; o CI de um repositório público em runner hospedado não consome minutos pagos.
- O `.pbxproj` some do diff, os conflitos de projeto acabam e o `project.yml` vira a fonte do projeto; quem clona roda `scripts/generate.sh` antes de abrir o workspace (passo no README).
- Passa a ser obrigação: manter o `project.yml` em sincronia com o pacote, fixar a versão do Xcode no workflow (`xcode-select` para a versão instalada no runner) e conferir que o runner tem o SDK que o código usa; tudo do sistema 27 continua atrás de `#available`.
- Os testes de interface e de StoreKit do Xcode Cloud não existem aqui; os de interface entram na fase 4, no mesmo workflow.
- A constituição, regras 7 e 12, muda no mesmo commit que aceita este ADR; o `AGENTS.md` (linha do CI e a tabela de comandos) e o `README.md` mudam junto.

## Alternativas consideradas

- **Xcode Cloud (padrão):** não mostra GitHub Actions nem XcodeGen, que são o motivo da demo, e precisa do app registrado no App Store Connect.
- **Manter o `.xcodeproj` commitado e usar o XcodeGen só no CI:** duas fontes de verdade para o projeto, que divergem no primeiro arquivo novo.
- **Tuist:** gera projeto e cuida de dependências, mas a vaga cita XcodeGen, e o Tuist traz mais superfície do que uma demo precisa.
- **SwiftFormat (nicklockwood) no lugar do `swift-format`:** dependência nova só para trocar uma ferramenta que já vem com o Xcode e que o lint do template já usa.
