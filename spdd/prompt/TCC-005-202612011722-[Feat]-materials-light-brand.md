## Requirements

Quem abre o Taycan Companion Concept quer sentir que o app é do carro, não um formulário de sistema. Quem avalia o Rafael quer ver iOS que vai além do básico: Metal, CoreMotion, RealityKit e háptico, com acessibilidade intacta.

Esta fase entrega:
- **Materiais em Metal** no herói da Vehicle e da Charging:
  - alumínio escovado e titânio;
  - o reflexo segue a inclinação do aparelho;
  - a cor de pintura do carro dá o tom.
- **Barra de luz:** a faixa de LED traseira do Taycan vira a barra de carga dos heróis.
  - Estados: apagada, acesa, pulsando ao carregar e atenuada com leitura velha.
  - Ganha o marcador do limite.
- **Cor de pintura** por carro, vinda do BFF simulado.
- **Ignição** na abertura: a barra de luz acende, o brasão aparece e o háptico acompanha.
- **Marca:** o brasão e o logotipo da Porsche na splash e no Sobre, sempre com o aviso não oficial (ADR 0012).
- **Carro 3D** do Taycan no topo da Vehicle, com um modelo CC BY baixado pelo Rafael, desenhado com RealityKit, que gira com o dedo.
- **Correções da crítica:**
  - a barra verde da Charging parecia carregar quando não estava carregando;
  - o limite só existia em texto;
  - o herói não dizia qual carro era;
  - o botão "Can I make it?" ficava desabilitado sem explicar;
  - a splash tinha sombra fora de token.

Fica de fora:
- fibra de carbono;
- som;
- ícone do app com o brasão;
- fotos oficiais;
- fonte Porsche Next no git;
- modelo 3D do Macan (o Macan fica sem palco 3D);
- tingir o `tint` do app com a pintura;
- mudar a Live Activity;
- merge na `main` e tag, que pedem o ok do Rafael na hora.

### Definição de pronto

#### Materiais e inclinação

- **Herói da Vehicle com metal.**
  - **Given** o Taycan 4S a 78%, com a pintura "Ice Blue"
  - **When** a aba Vehicle abre
  - **Then** o cartão do herói tem fundo de alumínio escovado no tom da pintura, e o nome "Taycan 4S", o "78%", o alcance, a barra de luz e os chips ficam numa placa lisa por cima.
  - Todo texto passa de 4,5:1 sobre a placa (`ConceptColorTests`).
- **O reflexo segue a mão.**
  - **Given** o herói na tela e o aparelho na vertical
  - **When** a pessoa inclina o iPhone para a direita
  - **Then** a faixa de reflexo do metal desliza no mesmo sentido, suavizada, em até 100 ms.
  - **When** ela para de mexer **Then** o reflexo assenta.
  - A inclinação não pede permissão.
- **Herói da Charging em titânio.**
  - **Given** a aba Charging
  - **When** ela abre
  - **Then** o cartão tem fundo de titânio no tom da pintura, com a mesma placa lisa.
- **Reduzir movimento.**
  - **Given** Reduzir movimento ligado
  - **When** o herói aparece
  - **Then** o metal fica parado, sem reflexo pela inclinação, e o CoreMotion não é ligado.
- **Pouca Energia, calor e fundo.**
  - **Given** o Modo Pouca Energia, o aparelho quente (`MotionBudget.isConstrained`) ou o app em segundo plano
  - **Then** o metal fica parado e o CoreMotion é desligado.
  - **When** a condição passa e o app volta ao primeiro plano **Then** o reflexo volta.
- **Contraste aumentado.**
  - **Given** "Aumentar contraste" ligado
  - **Then** o metal perde o brilho especular e fica quase liso, e a placa fica opaca.
- **Carregando, erro e offline.**
  - **Given** a primeira leitura **Then** o placeholder (`redacted`) fica sobre o metal parado.
  - **Given** um erro sem leitura **Then** fica o `VehicleErrorView` atual, sem metal.
  - **Given** offline com cache **Then** o herói com metal fica, com o rótulo de frescor atual.

#### Barra de luz

- **Os estados vêm do domínio.** `ChargeLight.make(charge:plug:session:isStale:)` devolve:
  - `off` com o carro desconectado;
  - `on` conectado e parado;
  - `charging` com a sessão carregando;
  - `stale` quando a leitura é velha (cache offline).

  São testados em Swift Testing.
- **Charging carregando.**
  - **Given** o Taycan carregando, de 78% até o limite de 80%
  - **When** a aba Charging abre
  - **Then** a `LightBar` mostra 40 segmentos, com 31 acesos na cor da pintura.
  - O pulso percorre os segmentos acesos a cada 1,6 s.
  - Um marcador fino fica no segmento 32, o do limite de 80%.
