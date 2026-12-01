# SPDD Analysis: Materiais, luz e marca (fase 5)

## Original Requirement

Pedido do Rafael em 2026-12-01, depois da fase 4 e da instalação no iPhone dele:

> como você não usou nenhum imagem da porshe, logos, cores, efeitos em metal. seja mais criativo e inovador, abuse disso, faça coisas fora da caixa.

**Respostas dele na mesma conversa:**
- **Marca:** "Marca no repositório". O logo e o brasão vão para o repositório público, o que substitui o ADR 0002.
- **Fase 5:** "Sim, faça a análise".

**Tamanho:** M. É a primeira fase depois da 1.0, uma mudança visual ampla, mas sem dado nem fluxo novo de produto. O roadmap previa só Mac, visionOS, widgets e controles depois da 1.0. Esta fase entra antes deles, a pedido.

**Critérios de aceite:**
- **Visual:** o app deixa de parecer um cartão genérico de sistema e passa a ter identidade de carro: material, luz, cor e marca.
- **Inovação visível na demo:** efeito em Metal, movimento com propósito e resposta ao aparelho.
- **Nada piora:**
  - VoiceOver, Dynamic Type, Reduzir movimento e contraste AA;
  - Modo Pouca Energia e aparelho quente (`MotionBudget`);
  - zero warnings, CI verde e snapshots regravados.
- **Marca:** usada como o Rafael pediu, com o risco registrado num ADR e o aviso "Unofficial concept made for a job interview, not affiliated with Porsche." em todo lugar público.

## Domain Concept Identification

### Existing Concepts

**Design system** (`TaycanCompanionDesignSystem`):
- tokens `concept*` neutros, inspirados no PDS ([design-system.md](../../docs/design-system.md));
- `ProgressBar` (barras, nunca anéis);
- `Chip`, `IconRow`, `AdaptiveList`, `surface` (vidro) e o novo `flatControls`, só para snapshots;
- `MotionBudget.isConstrained`;
- `Font.concept`, que usa a Porsche Next só se ela existir localmente (ADR 0002).

**Herói do Vehicle** (`VehicleHero.swift`): o percentual, o alcance, a barra que enche ao aparecer e os chips. Ele é lido pelo VoiceOver numa frase só.

**Herói da Charging** (`ChargingHero.swift`): o percentual, o limite em texto, a barra verde, o status e o botão Start ou Stop.

**Splash** (`SplashScreen.swift`): o ícone do app, uma barra de progresso do `LaunchProgress` e um rodapé.

**Carro** (`Vehicle`, `VehicleSpec` no domínio):
- nome e ficha;
- ainda **sem cor de pintura**.

Os dados vêm do BFF simulado, por fixtures (ADR 0005 e 0009).

**Marca hoje** (ADR 0002): nenhum asset da Porsche. Ícone próprio (a barra de carga com raio), SF Symbols e a fonte do sistema.

**Testes de snapshot** (ADR 0010):
- são comparados no CI, no iOS 26.5;
- o vidro sai chapado (`flatControls`);
- qualquer mudança visual regrava as referências pelo `record_snapshots`.

### New Concepts Required

**Material** (`ConceptMaterial`): o acabamento de uma superfície grande, desenhado por um shader Metal `[[stitchable]]` aplicado com `.layerEffect` ou `.colorEffect`.
- Nesta fase são dois: alumínio escovado e titânio.
- Tem um parâmetro de luz, que é o ângulo do reflexo.
- O material é só fundo: texto nunca fica sobre ele sem uma placa lisa.

**Luz do aparelho** (`DeviceTilt`): a inclinação lida pelo CoreMotion (`CMMotionManager.deviceMotion`, gravidade), suavizada e publicada num valor observável.
- Move o reflexo do material.
- Para quando o movimento precisa ficar parado: Reduzir movimento, `MotionBudget` restrito ou app em segundo plano.

**Barra de luz** (`LightBar`): a linguagem da faixa de LED traseira do Taycan, que repete a "Communication Light" de 56 LEDs do Macan Electric.
- É uma barra fina, segmentada em LEDs, com brilho.
- Continua sendo uma barra, nunca um anel.
- Estados:
  - **apagada:** desconectado;
  - **acesa:** conectado e parado;
  - **pulsando:** carregando;
  - **atenuada:** leitura velha.
