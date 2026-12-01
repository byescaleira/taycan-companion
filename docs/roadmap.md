# Roadmap

O que o Taycan Companion Concept entrega até a 1.0 da demo, em quatro fases. O porquê está no [brief](brief.md), as regras na [constituição](constitution.md) e as decisões em [adr/](adr/README.md); cada fase vira uma mudança em [spdd/](../spdd/README.md), com análise, canvas e ID próprios, e o que não cabe numa fase vai para o [backlog](backlog.md).

## Onde o app está

- **Já tem (template, fase 0):** pacote `TaycanCompanionKit` com um target por feature, design system, Ajustes (Aparência, Idioma, Guias, Sobre), guias com Lottie, flags locais, deep links, dez idiomas, lint estrito, auditoria e scripts de build e teste.
- **Ainda não tem:** nenhuma tela de carro, nenhum dado de veículo, nenhuma rede, nenhum CI no GitHub; o projeto Xcode é commitado e o visual é o magenta da byescaleira com a Bricolage.
- **Sobra do template:** loja e assinatura, CloudKit, atualização obrigatória, site, ponte, admin e o exemplo `Item`, que a fase 1 tira (ADR [0004](adr/0004-trim-template-to-demo-scope.md)).

## Eixos

- **Fundação técnica (fase 1):** XcodeGen e GitHub Actions (ADR [0003](adr/0003-github-actions-and-xcodegen-instead-of-xcode-cloud.md)), template aparado, design system inspirado no PDS (ADR [0002](adr/0002-porsche-inspired-visual-without-porsche-assets.md)), BFF simulado com `URLSession`, `Codable`, `actor` e cache (ADR [0005](adr/0005-simulated-bff-for-vehicle-data.md)), README com o processo SPDD.
- **Carro e bateria (fase 1):** a tela Vehicle com carga, alcance, estado e detalhes do Taycan 4S e do Macan 4 Electric, com os estados de carregamento, dado velho, erro e offline.
- **Carga (fase 2):** iniciar e parar, programar (hora de saída e limite de carga), tempo até cheio por uma curva de carga simples, e a Live Activity com a Dynamic Island.
- **Viagens e carregadores (fase 3):** viagens recentes com consumo, carregadores próximos no mapa (MapKit) e "dá para chegar?" com o alcance atual; dados de exemplo ou API pública, decidido na análise da fase 3.
- **Qualidade e vitrine (fase 4):** testes de snapshot e de interface no CI, auditoria de acessibilidade das telas com as correções, ícone próprio, capturas no README e a versão `1.0.0` na `main`. Sem Fastlane ([ADR 0011](adr/0011-no-fastlane-in-the-demo.md)).

## Fases

| Fase | Entrega | Tecnologia | Tamanho | Mudança | Estado |
| --- | --- | --- | --- | --- | --- |
| 0 | Base do template: estrutura por feature, design system, Ajustes, guias, flags, deep links, dez idiomas, lint, scripts | Template `byescaleira-workspace` | S | nenhuma | pronta |
| 1 | Fundação e estado do carro: XcodeGen, GitHub Actions, template aparado, design system inspirado no PDS, BFF simulado com cache, tela Vehicle e troca de carro, README | XcodeGen, GitHub Actions, Swift 6 estrito, SwiftUI, `URLSession`, `URLProtocol`, Swift Testing | M (fase de fundação) | `TCC-001` | entregue ([PR #1](https://github.com/byescaleira/taycan-companion/pull/1)) |
| 2 | Carga: iniciar e parar, programar, tempo até cheio, Live Activity e Dynamic Island | ActivityKit, WidgetKit (extensão no `project.yml`), App Intents | M | `TCC-002` | entregue ([PR #2](https://github.com/byescaleira/taycan-companion/pull/2)) |
| 3 | Viagens e carregadores: viagens recentes, mapa de carregadores, alcance até o destino | MapKit, Swift Charts, fixtures no BFF (sem Core Location, ADR 0009) | M | `TCC-003` | entregue ([PR #3](https://github.com/byescaleira/taycan-companion/pull/3)) |
| 4 | Qualidade e vitrine: snapshot e UI tests no CI, acessibilidade, ícone, capturas, `1.0.0` | Swift Testing, XCUITest, swift-snapshot-testing (ADR 0010), sem Fastlane (ADR 0011) | M | `TCC-004` | entregue ([PR #4](https://github.com/byescaleira/taycan-companion/pull/4)) |

Cada fase começa por uma análise nova, só depois da anterior mergeada na `development` pelo PR e com o ok do Rafael.

## O que fica com o Rafael

- O ok de cada canvas antes do código.
- Instalar no iPhone dele para a verificação visual e para a entrevista.
- Se tiver a licença, pôr a Porsche Next em `Assets/Porsche/Fonts/` na máquina dele; nunca no git.
- O merge na `main` e a tag `v1.0.0` no fim da fase 4.

## Ordem sugerida

| Fase | Entrega | Por quê |
| --- | --- | --- |
| 1 | Fundação e estado do carro | Sem CI, projeto gerado e BFF, nenhuma fase seguinte se sustenta; a tela Vehicle já dá o que mostrar |
| 2 | Carga e Live Activity | É a tela mais "Porsche" da demo e a que mais mostra concorrência (estado que muda com o tempo) |
| 3 | Viagens e carregadores | Usa o alcance e a carga das fases 1 e 2; é a mais opcional se o prazo apertar |
| 4 | Qualidade e vitrine | Fecha os itens da vaga que faltam (snapshot, UI tests, Fastlane) e deixa o repositório pronto para mostrar |

## Depois da 1.0

- Mac e visionOS, se o Rafael pedir (ADR novo, ADR [0006](adr/0006-iphone-and-ipad-only.md)).
- Widgets na tela de início e controles da Central de Controle.
- Trancar e destrancar, climatização remota.