- **Conectado e parado.**
  - **Given** o Taycan conectado e parado
  - **Then** os segmentos acesos ficam fixos, sem pulso, e o marcador continua.
  - A barra deixa de ser verde: o verde (`conceptSuccess`) fica só no chip "Charging".
- **Desconectado.**
  - **Given** o Macan desconectado
  - **Then** a barra fica apagada: os segmentos mostram a carga em contorno, sem brilho, e o texto "Plug in to charge" continua.
- **Leitura velha.**
  - **Given** uma leitura de cache offline
  - **Then** a barra fica atenuada a 35% e parada.
- **Vehicle.**
  - **Given** a aba Vehicle
  - **Then** a barra do herói é a `LightBar` no estado que vem do carro. O `ProgressBar` continua no resto do app e na Live Activity.
- **Reduzir movimento e `MotionBudget`:** sem pulso, a barra fica fixa no estado.
- **VoiceOver:** a barra é escondida, porque o herói já diz "Battery, 78 percent" e o status ("Charging", "Plugged in").

#### Cor de pintura

- **O BFF traz a pintura.**
  - **Given** o `GET /api/v1/vehicles`
  - **Then** cada carro traz `paint`, com `name`, `light` e `dark` em hex:
    - Taycan 4S: "Ice Blue", `#5B8FB9` no claro e `#8DB8DA` no escuro;
    - Macan 4 Electric: "Acid Green", `#5E8C1F` no claro e `#A6D85A` no escuro.
  - **Given** um JSON antigo sem `paint` **Then** o carro decodifica com a pintura neutra (`conceptPrimary`), e o cache antigo continua lendo.
- **A pintura é identidade, não estado.**
  - **Given** a troca de carro pelo título
  - **Then** o herói, o metal e a barra de luz mudam para a cor do novo carro.
  - O `tint`, os chips de estado, os botões e a Live Activity não mudam.
- **Contraste:** a cor de pintura nunca é cor de texto. Os segmentos acesos têm pelo menos 3:1 sobre a placa, por ser elemento gráfico (WCAG 1.4.11), provado em teste.

#### Ignição

- **Primeira abertura da sessão.**
  - **Given** o app frio
  - **When** a splash aparece
  - **Then** a `LightBar` acende das pontas para o centro em até 0,8 s.
  - O brasão faz fade para 100% em 0,4 s.
  - O háptico toca `.impact(.light)` no início e `.success` quando a luz fecha.
  - Tudo termina em até 1,2 s.
- **Nunca segura o app.**
  - **Given** o `LaunchProgress` completo antes de 1,2 s
  - **Then** a splash some e a animação é cortada.
  - **Given** um toque na splash **Then** a animação vai ao estado final.
- **Volta do segundo plano:** **Given** o app voltando do segundo plano **Then** não há ignição de novo.
- **Reduzir movimento:**
  - **Given** Reduzir movimento ligado
  - **Then** a luz aparece acesa e o brasão aparece sem animação;
  - o háptico `.success` toca uma vez.
- **VoiceOver:** a splash é lida como "Taycan Companion Concept" mais o aviso não oficial, e o brasão fica escondido.

#### Marca

- **Splash.**
  - **Given** a splash
  - **Then** o brasão aparece acima do nome, e o aviso "Unofficial concept made for a job interview, not affiliated with Porsche." fica no rodapé da splash.
- **Sobre.**
  - **Given** Settings › About
  - **Then** o topo mostra o brasão e o logotipo da Porsche, com o aviso logo abaixo.
  - A seção "Credits" traz o crédito do modelo 3D: título, autor, licença CC BY 4.0 e link.
- **README:** a galeria continua com o aviso, e uma seção "Credits" traz o modelo 3D e a nota de marca.

#### Carro 3D

- **Palco do Taycan.**
  - **Given** o Taycan 4S na Vehicle
  - **When** a aba abre
  - **Then** acima do herói fica um palco de 220 pt de altura:
    - fundo de metal;
    - o modelo do Taycan em vista três quartos, com iluminação por imagem (IBL) e sombra no chão;
    - uma faixa da barra de luz no chão, na cor da pintura.
- **O 3D mostra o estado, não só enfeita** (crítica dos donos da Lucid, prêmio da Rivian; `docs/research/2026-12-01-car-app-design-references.md`).
  - **Given** o carro carregando **Then** a faixa de luz no chão pulsa como a `LightBar`.
  - **Given** o carro conectado e parado **Then** a faixa fica acesa.
  - **Given** o carro desconectado **Then** a faixa fica apagada.
  - A pintura vai na carroceria.