- Tem o **marcador do limite** da carga.

**Cor de pintura** (`PaintColor`): a cor do carro, que vem do BFF simulado como um campo novo do `Vehicle`.
- Ela tinge o herói e a barra de luz, nunca o `tint` do app.
- Cada carro de exemplo ganha uma cor de exemplo, com nome próprio, sem nome comercial da Porsche.

**Ignição** (`IgnitionSequence`): a abertura do app.
- A barra de luz acende da ponta para o centro e o brasão aparece, com háptico sincronizado.
- Termina antes ou junto com o `LaunchProgress`, sem nunca segurar o conteúdo.

**Marca** (`BrandAssets`): o brasão e o logotipo em vetor, num catálogo de assets do pacote.
- Aparecem na splash e no Sobre, sempre com o aviso não oficial.
- O ícone do app continua próprio nesta fase.

### Key Business Rules

- **A informação vence o material.** O número, o status e o botão ficam numa placa lisa, com contraste AA provado em teste. O shader só desenha o fundo.
- **O movimento tem função:**
  - a luz pulsa só quando o carro carrega;
  - o reflexo responde à mão da pessoa;
  - a ignição marca a abertura.

  Nada mais repete.
- **Reduzir movimento:**
  - sem ignição animada (a luz aparece acesa);
  - sem pulso (a luz fica fixa);
  - sem reflexo pela inclinação (o material fica em quadro parado).

  O háptico continua, mas nunca é o único sinal.
- **Pouca Energia e calor:** o `MotionBudget` parado congela o pulso, o reflexo e a luz da splash. O CoreMotion é desligado.
- **VoiceOver:** o material, a luz e o brasão ficam escondidos (`accessibilityHidden`). O estado da luz já está no texto ("Charging", "Plugged in").
- **A cor de pintura não substitui a cor de estado.** Sucesso, atenção e erro continuam sendo os tokens `concept*`. A pintura é identidade, não sinal.
- **Marca, sempre com o aviso:** o brasão nunca aparece sem "Unofficial concept made for a job interview, not affiliated with Porsche." na mesma tela, ou no README e no Sobre.

## Strategic Approach

### Solution Direction

1. **Metal no design system.**
   - Um arquivo `.metal` no `TaycanCompanionDesignSystem` com dois shaders `[[stitchable]]`: escovado, com ruído anisotrópico e faixa especular, e titânio, com grão fino e reflexo mais largo.
   - Uma vista `MaterialSurface(material:tilt:)` que aplica o shader a um retângulo arredondado.
   - Os parâmetros do shader são a cor base, o ângulo de luz e o tempo; nenhum número solto fica fora de token.
2. **`DeviceTilt` no `FeatureCore`.**
   - Um `@MainActor @Observable`, atrás de um protocolo, para os testes injetarem um ângulo.
   - Liga e desliga com `scenePhase`, Reduzir movimento e `MotionBudget`.
   - Em teste e em snapshot, o ângulo é fixo.
3. **`LightBar` no design system.**
   - Compõe o `ProgressBar` existente com uma camada de LEDs: segmentos desenhados por shader ou `Canvas` e brilho por `.colorEffect`.
   - Ganha o marcador do limite.
   - Os estados vêm de um enum do domínio (`ChargeLight`: off, on, charging, stale), calculado pelo model a partir da leitura, para ser testado em Swift Testing.
4. **Herói novo do Vehicle e da Charging.**
   - O cartão ganha o material como fundo, com a pintura do carro como tom, e uma placa lisa com o número e o status.
   - A barra vira `LightBar`.
   - O nome do carro entra no herói, para que ele diga qual carro é.
   - Isso corrige a crítica de "cartão genérico" e a barra verde que parece carregar sem carregar.
5. **Pintura no domínio e no BFF:**
   - `Vehicle.paint`: nome mais cor clara e escura;
   - a fixture de cada carro, o DTO e o cache;
   - o teste de decodificação, com o padrão neutro quando o campo falta.
