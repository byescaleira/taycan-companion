# 0002. Visual inspired by the Porsche Design System, without Porsche's assets

- **Status:** Accepted
- **Date:** 2026-11-28
- **Change:** [`TCC-001`](../../spdd/prompt/TCC-001-202611281410-[Feat]-foundation-vehicle-status.md)

## Context

The standard for Rafael's apps is the native look with the byescaleira brand magenta as `tint` and Bricolage Grotesque for emphasis (constitution, rule 5; `byescaleira-sdd` skill, `design-tokens.md` §5 and §6.3.1). Taycan Companion Concept exists for an interview at Porsche Digital Barcelona, and on 2026-11-28 Rafael asked for a look that talks to the [Porsche Design System](https://designsystem.porsche.com/v3/) (PDS): near-pure black and white, neutral grays, sober typography, no third-party brand color.

The [PDS license](https://designsystem.porsche.com/v3/license) separates two things. The source code is under the Apache License 2.0. The "Porsche Design System Assets" (the Porsche Next font, the icons, the crest and the logotype) have their own license, which only allows use to develop software "on behalf of Porsche" and forbids modifying, redistributing or creating derivative works from them. A public interview repository is not a project for Porsche.

## Decision

- **Follow the PDS language, with own tokens.** `TaycanCompanionDesignSystem` gets its own neutral palette (background, surface, primary and secondary text, low, medium and high contrast, and the state colors success, warning, error and information) for light and dark, chosen to recall the PDS and pass WCAG AA contrast, without copying values from the PDS package. The `tint` is the neutral primary (near black in light, near white in dark), not the magenta.
- **System font by default.** Emphasis stops being Bricolage Grotesque: titles, hero numbers and buttons use SF Pro with the app's own weights and sizes, always with Dynamic Type. Bricolage and `OFL.txt` leave the package.
- **Porsche Next only if it exists locally, outside git.** The app looks for the font in `Assets/Porsche/Fonts/` (a folder in `.gitignore`, never committed, never downloaded by a script or an agent); XcodeGen includes the folder as an optional resource and `TaycanCompanionDesignSystem` registers the font if it is in the bundle. Without the folder, which is the case for the repository and CI, everything falls back to SF Pro with no notice and no warning.
- **No Porsche crest, logotype or icons.** Icons are SF Symbols; the car name is text ("Taycan 4S", "Macan 4 Electric"); the app icon is its own, without a crest or a branded car silhouette.
- **Notice everywhere public.** The README, the About screen and the app footer say "Unofficial concept made for a job interview, not affiliated with Porsche." Cited brands appear only by name.
- **Still holds from rule 5:** never rings or circular progress (battery and charge are bars, through `ProgressBar`), toolbar without `.fill`, hero with the main information, status chips, footers that explain, Reduce Motion, adaptive layout.

## Consequences

- The app reads like a product of the Porsche family without using anything licensed; the repository can be public without the risk of redistributing assets.
- The template's color and typography tokens change in `TaycanCompanionDesignSystem` (the retro and magenta palette leave; the `allow › literal-color` of `.byescaleira-sdd.json` stays restricted to the design system).
- The `ui-reviewer` reviews against this ADR, not against the magenta and Bricolage; `docs/design-system.md` is rewritten in phase 1.
- The constitution, rule 5, changes in the same commit that accepts this ADR.
- Whoever has the Porsche Next license puts the files in the local folder and regenerates the project; this never becomes a CI step.

## Alternatives considered

- **Default look (magenta and Bricolage):** consistent with Rafael's other apps, but it does not talk to the job or to the brand of the car shown.
- **Copy the tokens from the `@porsche-design-system/styles` package:** the code is Apache 2.0, but copying values one by one brings the app closer to a clone and calls for attribution and version tracking; own inspired tokens are enough for the demo.
- **Use Porsche Next and the crest in the repository:** forbidden by the assets license outside projects for Porsche, and the repository will be public.
- **Download the assets in a CI step:** it would still be use and redistribution outside the license, only hidden.