- **Girar com o dedo.**
  - **Given** o palco
  - **When** a pessoa arrasta na horizontal
  - **Then** o carro gira no próprio eixo vertical, sempre preso ao chão (o eixo y travado, como no exemplo de carro da Apple);
  - **When** ela solta **Then** ele desacelera até parar.
  - Um toque duplo volta à vista três quartos.
- **Giro lento sozinho.** Sem toque, o carro gira 6° por segundo, só em primeiro plano e sem `MotionBudget` restrito nem Reduzir movimento.
- **Pintura:** **Given** o modelo **Then** a carroceria recebe a cor de pintura, quando o modelo tiver um material de carroceria identificável. Se não tiver, o modelo fica com a cor original, registrado no QA.
- **Macan:** **Given** o Macan selecionado **Then** o palco não aparece, e o herói sobe.
- **Erro do modelo:** **Given** o arquivo do modelo ausente ou com falha ao carregar **Then** o palco mostra só o fundo de metal com a barra de luz, sem erro na tela, e o resto da aba funciona.
- **Reduzir movimento:** sem giro sozinho e sem inércia; o arrastar gira direto.
- **VoiceOver:** o palco é um elemento só, "3D model of the Taycan 4S", com a dica "Drag to rotate" e as ações "Rotate left" e "Rotate right".
- **iPad e dobrável:**
  - no iPad, o palco vai para 320 pt;
  - no dobrável meio aberto, o palco fica inteiro de um lado da dobra, como o herói.
- **Peso:** o arquivo USDZ tem até 15 MB e é medido no QA. Cinco minutos na Vehicle no iPhone do Rafael não levam o `thermalState` a `.serious`.

#### Correções da crítica

- **"Can I make it?" sem motivo.**
  - **Given** o Map sem leitura de carga
  - **When** o botão está desabilitado
  - **Then** um rodapé curto diz "Needs the car's charge. Pull to refresh.", e o VoiceOver lê o motivo como dica.
- **Sombra fora de token:** a sombra da splash e do Sobre usa token de sombra novo no design system, sem número solto.

#### Snapshots, testes e vitrine

- **Snapshots com metal e luz.**
  - **Given** a suíte de snapshot no CI
  - **Then** o herói e a splash são regravados, com o metal desenhado chapado (`flatControls`) em ângulo e tempo fixos;
  - a barra de luz é desenhada sem pulso;
  - o palco 3D sai do snapshot.
- **Lógica coberta por Swift Testing:**
  - `ChargeLight`;
  - os segmentos e o marcador da `LightBar` (função pura);
  - a decodificação de `paint`, com e sem o campo;
  - o filtro e a suavização da inclinação;
  - o corte da ignição;
  - o contraste das pinturas;
  - o carregamento do modelo com fallback.
- **Interface:** `LaunchTests` e os fluxos atuais passam no Duo e no CI. A auditoria de acessibilidade passa no Duo.
- **Vitrine:** as capturas do README são refeitas pelo job de UI, e uma captura nova mostra o palco 3D.
- **Aparelho:** o QA no iPhone 17 Pro Max do Rafael registra o reflexo pela inclinação, o pulso, a ignição com háptico, o giro do 3D e os 5 minutos de térmico.

## Entities

```mermaid
classDiagram
    class Vehicle {
        <<Domain, existente>>
        +VehicleID id
        +String displayName
        +PaintColor paint
    }
    class PaintColor {
        <<Domain, novo>>
        +String name
        +UInt32 light
        +UInt32 dark
        +neutral$ PaintColor
    }
    class ChargeLight {
        <<Domain, enum novo>>
        off
        on
        charging
        stale
        +make(charge, plug, session, isStale)$ ChargeLight
    }
    class LightBarModel {
        <<DesignSystem, struct pura>>
        +Int segments
        +Int lit
        +Int? limitIndex
        +make(fraction, limit, count)$ LightBarModel
    }
    class LightBar {
        <<DesignSystem, View>>
        +init(fraction, limit, light, color)
    }
    class ConceptMaterial {
        <<DesignSystem, enum>>
        brushedAluminum
        titanium
    }
    class MaterialSurface {
        <<DesignSystem, View>>
        +init(material, tint, shape)
    }
    class DeviceTilt {
        <<FeatureCore, Observable>>
        +SIMD2~Float~ angle
        +start()
        +stop()
    }
    class IgnitionSequence {
        <<AppShell>>
        +phase
        +run()
        +cut()
    }
    class VehicleStage {
        <<FeatureVehicle, View>>
        +init(vehicle, paint)
    }
    Vehicle --> PaintColor
    LightBar --> LightBarModel
    LightBar --> ChargeLight
    MaterialSurface --> ConceptMaterial
    MaterialSurface --> DeviceTilt
    IgnitionSequence --> LightBar
    VehicleStage --> MaterialSurface
```