6. **Ignição na splash.**
   - A `LightBar` acende das pontas para o centro, o brasão faz um fade e o `sensoryFeedback(.impact)` acompanha cada passo.
   - Não soma tempo: o `LaunchProgress` continua mandando, e a animação corta se o conteúdo ficar pronto antes.
   - Toca na primeira abertura de cada sessão.
7. **Marca.**
   - O brasão e o logotipo em vetor (PDF ou SVG) no `TaycanCompanionResource`, baixados de uma fonte oficial só com o ok do Rafael, arquivo por arquivo, com a URL e o tamanho.
   - Aparecem na splash e no Sobre, junto do aviso.
   - Um ADR novo substitui o 0002, e a constituição (regras 5 e 14) muda no mesmo commit.
8. **Snapshots e evidências.**
   - Os snapshots do herói e da splash são regravados pelo CI.
   - O shader fica parado em snapshot: ângulo e tempo fixos, como o `screenDate`.
   - As capturas do README são refeitas pelo job de UI.
   - A prova térmica (5 minutos na tela mais pesada) vem do iPhone 17 Pro Max do Rafael.

### Experience Map

Feito pelo `byescaleira-workspace:ux-designer` em 2026-12-01 e revisado pelo checklist do `ux.md`.

**Jornada:**
- A pessoa abre o app, vem de uma Live Activity ou segue um link do app.
- Ela quer ver a carga em segundos, num app que pareça do carro.
- Ela termina no Vehicle, com o herói no último estado e a luz acesa.

**Fluxos:**

| Fluxo | Passo | Tela | O que a pessoa faz | Saída |
| --- | --- | --- | --- | --- |
| A. Abertura | 1 | Splash | Nada; a luz acende com háptico | A splash some quando o `LaunchProgress` termina. Tocar encerra a animação |
| | 2 | Vehicle | Vê o herói já no valor, com a luz acesa | Conteúdo |
| B. Material | 1 | Vehicle | Inclina o aparelho | O reflexo do metal acompanha |
| | 2 | Vehicle | Para de inclinar | O reflexo assenta |
| C. Carga | 1 | Charging | Toca "Start charging" | A barra de luz pulsa |
| | 2 | Charging | Toca "Stop charging" | A luz fica fixa. Stop é reversível, sem confirmação (`ChargingHero.swift:75`) |

**Matriz de estados.** A coluna "Limite do Pro" é "não se aplica: o app não tem Pro (brief, ADR 0004)" em todas as linhas.

| Tela | Conteúdo | Parcial | Vazio | Carregando | Erro | Sem permissão | Offline |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Splash com ignição | A luz acende com háptico `.success` (`motion-and-lottie.md` §2.3) e o brasão aparece; só na primeira abertura da sessão (sem regra para repetir) | não se aplica: sem dado parcial | não se aplica: sem lista | A luz acompanha o `LaunchProgress.fraction` e nunca atrasa o conteúdo (`ux.md` §2.4) | não se aplica: o erro é da tela de destino | não se aplica: sem dado pessoal | não se aplica: local |
| Herói do Vehicle com material | O metal só no fundo; o 78% numa placa lisa (`accessibility.md` §4) | Leitura velha: luz atenuada, como o `isStale` da Live Activity | não se aplica: sempre há carro | `redacted(.placeholder)` com o material parado (`ux.md` §2.4) | O `VehicleErrorView` atual, sem material (`ux.md` §2.5) | não se aplica: a inclinação não pede permissão (conferir no aparelho) | Cache com o rótulo de frescor atual, sem alerta (`ux.md` §2.7) |
| Barra de luz (Charging e Vehicle) | Pulsa só carregando, com o marcador do limite (`motion-and-lottie.md` §3.4) | Sem leitura nova: parada e atenuada | Desconectado: apagada, com o texto do `ChargingUnpluggedView` (`ux.md` §2.3) | Placeholder com a luz parada | A barra sai e fica o `ChargingErrorView` (`ux.md` §2.2) | não se aplica | Último valor, luz parada, Start desabilitado com o motivo (`ux.md` §2.7) |
| Cor da pintura | A cor do carro no herói e na luz, nunca no `tint` (`design-principles.md` §2.2, item 15) | Sem cor: o neutro de hoje | não se aplica: todo carro tem pintura | Neutro no placeholder | Neutro | não se aplica | A cor vem do cache do carro |
| Sobre e splash com brasão | O brasão com o aviso "Unofficial concept…" (constituição, regra 14) | não se aplica | não se aplica | não se aplica: asset local | não se aplica | não se aplica | não se aplica: asset local |

