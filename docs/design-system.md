# Design system

O `TaycanCompanionDesignSystem` é o único lugar com valores visuais. As features usam só os tokens; número solto de espaçamento, raio, opacidade ou fonte nas features, no `AppShell` e no target do app é erro de lint (`design_token_*` em `.swiftlint.yml`). A direção é a do [ADR 0002](adr/0002-porsche-inspired-visual-without-porsche-assets.md): linguagem inspirada no Porsche Design System, com tokens próprios e sem nenhum asset da Porsche. Neste projeto o ADR 0002 vence o `DESIGN.md` da raiz, que é o contrato geral da byescaleira (magenta e Bricolage) sincronizado do workspace.

## Cores

`Styles/Color+Concept.swift`, cada token com claro, escuro e, nos de texto e estado, as variantes de contraste aumentado. Todos os tokens de texto passam no contraste WCAG AA (4,5:1) sobre o fundo e a superfície, conferido em `ConceptColorTests`.

| Token | Claro | Escuro | Uso |
| --- | --- | --- | --- |
| `conceptPrimary` | `#0E0F12` | `#F7F8FA` | `tint` do app (`\.appTint`), barra de carga, ícones dos Ajustes |
| `conceptBackground` | `#FFFFFF` | `#0B0C0E` | Fundo de referência |
| `conceptSurface` | `#EEF0F3` | `#1C1E22` | Superfície e o "neutral-2" das animações |
| `conceptContrastLow` | `#D5D8DD` | `#3A3D43` | Fios e trilhos |
| `conceptContrastMedium` | `#62666E` | `#9A9EA6` | Texto e ícone secundários (`.companion`) |
| `conceptContrastHigh` | `#2F3237` | `#D9DCE1` | Chip neutro (tranca) |
| `conceptSuccess` | `#137A36` | `#3FCB6B` | `.positive`, chip "Charging", barra da carga, Live Activity e Dynamic Island |
| `conceptWarning` | `#8F5400` | `#F2A73B` | `.warning`, chip "Low battery", valor indisponível |
| `conceptError` | `#C0112D` | `#FF6B7D` | `.negative` |
| `conceptInfo` | `#1D5CB8` | `#74AEFF` | `.info`, chip "Plugged in" |

A estrutura (fundos agrupados, linhas, texto principal) continua sendo a do sistema. Não há cor de destaque escolhida pela pessoa: Aparência tem só o tema (sistema, claro, escuro).

## Tipografia

- `Font.concept(_:weight:)` (`Tokens/ConceptFont.swift`) devolve a Porsche Next quando ela foi registrada e a fonte do sistema no resto dos casos, sempre relativa ao estilo de texto (Dynamic Type).
- `ConceptFont.register()` roda no lançamento (`TaycanCompanionAppearance.install()`) e procura `PorscheNext*.otf` ou `.ttf` na pasta `Fonts` do bundle do app. A pasta só existe no bundle quando `Assets/Porsche/Fonts/` existe na máquina (fora do git; `scripts/generate.sh` inclui o `project-porsche-fonts.yml`). No repositório e no CI ela não existe, e o app usa a SF Pro.
- Tokens: `.amountHero`, `.amountTitle`, `.amountRow`, `.amountInput`, `.titleLarge`, `.titleMedium` (todos por `Font.concept`), e `.chipLabel`, `.rowTitle`, `.buttonLabel`, `.rowDetail` (fonte do sistema).

## Outros tokens

| Grupo | Arquivo | Tokens |
| --- | --- | --- |
| Espaçamento | `Tokens/Spacing.swift` | `.spaceHairline` 2, `.space2XS` 4, `.spaceXS` 6, `.spaceS` 8, `.spaceM` 12, `.spaceL` 16, `.spaceInset` 20, `.spaceXL` 24, `.space2XL` 32 |
| Raio | `Tokens/Radius.swift` | `.radiusS` 8, `.radiusM` 16, `.radiusL` 22, `.radiusGroup` 26 |
| Opacidade | `Tokens/Opacity.swift` | `.opacityHidden` 0,02, `.opacityFill` 0,12, `.opacityTint` 0,2, `.opacitySoft` 0,35, `.opacityStrong` 0,8 |
| Tamanho | `Tokens/Size.swift` | `.badgeS` 28, `.badgeM` 36, `.badgeL` 44, `.badgeXL` 56, `.barHeight` 10, `.rowHeight` 44, `.chartHeight` 160 |
| Ícone | `Tokens/IconSize.swift` | `.icon(.xs/.s/.m/.l/.xl/.hero, weight:)` |

## Regras que continuam

- Barras, nunca anéis: carga e progresso pelo `ProgressBar` (um `Gauge` `.linearCapacity`). A variante `ProgressBar(start:end:color:)` anda sozinha pelo tempo (`ProgressView(timerInterval:)` linear) e serve só para o que não recebe atualização, como a Live Activity da carga.
- Live Activity e Dynamic Island: só tokens `concept*` (`conceptSuccess` no raio e no `keylineTint`), texto de peso médio ou maior, "—" sem número, atenuada quando a leitura fica velha (`isStale`), hora de fim arredondada para cima ao minuto.
- Mapa: marcadores com `bolt.fill` e `conceptSuccess` no DC, `powerplug` e `conceptInfo` no AC, o carro com `car.side` em `conceptPrimary`; o mapa sempre interativo, com a mesma informação numa lista.
- Veredito do "Can I make it?": texto e símbolo, nunca só cor (`checkmark.circle` em `conceptSuccess`, `exclamationmark.triangle` em `conceptWarning`), sem medidor.
- Gráfico de consumo: `BarMark` em `conceptPrimary` e a média em `RuleMark` tracejada em `conceptContrastHigh`, com `accessibilityChartDescriptor` e sem animação com Reduzir movimento.
- Toolbar sem símbolos `.fill`.
- Herói com a informação principal, chips de estado e rodapés que explicam.
- Reduzir movimento: a barra aparece já no valor e os números trocam sem `numericText`.
- `MotionBudget.isConstrained` (Modo Pouca Energia ou aparelho quente) para as animações que repetem.
- Animações Lottie de `scripts/animations.py`, com as camadas mapeadas para os tokens `concept*` em `TaycanCompanionAnimationView`.