- **`PaintColor`:**
  - fica no domínio, com hex claro e escuro e o nome;
  - `Vehicle.paint` tem o padrão `.neutral`, e o init atual continua compilando com o valor padrão;
  - a conversão para `Color` fica no design system, numa extensão de `PaintColor`.
- **`ChargeLight`:** uma função pura do estado do carro.
- **`LightBarModel`:** calcula quantos dos 40 segmentos acendem (arredondando para baixo) e onde fica o marcador do limite (arredondando para cima).
- **`DeviceTilt`:**
  - atrás do protocolo `TiltSource`, para os testes e snapshots injetarem um ângulo fixo;
  - lê `CMMotionManager.deviceMotion.gravity` a 30 Hz e suaviza com média exponencial (α 0,2);
  - limita a ±1.
- **Chaves de ambiente novas:**
  - `materialTilt` (`SIMD2<Float>`), que leva o ângulo atual para o shader;
  - `materialTime` (`Double?`), que fixa o tempo do pulso e do reflexo nos snapshots.
- **Nada muda no BFF** além do `paint`: nenhum contrato existente muda.

## Approach

1. **Marca, materiais e 3D pelo ADR [0012](../../docs/adr/0012-porsche-brand-materials-and-3d-model.md)** (Proposto, Aceito com o ok deste canvas). Ele substitui o ADR 0002 na parte da marca e do visual. A constituição muda nas regras 5 e 14 no mesmo commit.
2. **Metal no design system.**
   - `TaycanCompanionDesignSystem/Shaders/Materials.metal` traz `brushedAluminum` e `titanium` como `[[stitchable]] half4 (float2 position, half4 color, float2 size, float2 tilt, float time, half4 tint)`:
     - ruído direcional para o escovado;
     - grão fino para o titânio;
     - uma faixa especular cuja posição depende do `tilt`.
   - O SwiftPM processa o `.metal` como recurso do alvo (`resources: [.process("Shaders")]`), e a `ShaderLibrary.bundle(.module)` acha as funções.
   - Se o SwiftPM do Xcode 26 não compilar o Metal no pacote, o `.metal` vai para o alvo do app e o design system recebe a `ShaderLibrary` pelo ambiente. Isso é verificado na operação 2, antes de seguir.
3. **Barra de luz.**
   - A `LightBar` desenha 40 cápsulas com `HStack`, os tokens novos `.ledWidth` e `.ledSpacing` e a cor da pintura.
   - O brilho é um `.colorEffect` (o shader `ledGlow`) e o pulso é uma `TimelineView(.animation)` que move a crista.
   - O marcador é uma cápsula mais alta, no `conceptPrimary`.
   - Tudo para com Reduzir movimento e com o `MotionBudget`.
4. **A inclinação** vem do `DeviceTilt`, observado pela `ModelHost` da Vehicle e da Charging.
   - Ela liga no `onAppear` com a cena ativa e desliga no `onDisappear`, com a cena inativa, com Reduzir movimento ou com o `MotionBudget` restrito.
   - O ângulo desce pelo ambiente (`materialTilt`), para o design system não depender do CoreMotion.
5. **Heróis:**
   - um `HeroCard`, novo componente do design system: `MaterialSurface` no fundo e uma placa (`.groupedRow` opaca, `radiusM`) com o conteúdo;
   - `VehicleHero` e `ChargingHero` passam a usar o `HeroCard`, com o nome do carro no topo da placa e a `LightBar` no lugar do `ProgressBar`;
   - a lógica de estado fica nos models (`VehicleModel` e `ChargingModel` expõem `chargeLight` e `paint`).
6. **Ignição:**
   - a `SplashScreen` ganha a `IgnitionSequence`, com fases `dark`, `sweeping` e `lit` dirigidas por uma `Task` cancelável;
   - o `sensoryFeedback` toca nos gatilhos de fase;
   - o `LaunchProgress` corta a sequência;
   - um `@AppStorage` de sessão (memória do processo, não disco) evita repetir na volta do segundo plano.
7. **Marca:**
   - `PorscheCrest` e `PorscheWordmark` como imagesets em PDF vetorial, com "Preserve Vector Data", em `TaycanCompanionResource/Assets/Media.xcassets/Brand/`;
   - os arquivos vêm do pacote de mídia do newsroom da Porsche, fornecidos pelo Rafael em `Assets/Brand/` (ou baixados por um agente só com o ok dele, arquivo por arquivo, com a URL e o tamanho) e convertidos para PDF se vierem em SVG ou EPS.