**Reduzir movimento, Pouca Energia, contraste e VoiceOver:**
- **Reduzir movimento:** sem ignição animada, sem pulso e sem reflexo pela inclinação. A luz aparece acesa e o metal fica em quadro parado. O háptico continua, mas nunca é o único sinal (`accessibility.md` §5).
- **Pouca Energia e calor** (`MotionBudget.isConstrained`): tudo que repete para, e o CoreMotion é desligado.
- **Contraste:**
  - nenhum texto fica sobre o shader;
  - o AA continua provado no `ConceptColorTests`, agora também sobre as cores de pintura;
  - com contraste aumentado, o metal perde o brilho e fica quase liso;
  - com transparência reduzida, vale o mesmo (sem regra no plugin).
- **VoiceOver:** o material, a luz e o brasão ficam escondidos. O estado está no rótulo atual do herói.

**Por plataforma:**

| Plataforma | O que muda | Fonte |
| --- | --- | --- |
| iPhone | Uma coluna, com o material no cartão do herói. Na paisagem, herói e lista ficam lado a lado, e o reflexo segue a orientação | `adaptive-layout.md` §1 |
| iPad | Cartão mais largo. Split View e Slide Over mantêm o material, e o reflexo para em janela pequena (sem regra para o limite) | `adaptive-layout.md` §7.2 |
| Dobrável | Meio aberto, o herói fica inteiro de um lado da dobra; o material pode atravessar a dobra, mas o texto, a luz e o brasão não. A inclinação fica parada no meio aberto até o teste no aparelho (sem regra) | `adaptive-layout.md` §7.2.2 |

**Crítica honesta da versão atual:**

| Defeito | Onde | Problema |
| --- | --- | --- |
| Estado que mente | `ChargingHero.swift:23` | A barra verde com "Plugged in" e "Start charging" parece carregar sem estar carregando |
| Informação que falta | `ChargingHero.swift:19` | "Limit 80%" é só texto: a barra não mostra onde a carga para |
| Informação que falta | `VehicleHero.swift:13-27` | O herói não diz qual carro é, porque o nome só aparece no título. É o "cartão genérico" da queixa do Rafael |
| Informação repetida | `VehicleScreen.swift:98`, `MapScreen.swift:64` | "Can I make it?" aparece nos dois lugares; fica, porque são entradas diferentes, e o que muda é o visual |
| Beco sem saída | `MapScreen.swift:64-66` | O botão fica desabilitado sem dizer por quê (`ux.md` §2.7) |
| Números soltos | `SplashScreen.swift:59-61`, `AboutScreen.swift:34` | Sombra fora de token e texto fixo na splash |

### Key Design Decisions

