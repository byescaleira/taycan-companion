# Referências de design para um app de carro (2026-12-01)

Pesquisa feita para a fase 5 ([`TCC-005`](../../spdd/prompt/TCC-005-202612011722-[Feat]-materials-light-brand.md)) por um agente pesquisador, só com WebSearch e WebFetch.

**Cobertura parcial.** Ficaram de fora:
- Mobbin, Screenlane, Behance, Awwwards e CSS Design Awards;
- as páginas da Tesla, da Lucid e da Polestar;
- a HIG de Haptics.

A HIG de Motion não abriu, então o que se diz dela aqui tem confiança baixa.

## Apple Design Awards

**2026** ([newsroom](https://www.apple.com/newsroom/2026/06/apple-reveals-winners-of-the-2026-apple-design-awards/)):
- **Visuals and Graphics:** Tide Guide, com animações próprias nos gráficos em tela cheia, integração com Liquid Glass e uma paleta que acompanha o céu. No jogo, Cyberpunk 2077, pelos recursos avançados de Metal.
- **Interaction:** Moonlitt, pela "best-in-class Liquid Glass integration", e Sago Mini Jinja's Garden, pelos controles de deslizar.
- **Innovation:** NBA no Vision Pro, com quadra 3D em modo mesa.

**2025** ([newsroom](https://www.apple.com/newsroom/2025/06/apple-unveils-winners-and-finalists-of-the-2025-apple-design-awards/)):
- **Visuals and Graphics:** Feather (desenho 3D) e Infinity Nikki.
- **Interaction:** Taobao no Vision Pro, com modelos 3D comparáveis aos reais e atenção a posição e tamanho.
- **Innovation:** PBJ — The Musical, com háptico ligado a um momento narrativo.

**2024** ([ADA 2024](https://developer.apple.com/design/awards/2024/)):
- **Visuals and Graphics:** Rooms (visual 8-bit) e Lies of P (MetalFX e iluminação).
- **Interaction:** Crouton e Rytmos, com gestos claros desde o onboarding.

**O que isso indica:** o júri quase nunca cita shader na interface de apps; Metal aparece só em jogos. O metal do herói é um diferencial, não um padrão premiado.

## Apps de carro

- **Rivian:**
  - o MotorTrend deu ao app o Best Tech como app de montadora em 2025 e de novo em 2026, citando o render na cor do carro ([RivianTrackr](https://riviantrackr.com/news/motortrend-names-rivian-app-best-tech-of-2025/));
  - o App 3.0 traz informação na escala certa, cor para agrupar e indicar estado, e o alcance em destaque ([Rivian](https://rivian.com/stories/app-software-3-0)).
- **My Porsche:**
  - a atualização de 2024 refez a tela inicial e criou um widget que reúne as funções de carga ([newsroom](https://newsroom.porsche.com/en/2024/products/porscheextensive-update-my-porsche-app-35106.html));
  - um usuário pede um modelo 3D que gire no lugar da imagem parada (App Store).
- **Lucid:** um dono chama o carro 3D de "divertido, mas não útil" ([Lucid Owners](https://lucidowners.com/threads/lucid-app-update-v1-49-0.8701/post-201480)).
- **Polestar:** uma crítica de 2022 aponta a falta de kW ao vivo, de iniciar e parar a carga e de limite ([rustyshelf](https://rustyshelf.org/2022/06/16/the-polestar-2-app-needs-improving/)).
- **Prêmios:**
  - [iF 2025 para o app do Xiaomi EV](https://ifdesign.com/en/winner-ranking/project/xiaomi-ev-app/711766);
  - [Red Dot para o MyŠKODA](https://www.red-dot.org/project/myskoda-54159).

## RealityKit e HIG

- **Iluminação:** iluminação por imagem (IBL) para os reflexos e um componente de sombra no chão ([WWDC23, 10095](https://developer.apple.com/videos/play/wwdc2023/10095/)).
- **Sombra suave:** só com qualidade média ou alta ([WWDC26, 279](https://developer.apple.com/wwdc26/279/)).
- **Carro no chão:** o exemplo de carro da Apple trava o eixo y para o carro ficar no chão ([Apple](https://developer.apple.com/documentation/visionos/creating-an-interactable-3d-model-in-visionos.md)).
- **Liquid Glass:** com parcimônia, só nos elementos funcionais ([Apple](https://developer.apple.com/documentation/technologyoverviews/adopting-liquid-glass.md)).

## O que trazer

1. O carro 3D com a pintura do carro, como a Rivian.
2. O 3D a serviço do estado: a barra de luz no chão espelha a carga e pulsa carregando (a crítica da Lucid).
3. A informação na escala certa, com o alcance em destaque.
4. O vidro só nos controles; o metal e a luz no conteúdo.
5. Giro com um dedo, sem instrução, só no eixo vertical e preso ao chão.
6. IBL e sombra no chão no palco 3D.
7. A ignição com háptico como momento narrativo, que dá para pular, com fade quando Reduzir movimento está ligado.
8. A barra de luz como assinatura própria, sem concorrente parecido.

## O que evitar

- Bateria circular gigante.
- Fundo escuro com neon.
- 3D só porque dá para fazer.
- Ignição longa ou que não dá para pular.
- Vidro em tudo.
- Dado de bateria sem origem clara.
