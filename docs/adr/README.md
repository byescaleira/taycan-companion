# Decisões de arquitetura (ADRs)

Cada decisão que molda o TaycanCompanion além de uma única mudança ganha um registro curto aqui: o contexto, o que foi decidido, as consequências e as alternativas. As decisões de antes dos ADRs estão em [decisions.md](../decisions.md), como histórico.

## Quando escrever

- Arquitetura, targets e dependências entre eles; dependência externa nova.
- Dados: schema, migração, CloudKit, backup, o que sai do aparelho.
- Plataforma, versão mínima, integração com o sistema, monetização.
- Exceção do lint ou da auditoria (`.byescaleira-sdd.json › allow`).
- Qualquer regra que contrarie a [constituição](../constitution.md) ou a skill `byescaleira-sdd` (a constituição muda no mesmo commit).

## Como escrever

1. Copie [0000-template.md](0000-template.md) para `NNNN-<titulo-em-kebab-case>.md`, com o próximo número livre de quatro dígitos e o título em inglês.
2. Preencha em pt-BR, curto: uma decisão por ADR.
3. Estado: **Proposto** enquanto espera o usuário (nasce junto com o canvas da mudança, citado em Approach, e a linha **Mudança** aponta para ele); **Aceito** com o ok (o do canvas, quando houver); **Substituído por NNNN** quando outro ADR o troca (o antigo não é apagado nem reescrito, só ganha o novo estado).
4. Acrescente a linha no índice abaixo, no mesmo commit.

## Índice

| ADR | Título | Estado |
| --- | --- | --- |
| [0001](0001-record-architecture-decisions.md) | Registrar decisões em ADRs | Aceito |
| [0002](0002-porsche-inspired-visual-without-porsche-assets.md) | Visual inspirado no Porsche Design System, sem os assets da Porsche | Substituído em parte por 0012 |
| [0003](0003-github-actions-and-xcodegen-instead-of-xcode-cloud.md) | GitHub Actions e XcodeGen no lugar do Xcode Cloud e do projeto commitado | Aceito |
| [0004](0004-trim-template-to-demo-scope.md) | Aparar o template ao escopo da demo | Aceito |
| [0005](0005-simulated-bff-for-vehicle-data.md) | Dados do carro por uma API REST simulada dentro do app | Aceito |
| [0006](0006-iphone-and-ipad-only.md) | iPhone e iPad na 1.0 da demo | Aceito |
| [0007](0007-nonisolated-unsafe-capture-in-the-mock-url-protocol.md) | Uma captura `nonisolated(unsafe)` no `MockBFFProtocol` | Aceito |
| [0008](0008-local-live-activity-without-push.md) | Live Activity da carga atualizada só pelo app, numa extensão gerada pelo XcodeGen | Aceito |
| [0009](0009-sample-chargers-and-destinations-in-the-simulated-bff.md) | Viagens, carregadores e destinos de exemplo no BFF simulado, com o MapKit só para o mapa | Aceito |
| [0010](0010-snapshot-tests-on-a-pinned-simulator.md) | Testes de snapshot com o swift-snapshot-testing num simulador fixo | Aceito |
| [0011](0011-no-fastlane-in-the-demo.md) | Sem Fastlane na demo | Aceito |
| [0012](0012-porsche-brand-materials-and-3d-model.md) | Marca da Porsche, materiais em Metal e carro 3D no repositório | Aceito |