| # | Decisão | Escolha | Porta | Por quê |
| --- | --- | --- | --- | --- |
| 1 | Brasão e logotipo | No repositório, com um ADR que substitui o 0002 | `pergunta` | Confirmado pelo Rafael em 2026-12-01, mesmo sabendo que a Porsche só permite o brasão com consentimento expresso. O vetor oficial vem do pacote de mídia do newsroom; o Rafael baixa, ou eu baixo só com o ok dele para o arquivo |
| 2 | Fonte Porsche Next e fotos oficiais | Continuam fora do git; a fonte é carregada da pasta local, como hoje, e não há fotos | `veto` | A licença dos assets proíbe redistribuir a fonte, e as fotos são de uso editorial. Commitar é redistribuir |
| 3 | Recorte da fase | Material em Metal, barra de luz, pintura por carro, ignição, brasão **e o carro 3D com um modelo baixado** ("3d você tem que baixar na internet, não vamos criar o 3d aqui", Rafael, 2026-12-01). Fibra de carbono, som e ícone com brasão ficam para depois | `pergunta` | O 3D entra sem modelagem própria: um modelo CC BY do Taycan, baixado pelo Rafael (o Sketchfab pede conta), convertido para USDZ e mostrado com RealityKit |
| 4 | Onde vive o shader | Um `.metal` no `TaycanCompanionDesignSystem`, com SwiftPM processando o recurso Metal | `veto` | É o único dono de valores visuais. Precisa confirmar que o SwiftPM compila o `.metal` no pacote com o Xcode 26 do CI |
| 5 | Inclinação | CoreMotion (`deviceMotion.gravity`) a 30 Hz, suavizada, desligada fora de foco e com `MotionBudget` | `veto` | Sem permissão de sistema (a conferir no aparelho), e com custo baixo |
| 6 | Cor de pintura | Campo `paint` no `Vehicle` do BFF simulado, com nome próprio e cores claro e escuro que passam no AA | `reversível` | Não há seletor; é a identidade do carro de exemplo |
| 7 | A barra de luz substitui a barra do herói | Sim, no Vehicle e na Charging, com o marcador do limite. A Live Activity continua como está | `reversível` | Corrige a barra que mente e a falta do limite; a Live Activity fica para outra fase |
| 8 | Ignição | Primeira abertura da sessão, até 1,2 s, cortada pelo conteúdo pronto | `reversível` | Nunca segura o app, e a repetição cansaria |
| 9 | Snapshots do shader | Ângulo e tempo fixos pelo ambiente, como o `screenDate`, regravados pelo CI | `reversível` | Determinismo do ADR 0010 |
| 10 | Prova térmica | 5 minutos na Vehicle no iPhone do Rafael, com o `thermalState` registrado | `reversível` | O plugin pede a medida no aparelho (`motion-and-lottie.md` §4.7) |

### Alternatives Considered

