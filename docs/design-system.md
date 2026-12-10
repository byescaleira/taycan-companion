# Design system

`TaycanCompanionDesignSystem` is the only place with visual values. Features use only the tokens; a loose number for spacing, radius, opacity or font in the features, in `AppShell` and in the app target is a lint error (`design_token_*` in `.swiftlint.yml`). The direction is that of [ADR 0002](adr/0002-porsche-inspired-visual-without-porsche-assets.md): a language inspired by the Porsche Design System, with own tokens and no Porsche asset. In this project ADR 0002 wins over the root `DESIGN.md`, which is byescaleira's general contract (magenta and Bricolage) synced from the workspace.

## Colors

`Styles/Color+Concept.swift`, each token with light, dark and, for the text and state ones, the increased-contrast variants. All text tokens pass WCAG AA contrast (4.5:1) on the background and the surface, checked in `ConceptColorTests`.

| Token | Light | Dark | Use |
| --- | --- | --- | --- |
| `conceptPrimary` | `#0E0F12` | `#F7F8FA` | The app's `tint` (`\.appTint`), charge bar, Settings icons |
| `conceptBackground` | `#FFFFFF` | `#0B0C0E` | Reference background |
| `conceptSurface` | `#EEF0F3` | `#1C1E22` | Surface and the animations' "neutral-2" |
| `conceptContrastLow` | `#D5D8DD` | `#3A3D43` | Hairlines and tracks |
| `conceptContrastMedium` | `#62666E` | `#9A9EA6` | Secondary text and icon (`.companion`) |
| `conceptContrastHigh` | `#2F3237` | `#D9DCE1` | Neutral chip (lock) |
| `conceptSuccess` | `#137A36` | `#3FCB6B` | `.positive`, "Charging" chip, charge bar, Live Activity and Dynamic Island |
| `conceptWarning` | `#8F5400` | `#F2A73B` | `.warning`, "Low battery" chip, unavailable value |
| `conceptError` | `#C0112D` | `#FF6B7D` | `.negative` |
| `conceptInfo` | `#1D5CB8` | `#74AEFF` | `.info`, "Plugged in" chip |

The structure (grouped backgrounds, rows, main text) stays the system's. There is no accent color chosen by the person: Appearance has only the theme (system, light, dark).

## Typography

- `Font.concept(_:weight:)` (`Tokens/ConceptFont.swift`) returns Porsche Next when it was registered and the system font in all other cases, always relative to the text style (Dynamic Type).
- `ConceptFont.register()` runs at launch (`TaycanCompanionAppearance.install()`) and looks for `PorscheNext*.otf` or `.ttf` in the app bundle's `Fonts` folder. The folder only exists in the bundle when `Assets/Porsche/Fonts/` exists on the machine (outside git; `scripts/generate.sh` includes `project-porsche-fonts.yml`). In the repository and in CI it does not exist, and the app uses SF Pro.
- Tokens: `.amountHero`, `.amountTitle`, `.amountRow`, `.amountInput`, `.titleLarge`, `.titleMedium` (all through `Font.concept`), and `.chipLabel`, `.rowTitle`, `.buttonLabel`, `.rowDetail` (system font).

## Other tokens

| Group | File | Tokens |
| --- | --- | --- |
| Spacing | `Tokens/Spacing.swift` | `.spaceHairline` 2, `.space2XS` 4, `.spaceXS` 6, `.spaceS` 8, `.spaceM` 12, `.spaceL` 16, `.spaceInset` 20, `.spaceXL` 24, `.space2XL` 32 |
| Radius | `Tokens/Radius.swift` | `.radiusS` 8, `.radiusM` 16, `.radiusL` 22, `.radiusGroup` 26 |
| Opacity | `Tokens/Opacity.swift` | `.opacityHidden` 0.02, `.opacityFill` 0.12, `.opacityTint` 0.2, `.opacitySoft` 0.35, `.opacityStrong` 0.8 |
| Size | `Tokens/Size.swift` | `.badgeS` 28, `.badgeM` 36, `.badgeL` 44, `.badgeXL` 56, `.barHeight` 10, `.rowHeight` 44, `.chartHeight` 160 |
| Icon | `Tokens/IconSize.swift` | `.icon(.xs/.s/.m/.l/.xl/.hero, weight:)` |

## Rules that stay

- Bars, never rings: charge and progress through `ProgressBar` (a `Gauge` `.linearCapacity`). The `ProgressBar(start:end:color:)` variant moves by itself with time (linear `ProgressView(timerInterval:)`) and serves only what receives no updates, like the charging Live Activity.
- Live Activity and Dynamic Island: only `concept*` tokens (`conceptSuccess` on the radius and on the `keylineTint`), text of medium weight or heavier, "—" with no number, dimmed when the reading gets old (`isStale`), end time rounded up to the minute.
- Map: markers with `bolt.fill` and `conceptSuccess` for DC, `powerplug` and `conceptInfo` for AC, the car with `car.side` in `conceptPrimary`; the map always interactive, with the same information in a list.
- "Can I make it?" verdict: text and symbol, never color alone (`checkmark.circle` in `conceptSuccess`, `exclamationmark.triangle` in `conceptWarning`), no gauge.
- Consumption chart: `BarMark` in `conceptPrimary` and the average in a dashed `RuleMark` in `conceptContrastHigh`, with `accessibilityChartDescriptor` and no animation with Reduce Motion.
- Toolbar without `.fill` symbols.
- Hero with the main information, status chips and footers that explain.
- Reduce Motion: the bar appears already at the value and the numbers change without `numericText`.
- `MotionBudget.isConstrained` (Low Power Mode or a hot device) for the animations that repeat.
- Lottie animations from `scripts/animations.py`, with the layers mapped to the `concept*` tokens in `TaycanCompanionAnimationView`.
