# 0006. iPhone e iPad na 1.0 da demo

- **Estado:** Aceito
- **Data:** 2026-11-28
- **Mudança:** [`TCC-001`](../../spdd/prompt/TCC-001-202611281410-[Feat]-foundation-vehicle-status.md)

## Contexto

O padrão dos apps do Rafael é um código só para iPhone, iPad, Mac e Apple Vision Pro, com build das três plataformas antes de cada merge (constituição, regras 5 e 7; skill `sdd`, `defaults.md`, "Plataformas"). A vaga é de iOS Engineer; a Live Activity da carga (fase 2) e o MapKit dos carregadores (fase 3) são do iPhone; e cada plataforma a mais custa minutos de CI e uma rodada de verificação visual. Por decisão do Rafael em 2026-11-28, na parada da análise da fase 1, a 1.0 da demo fica no iPhone e no iPad.

## Decisão

- **Compile e verifique só iOS e iPadOS:** `SUPPORTED_PLATFORMS = iphoneos iphonesimulator`, `TARGETED_DEVICE_FAMILY = 1,2` no `project.yml`, `platforms: [.iOS("26.0")]` no `Package.swift`, e `scripts/build.sh` e o CI só com `ios`.
- **O layout continua adaptativo dentro do iOS:** iPhone em retrato e paisagem, iPad em todas as orientações, Split View e Slide Over, e o iPhone dobrável aberto, fechado e meio aberto, como manda a regra 5.
- **Os `#if os(macOS)` e `#if os(visionOS)` do template saem** quando a fase mexe no arquivo; não se escreve código novo para essas plataformas.
- Mac e visionOS voltam por um ADR novo, se o Rafael pedir depois da 1.0.

## Consequências

- Build e CI mais curtos (uma plataforma), verificação visual focada no iPhone e no iPad.
- A constituição, regras 5 e 7 ("3 plataformas"), muda no mesmo commit que aceita este ADR; `AGENTS.md`, `scripts/verify.sh` e `scripts/build.sh` mudam junto.
- O app perde a vitrine de Mac e visionOS, que a vaga não pede.

## Alternativas consideradas

- **As quatro plataformas do template:** mostra alcance, mas dobra o custo de CI e de verificação numa demo de iOS, e a Live Activity e o mapa ficariam com alternativas de plataforma para escrever.
- **Só iPhone:** mais simples ainda, mas o iPad custa pouco com o layout adaptativo do template e mostra a regra de layout em ação.