- **Tudo de uma vez (3D modelado aqui, fibra, som e ícone com brasão).** O Rafael descartou modelar o 3D: o modelo vem pronto da internet, com licença CC BY.
- **Candidatos ao modelo 3D, todos no Sketchfab:**
  - [Taycan 2019 de David_Holiday](https://sketchfab.com/3d-models/2019-porsche-taycan-010308f940c342ae919abc776dac13e9), CC BY, cerca de 370 mil triângulos. É o recomendado, por ser o mais leve;
  - [Taycan Turbo S 2023 de tonielpro520](https://sketchfab.com/3d-models/2023-porsche-taycan-turbo-s-862b651f6dc644b9a4da47990880ae28), CC BY, cerca de 440 mil;
  - os de cerca de 3 milhões de triângulos são pesados demais para o repositório e para o térmico;
  - o Turbo GT Weissach é não comercial e derivado de outro modelo, então fica fora.
- **Fazer os materiais com imagens estáticas (PNG de metal).** É mais simples, mas não responde à mão, não mostra Metal e pesa mais.
- **Mudar o `tint` do app para a cor de pintura.** O impacto é maior, mas a cor de pintura viraria cor de botão e competiria com as cores de estado. Fica só no herói e na luz.
- **Ícone do app com o brasão.** É a peça mais visível, mas também a de maior risco de marca, porque o ícone aparece fora do app, na tela de início e nas capturas. Fica para depois da confirmação do Rafael sobre o brasão.
- **Fotos oficiais do carro no herói.** São bonitas, mas de uso editorial e não redistribuíveis; o material e a luz cumprem o papel.

**Referências de mercado:**
- **Rivian:** o app recebeu o primeiro MotorTrend Best Tech como app de montadora em 2025, e o painel do carro tem uma linguagem ilustrada feita em Unreal Engine ([Rivian Stories, app 3.0](https://rivian.com/stories/app-software-3-0); [Unreal Engine](https://www.unrealengine.com/en-US/spotlights/rivian-brings-adventurous-spirit-to-new-display-ui-powered-by-unreal-engine)).
- **Lucid:** donos descrevem o app como o mais bonito e sólido da categoria. É só relato de fórum ([Lucid Owners](https://lucidowners.com/goto/post?id=118842)).
- **Apple Design Award 2025, Visuals and Graphics:** Feather e Infinity Nikki, pelo critério de "imagery, skillfully drawn interfaces, high-quality animations with a distinctive and cohesive theme" ([ADA 2025](https://developer.apple.com/design/awards/2025/)).
- **Porsche:** a Communication Light de 56 LEDs do Macan Electric, com animação de boas-vindas ([ask.porsche.com](https://ask.porsche.com/gb/en-GB/ambient-lighting-incl-communication-light-macan-electric/)). A animação de boas-vindas e o app de Temas do Taycan MY2027 ([newsroom](https://newsroom.porsche.com/en_US/2026/products/model-year-2027-porsche-taycan-updates-e-shift-with-virtual-gears.html)).
- **Shaders:** SwiftUI `layerEffect` e `[[stitchable]]` ([WWDC26, sessão 322](https://developer.apple.com/videos/play/wwdc2026/322/)); o cartão holográfico do ShaderKit, que usa a inclinação.

## Risk & Gap Analysis

| Critério de aceite | Coberto pela direção? | Lacuna ou risco |
| --- | --- | --- |
| Identidade de carro (material, luz, cor, marca) | sim | O recorte deixa o 3D para depois (decisão 3) |
| Inovação visível | sim | Metal com inclinação, luz com estado e ignição |
| Acessibilidade e movimento sem regressão | sim | Texto numa placa lisa, efeitos escondidos do VoiceOver, Reduzir movimento e `MotionBudget` param tudo |
| Térmico | parcial | O custo do shader em loop só se mede no iPhone do Rafael |
| Snapshots e CI | sim | O shader parado no snapshot. A captura sem app hospedeiro pode não desenhar o shader (como o vidro, ADR 0010); se sair preto, o herói usa o fundo chapado no snapshot e a captura real fica nas fotos da vitrine |
| Marca com risco registrado | sim | O ADR novo registra a regra da Porsche sobre o brasão e o aviso |

**Riscos:**
- **Marca (alto):**
  - a Porsche diz que o brasão só pode ser usado com consentimento expresso e que persegue o uso não autorizado ([trademarks e IPRs](https://www.porsche.com/uk/legal/trademarks-and-other-iprs/));
  - o uso nominativo cobre a palavra "Porsche", não o brasão ([PCA, fair use](https://www.pca.org/sites/default/files/FairUseRulesPCNA.pdf));
  - o repositório é público e é material de entrevista na própria Porsche Digital.
- **Licença da fonte e das fotos:** proíbem redistribuir. Ficam fora do git (decisão 2).
- **Modelo 3D:**
  - a licença CC BY pede o crédito ao autor no README e no Sobre;
  - o modelo reproduz o desenho do Taycan, que é desenho industrial da Porsche, e esse risco entra no mesmo ADR da marca;
  - o peso precisa ficar abaixo de 15 MB em USDZ, com a malha reduzida se preciso;
  - o térmico do RealityKit é medido no aparelho;
  - o RealityKit no simulador e no snapshot sai parado ou não é desenhado. O snapshot usa um quadro parado ou exclui a vista 3D, como o mapa.
- **Metal no SwiftPM:** o `.metal` num pacote precisa compilar no Xcode 26 do CI e no 27 local. Se o SwiftPM não processar, o shader vai para o alvo do app, numa biblioteca Metal padrão, e o design system recebe a `ShaderLibrary` por injeção.
- **Térmico e bateria:** shader em tela cheia com o CoreMotion ligado. O orçamento é parar fora de foco, com pouca energia e com o aparelho quente, e medir 5 minutos no aparelho.
- **Dobrável e iPad:** o reflexo pode ficar estranho em janela pequena ou no meio aberto; nesses casos fica parado até o teste.

**Lacunas:**
- O nome e a cor de cada pintura de exemplo vão no canvas, com o contraste provado.
- A frequência da ignição não tem regra no plugin. A decisão 8 escolhe uma vez por sessão.
- O comportamento do CoreMotion no simulador: a inclinação fica parada, e a prova é no iPhone.

**Quebra:**
- **Pessoas:** nenhuma, porque a demo não tem usuários.
- **Repositório:**
  - o ADR 0002 é substituído, e a constituição muda nas regras 5 e 14;
  - o `Vehicle` ganha um campo opcional (`paint`), e o JSON antigo continua decodificando;
  - os snapshots do herói, da Charging e da splash são regravados;
  - as capturas do README são refeitas.