8. **Carro 3D:**
   - o `VehicleStage` em `FeatureVehicle` usa `RealityView` com câmera virtual;
   - carrega `TaycanModel.usdz` do `TaycanCompanionResource` por `Entity(named:in:)` e posiciona uma luz direcional;
   - o arrastar vira rotação em Y com inércia;
   - a pintura vai para o `PhysicallyBasedMaterial.baseColor` das entidades cujo material tem "paint", "body" ou "carpaint" no nome;
   - o modelo vem do Sketchfab, CC BY: recomendado o [Taycan 2019 de David_Holiday](https://sketchfab.com/3d-models/2019-porsche-taycan-010308f940c342ae919abc776dac13e9), com cerca de 370 mil triângulos;
   - o Rafael baixa o USDZ (o Sketchfab pede conta) e põe em `Assets/Models/`;
   - acima de 15 MB, a malha é reduzida no Reality Converter, com o resultado registrado.
9. **Snapshots:**
   - o `flatControls` também desenha o `MaterialSurface` como cor chapada da pintura e a `LightBar` sem brilho;
   - o `materialTime` fixa o tempo;
   - o palco 3D sai quando `flatControls` é verdadeiro;
   - as referências do herói, da Charging e da splash são regravadas pelo CI (ADR 0010).
10. **Referências** (análise `TCC-005` e a pesquisa [`docs/research/2026-12-01-car-app-design-references.md`](../../docs/research/2026-12-01-car-app-design-references.md)):
    - Apple Design Awards 2024 a 2026:
      - Tide Guide e Moonlitt, com Liquid Glass nos controles e paleta de contexto;
      - Taobao, com modelo 3D na posição e no tamanho certos;
      - PBJ, com háptico como momento narrativo;
      - Rytmos e Sago Mini, com gestos sem instrução;
      - o shader na interface aparece só em jogos, então o metal é um diferencial;
    - o render na cor do carro da Rivian (MotorTrend Best Tech 2025 e 2026), e a crítica de que o 3D da Lucid é "divertido, mas não útil";
    - o RealityKit com IBL e sombra no chão (WWDC23, 10095; WWDC26, 279);
    - o app da Rivian (MotorTrend Best Tech 2025) e o painel dela em Unreal Engine;
    - o Apple Design Award 2025 de Visuals and Graphics;
    - a Communication Light de 56 LEDs do Macan Electric e a boas-vindas do Taycan MY2027;
    - shaders SwiftUI com `layerEffect` (WWDC26, 322) e o cartão holográfico do ShaderKit.
11. **Decisões reversíveis da análise, registradas aqui:**
    - pintura só no herói e na luz;
    - ignição uma vez por sessão;
    - 40 segmentos;
    - pulso de 1,6 s;
    - 3D só no Taycan.

## Structure

- **Domínio** (`TaycanCompanionKit/Sources/TaycanCompanionDomain/`):
  - `Vehicle/PaintColor.swift`;
  - `Vehicle/Vehicle.swift`, com o `paint` e o padrão `.neutral`;
  - `Charging/ChargeLight.swift`.
- **Dados** (`TaycanCompanionData/Vehicles/VehicleDTO.swift`): o `Paint` opcional, mais o cache.
- **Mock** (`TaycanCompanionMock/Resources/Fixtures/vehicles.json`): o `paint` dos dois carros.
- **Design system** (`TaycanCompanionDesignSystem/`):
  - `Shaders/Materials.metal`;
  - `Components/MaterialSurface.swift`, `Components/LightBar.swift`, `Components/LightBarModel.swift` e `Components/HeroCard.swift`;
  - `Styles/PaintColor+Color.swift`;
  - `Tokens/Size.swift` (`.ledWidth`, `.ledSpacing`, `.stageHeight`, `.stageHeightLarge`) e `Tokens/Shadow.swift` (token de sombra);
  - `Styles/EnvironmentValues+Material.swift` (`materialTilt`, `materialTime`).
- **Package:** `TaycanCompanionKit/Package.swift`, com o recurso Metal no design system e o `RealityKit` no `FeatureVehicle` (framework do sistema).
- **FeatureCore:** `Motion/DeviceTilt.swift`, com o `TiltSource` e a implementação do CoreMotion.
- **FeatureVehicle:**
  - `VehicleHero.swift` passa a usar o `HeroCard` e a `LightBar`;
  - `VehicleStage.swift` (novo);
  - `VehicleScreen.swift`, com o palco acima do herói;
  - `VehicleModel+Freshness.swift` ou `VehicleModel+Text.swift`, com `chargeLight` e `paint`.
- **FeatureCharging:** `ChargingHero.swift` passa a usar o `HeroCard` e a `LightBar`, e `ChargingModel+Text.swift` ganha `chargeLight` e `paint`.
- **FeatureMap:** `MapScreen.swift`, com o rodapé do motivo do botão desabilitado.
- **AppShell:** `SplashScreen.swift`, com a `IgnitionSequence`, o brasão e o aviso.
- **FeatureSettings:** `AboutScreen.swift` e `AboutSections.swift`, com o brasão, o logotipo e "Credits".
- **Recursos:** `TaycanCompanionResource/Assets/Media.xcassets/Brand/PorscheCrest.imageset` e `PorscheWordmark.imageset`, e `TaycanCompanionResource/Assets/Models/TaycanModel.usdz`.
- **Testes:**
  - `TaycanCompanionDomainTests/ChargeLightTests.swift`, `PaintColorTests.swift`;
  - `TaycanCompanionDataTests/VehicleDTOPaintTests.swift`;
  - `TaycanCompanionDesignSystemTests/LightBarModelTests.swift`, mais `ConceptColorTests` com o contraste das pinturas;
  - `FeatureCoreTests/DeviceTiltTests.swift`;
  - `AppShellTests/IgnitionSequenceTests.swift`;
  - `FeatureVehicleTests/VehicleStageTests.swift` (carregamento e fallback).
- **Snapshots:** `TaycanCompanionSnapshotTests` com o ambiente de material fixo, as referências regravadas e um teste `vehicleTaycanStage` com o palco fora.
- **Interface:** `ShowcaseCaptureTests`, com a captura `iphone-vehicle-stage-light.png`.
- **Catálogo:** `Localizable.xcstrings`, com as chaves novas nos 10 idiomas: "3D model of the %@", "Drag to rotate", "Rotate left", "Rotate right", "Credits", "Needs the car's charge. Pull to refresh." e os nomes das pinturas.
- **Documentos:**
  - `docs/adr/0012-*` e o índice;
  - `docs/constitution.md` (regras 5 e 14);
  - `docs/design-system.md`, `README.md` (Credits e capturas), `CHANGELOG.md` (`Unreleased`) e `docs/backlog.md`;
  - `docs/evidence/TCC-005/`;
  - `spdd/README.md`.

## Operations

1. **Domínio da pintura e da luz:**
   - `PaintColor(name:light:dark:)` com `static let neutral`;
   - `Vehicle.paint`, com o padrão `.neutral` no init;
   - `ChargeLight.make(charge: StateOfCharge?, plug: PlugState, session: ChargingSession?, isStale: Bool)`:
     - `isStale` dá `stale`;
     - desconectado dá `off`;
     - sessão `.charging` dá `charging`;
     - fora isso, `on`.
   - Testes: os quatro estados; `stale` vence os outros; o padrão neutro.

   Verificação: `scripts/test.sh TaycanCompanionDomainTests`.
2. **Metal no pacote (prova antes de seguir).**
   - `Materials.metal` com `brushedAluminum`, `titanium` e `ledGlow`, mais o recurso no `Package.swift`.
   - `MaterialSurface(material:tint:shape:)` aplica o `.layerEffect` com o `tilt` do ambiente e o tempo da `TimelineView` ou do `materialTime`.
   - Com `flatControls`, desenha só a cor chapada.
   - Prova:
     - build local (Xcode 27) e um job de CI (Xcode 26) compilando o shader;
     - uma prévia no Duo (`TEST_RUNNER_TAYCANCOMPANION_SNAPSHOTS=preview`) mostrando o metal.

     Se o SwiftPM falhar, vale o plano B de Approach 2, registrado no QA.

   Verificação: `scripts/build.sh Debug ios` e o CI do primeiro push.
3. [P] **`LightBar`:**
   - `LightBarModel.make(fraction:limit:count:)`: `lit = floor(fraction × count)` limitado a 0...count; `limitIndex = ceil(limit × count) − 1`;
   - a vista com os 40 segmentos, os estados de `ChargeLight`, o pulso (1,6 s), a atenuação (`opacitySoft`) e o contorno no `off`;
   - `accessibilityHidden(true)`;
   - os tokens `.ledWidth` e `.ledSpacing`.
   - Testes:
     - 0,78 com o limite em 0,8 dá 31 acesos e o marcador no 31;
     - 0 dá 0 acesos;
     - 1 dá 40 acesos;
     - NaN dá 0 acesos;
     - limite nulo não tem marcador.

   Verificação: `scripts/test.sh TaycanCompanionDesignSystemTests`.
4. [P] **Pintura no BFF:**
   - o `paint` no `vehicles.json` com os valores da definição de pronto;
   - o `VehicleDTO.Paint` opcional, em hex `#RRGGBB`;
   - o mapeamento para o domínio, com o `.neutral` quando falta;
   - o cache salva e lê a pintura;
   - `PaintColor+Color` no design system.
   - Testes:
     - JSON com e sem `paint`;
     - hex inválido vira `.neutral`;
     - as duas pinturas passam 3:1 sobre a placa clara e escura (`ConceptColorTests`).

   Verificação: `scripts/test.sh TaycanCompanionDataTests TaycanCompanionDesignSystemTests TaycanCompanionMockTests`.
5. **`DeviceTilt`.** Depende de 2.
   - O protocolo `TiltSource` e a implementação do CoreMotion (30 Hz, gravidade, média exponencial com α 0,2, limite de ±1, eixos pela orientação da interface).
   - `start()` e `stop()` são idempotentes.
   - A `ModelHost` da Vehicle e da Charging liga e desliga conforme a cena, Reduzir movimento e o `MotionBudget`, e põe o ângulo em `materialTilt`.
   - Testes, com uma fonte falsa:
     - a suavização;
     - o limite;
     - a parada com Reduzir movimento e com o `MotionBudget`;
     - start e stop repetidos.

   Verificação: `scripts/test.sh FeatureCoreTests`.
6. **Heróis com material e luz.** Depende de 1 a 5.
   - O `HeroCard` no design system.
   - `VehicleHero` e `ChargingHero` reescritos com o `HeroCard`:
     - o nome do carro no topo da placa;
     - a `LightBar` com `model.chargeLight` e `paint`;
     - alumínio na Vehicle e titânio na Charging.
   - Os models expõem `chargeLight` e `paint`.
   - Os rótulos de VoiceOver não mudam, salvo o nome do carro, que já fazia parte deles.
   - Testes dos models: `chargeLight` e `paint` em cada estado das fixtures (carregando, conectado, desconectado, offline).

   Verificação: `scripts/test.sh --affected` e a prévia de snapshot no Duo.
7. **Ignição e marca.** Depende de 3.
   - A `IgnitionSequence`, com as fases, o corte pelo `LaunchProgress`, o toque que pula e o háptico.
   - A memória de sessão: não repete na volta do segundo plano.
   - A `SplashScreen` com o brasão, a `LightBar` e o aviso.
   - O token de sombra (`Tokens/Shadow.swift`) no lugar dos números da splash e do Sobre.
   - Os assets da marca (`PorscheCrest` e `PorscheWordmark` em PDF vetorial), **com os arquivos fornecidos pelo Rafael**: a operação para e pede os arquivos se eles não existirem.
   - O Sobre com o brasão, o logotipo, o aviso e "Credits".
   - Testes:
     - as fases em sequência;
     - o corte com o progresso completo;
     - sem repetição na mesma sessão;
     - Reduzir movimento vai direto ao final.

   Verificação: `scripts/test.sh AppShellTests FeatureSettingsTests`.
8. **Palco 3D.** Depende de 2 e 4.
   - **Arquivo:** o `TaycanModel.usdz` em `TaycanCompanionResource/Assets/Models/`, **fornecido pelo Rafael**. A operação para e pede o arquivo se ele não existir. O tamanho é medido, e acima de 15 MB a malha é reduzida.
   - **`VehicleStage`:**
     - `RealityView` com o modelo, a luz direcional e a câmera em três quartos;
     - arrastar gira, com inércia;
     - toque duplo volta à vista inicial;
     - giro de 6°/s sozinho, conforme as regras de movimento;
     - a pintura na carroceria;
     - o fallback sem modelo.
   - **Tela:** o palco só no Taycan, com 220 pt (320 pt em largura regular), acima do herói. Sai com `flatControls`.
   - **VoiceOver:** um elemento com rótulo, dica e as ações "Rotate left" e "Rotate right" (15° cada).
   - Testes:
     - a escolha da entidade de pintura por nome;
     - o fallback sem arquivo;
     - o palco escondido no Macan.

   Verificação: `scripts/test.sh FeatureVehicleTests`, mais o Duo e o iPhone do Rafael.
9. [P] **Correções da crítica e textos.**
   - O rodapé e a dica do "Can I make it?" desabilitado no Map.
   - As chaves novas nos 10 idiomas, pelo `scripts/strings.sh` e as traduções.
   - Os nomes das pinturas como texto do app, traduzidos.

   Verificação: a conferência do catálogo, sem chave nova sem tradução.
10. **Snapshots, interface e vitrine.** Depende de 6 a 9.
    - O ambiente de material fixo na `SnapshotScene` (`materialTime` 0, `materialTilt` zero).
    - A gravação pelo CI (`record_snapshots`) e o `scripts/snapshot.sh --download`.
    - A conferência imagem por imagem.
    - A `ShowcaseCaptureTests` com o palco.
    - O CI do PR verde, e as capturas por `scripts/screenshots.sh`.
    - A auditoria de acessibilidade no Duo.

    Verificação: os dois jobs do CI verdes e a auditoria verde no Duo.
11. **QA no aparelho e documentos.** Depende de 10.
    - O app instalado no iPhone do Rafael (`scripts/device.sh`) e o roteiro do aparelho:
      - reflexo pela inclinação;
      - pulso;
      - ignição com háptico;
      - giro e VoiceOver do palco;
      - 5 minutos de térmico, com o `thermalState` registrado.
    - O `qa.md` com as capturas.
    - A constituição, o `design-system.md`, o README (Credits), o CHANGELOG (`Unreleased`) e o backlog (fibra, som, ícone com brasão, 3D do Macan).

    Verificação: `scripts/verify.sh --full` e cada linha do `qa.md` com resultado.

## Norms

- **Processo:**
  - a branch `feature/tcc-005-materials-light-brand` sai da `development`;
  - a análise, o canvas e o ADR 0012 entram no primeiro commit de código;
  - todo commit traz `Canvas: spdd/prompt/TCC-005-202612011722-[Feat]-materials-light-brand.md`.
- **Código:**
  - Swift 6 estrito, zero warnings, zero comentários e SwiftLint estrito;
  - Swift Testing em toda lógica nova;
  - tokens do design system em vez de números soltos, inclusive nos parâmetros dos shaders, que vêm de constantes nomeadas no Swift;
  - o shader não tem lógica de estado: o estado vem do model.
- **Arquitetura:**
  - o design system não importa CoreMotion nem RealityKit;
  - a inclinação desce pelo ambiente;
  - o RealityKit fica só no `FeatureVehicle`;
  - features não se importam.
- **Downloads:** nenhum arquivo é baixado por agente sem o ok do Rafael para aquele arquivo, com a URL, o nome e o tamanho. Por padrão, o Rafael fornece o brasão, o logotipo e o modelo 3D.
- **Licença do modelo:** CC BY 4.0, com o crédito (título, autor, licença e link) no Sobre e no README. Modelos não comerciais ou sem licença clara ficam fora.
- **Verificação:**
  - local, só no iPhone Duo já instalado e no iPhone físico do Rafael;
  - nenhum simulador novo nem runtime baixado;
  - snapshots e capturas pelo CI;
  - um build pesado por vez.
- **Textos:** as chaves novas nos 10 idiomas, `translated`.

## Safeguards

- **Acessibilidade:**
  - nenhum texto sobre o shader, só sobre a placa lisa;
  - o contraste AA do texto e o 3:1 dos segmentos da luz provados em teste;
  - o material, a luz e o brasão escondidos do VoiceOver, e o estado sempre no texto;
  - o palco 3D com rótulo, dica e ações;
  - com Reduzir movimento, nada anima sozinho: sem ignição, pulso, reflexo nem giro;
  - o háptico nunca é o único sinal.
- **Energia:**
  - o CoreMotion e todo efeito que repete param em segundo plano, com o `MotionBudget` restrito e com Reduzir movimento;
  - o palco 3D pausa o giro nas mesmas condições;
  - cinco minutos na Vehicle no iPhone do Rafael não levam o `thermalState` a `.serious`.
- **Abertura:** a ignição nunca atrasa o conteúdo: ela termina em até 1,2 s ou é cortada pelo `LaunchProgress`.
- **Marca e licenças:**
  - o brasão e o logotipo só aparecem com o aviso "Unofficial concept made for a job interview, not affiliated with Porsche." na mesma tela, e no README;
  - a fonte Porsche Next e as fotos oficiais nunca entram no git;
  - o modelo 3D só com licença CC BY e com o crédito;
  - o ícone do app continua sem o brasão.
- **Estado:**
  - a cor de pintura nunca é cor de estado nem de texto, e o `tint` não muda;
  - a barra de luz só pulsa com a sessão carregando;
  - a barra verde não aparece mais sem carga.
- **Valores:**
  - 40 segmentos;
  - pulso de 1,6 s;
  - ignição de até 1,2 s (luz em 0,8 s e brasão em 0,4 s);
  - inclinação a 30 Hz, com α 0,2 e limite de ±1;
  - palco de 220 pt (320 pt em largura regular);
  - giro de 6°/s e ações de 15°;
  - USDZ de até 15 MB;
  - pinturas Ice Blue (`#5B8FB9`/`#8DB8DA`) e Acid Green (`#5E8C1F`/`#A6D85A`).
- **Fora do escopo:**
  - **QUEBRA nenhuma para pessoas**, porque é uma demo sem usuários;
  - no repositório:
    - o ADR 0002 é substituído;
    - a constituição muda;
    - o `Vehicle` ganha um campo com padrão;
    - os snapshots são regravados.
  - Nenhum contrato REST existente muda: o `paint` é opcional.
- **Aprovação humana:** o merge na `main`, a tag e a release só com o ok do Rafael na hora. O app nunca vai para a App Store nem para o TestFlight.
