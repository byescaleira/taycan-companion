# Brief do Taycan Companion Concept

Uma página com o problema, o público, a promessa, o nome e as alternativas de um app demo, não de um produto de loja. As fases estão no [roadmap](roadmap.md), as regras na [constituição](constitution.md) e as decisões que fogem do padrão em [adr/](adr/README.md).

## Problema

Duas dores, uma de cada lado da mesa:

- **De quem dirige um elétrico:** "Will I have enough charge when I leave tomorrow?" A pessoa quer saber em segundos quanto o carro tem, quanto falta para encher e onde carregar no caminho, sem abrir três apps.
- **De quem contrata:** um currículo diz "Swift 6, SwiftUI, modularização, testes, CI", mas não mostra. A Porsche Digital Barcelona pede exatamente esse stack (Swift 6 com concorrência estrita, SwiftUI, SPM, REST/BFF, GitHub Actions, XcodeGen, SwiftLint, Swift Testing, acessibilidade, localização) e o uso de IA com agentes. O Rafael precisa de um repositório que prove isso em cinco minutos de leitura.

## Público

- **Primeiro:** quem avalia o Rafael na entrevista de iOS Engineer (sênior, híbrido) da Porsche Digital Barcelona: engenheiros e líderes de iOS que vão abrir o repositório, o README e o app no simulador ou num iPhone.
- **Segundo, como persona do app:** quem tem um Taycan ou um Macan Electric e usa o celular para ver bateria, carga e viagens.
- **Fica de fora:** qualquer pessoa que queira controlar um carro de verdade. Não há conexão com a Porsche, conta, login nem dado real de veículo; o app nunca vai para a App Store nem para o TestFlight público.

## Posicionamento

"An unofficial EV companion concept, built in public with an AI-driven spec process."

- **O stack da vaga, de verdade no código:** Swift 6 com concorrência estrita (`Sendable`, `actor`, `@MainActor`) sem warnings, SwiftUI, um target SPM por feature, Swift Testing em toda lógica, XcodeGen e GitHub Actions verdes a cada PR.
- **Acessível e em 10 idiomas:** VoiceOver, Dynamic Type até os tamanhos de acessibilidade e Reduzir movimento conferidos em cada tela; en, pt-BR, es, de, fr, it, ja, ko, zh-Hans e ru.
- **Processo visível:** cada fase tem análise, REASONS Canvas, revisão e PR no repositório, e o README conta como o app foi feito com IA pelo SPDD.

## Nome

Não vai à loja, então não há subtítulo de App Store nem registro de nome. "Taycan" e "Porsche" são marcas da Porsche AG; o nome só aparece com "Concept" e o aviso "Unofficial concept made for a job interview, not affiliated with Porsche" (ADR [0002](adr/0002-porsche-inspired-visual-without-porsche-assets.md)).

| Onde | Texto | Caracteres |
| --- | --- | --- |
| Nome exibido no aparelho | Taycan Companion Concept | 24 |
| Linha curta (README, GitHub) | Unofficial EV companion demo | 28 |
| Promessa (Sobre, README) | EV status, charging, trips | 26 |

## Concorrentes

| Alternativa | O que faz bem | Onde o Taycan Companion Concept ganha |
| --- | --- | --- |
| Sem app (painel do carro, olhar a tomada) | Dado exato, na hora | Ver de longe, antes de sair, e saber quanto falta para encher |
| My Porsche (app oficial) | Dado real do carro, remoto, carregadores, rotas | Não compete: é a referência de experiência. O concept mostra uma leitura própria e o código aberto por trás |
| Apps de recarga e rota (ABRP, Chargemap, Electromaps) | Carregadores e planejamento de rota | Integra estado do carro, carga e viagem numa tela, com Live Activity da carga |
| Outro repositório de portfólio | Mostra código | Mostra o processo inteiro (canvas, revisões, PRs, CI) e o stack exato da vaga |

## Negócio e plataformas

- **Negócio:** nenhum. App demo gratuito, sem StoreKit, assinatura, Pro nem loja (ADR [0004](adr/0004-trim-template-to-demo-scope.md)).
- **Distribuição:** o código no GitHub (repositório público só com o ok do Rafael) e o app rodando no simulador ou no iPhone dele.
- **Plataformas:** iPhone e iPad na 1.0 da demo (recomendação); Mac e Apple Vision Pro em decisão na fase 1.
