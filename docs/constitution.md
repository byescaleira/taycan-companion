# Constituição do Taycan Companion Concept

As regras inegociáveis do repositório. Valem para toda mudança, de qualquer pessoa ou agente, mesmo sem abrir outro documento, e vencem qualquer canvas ou ADR que diga o contrário. Mudar uma regra daqui exige um ADR aceito pelo usuário e a atualização deste arquivo no mesmo commit. O detalhe de cada regra está na skill `byescaleira-sdd` do plugin `byescaleira-workspace`; onde esta demo foge do padrão da skill, o ADR citado na regra vence a skill.

Revisada em 2026-11-28 pelos ADRs [0002](adr/0002-porsche-inspired-visual-without-porsche-assets.md) a [0006](adr/0006-iphone-and-ipad-only.md), aceitos pelo Rafael com o ok do canvas `TCC-001` (regras 3, 5, 7, 9, 12, 13 e a nova 14).

## Regras

1. **Idioma.** Responda em pt-BR, inclusive nas notas de andamento. Código, chaves de texto e commits em inglês.
2. **Processo.** Mudança de comportamento passa pelo SPDD: análise e REASONS Canvas em `spdd/`, ok do usuário no canvas antes do código, canvas corrigido antes do código quando a realidade diverge, `spdd-sync` depois de refatorar. Para tela existente, **crítica honesta antes de redesenhar**, na análise. "Em etapas" = parar e esperar o ok entre etapas.
3. **Arquitetura.** App fino + pacote `TaycanCompanionKit` com um target por feature; features não se importam (navegação por `Route`); models `@MainActor @Observable` injetados por `@Environment(Tipo.self)`, `@Bindable var model = model` dentro do `body`; lógica, cálculo, formatação e ações só no model; views curtas, uma subview por seção. Rede e cache atrás de protocolos do domínio; tipos que cruzam fronteira de isolamento são `Sendable`, estado mutável compartilhado fora da main actor vive num `actor`.
4. **Código.** Zero comentários; zero warnings no Swift 6 com concorrência estrita; Swift Testing para toda lógica nova; tokens do `TaycanCompanionDesignSystem` em vez de números soltos.
5. **Design.** Linguagem inspirada no Porsche Design System com tokens próprios (ADR [0002](adr/0002-porsche-inspired-visual-without-porsche-assets.md)): paleta neutra em claro e escuro, `tint` no primário neutro, fonte do sistema com Dynamic Type, Porsche Next só se existir em `Assets/Porsche/` fora do git; **nunca o brasão, o logotipo, os ícones ou a fonte da Porsche no repositório**. Componentes nativos e HIG; **nunca anéis ou progresso circular** (só barras, sempre `ProgressBar`, um `Gauge` com `.linearCapacity`, nunca `ProgressView(value:)`); toolbar sem `.fill`; herói com a informação principal, chips de estado, barras que preenchem, cascata e `symbolEffect` discretos, rodapés que explicam; confirmações são guias (`GuideSheet`); Reduzir movimento sempre respeitado; layout adaptativo no iPhone (retrato, paisagem, dobrável aberto, fechado e meio aberto, sem nada atravessar a dobra) e no iPad (todas as orientações, Split View e Slide Over).
6. **Textos.** Inglês é a língua primária (texto que só pode ter um idioma fica em inglês), inglês no código, catálogo único com **10 idiomas** (en, pt-BR, es, de, fr, it, ja, ko, zh-Hans, ru), todos `translated`; `Text("Key")` nas telas, `String(appLocalized:)` nos models; plurais por variação; unidades e números pelo `FormatStyle` com a localidade do app.
7. **Verificação.** Durante o trabalho e antes de cada commit `scripts/verify.sh --quick` (geração do projeto, build iOS e `scripts/test.sh --affected`); uma vez antes do merge da fase `scripts/verify.sh --full` (lint, build iOS, a suíte inteira e a auditoria), e o CI do GitHub verde no PR; sempre pelos scripts, na mesma pasta de build e um build pesado por vez; simulador só pelo sim-monitor (`acquire`/`release`, limite global de 2); verificação visual **no iPhone físico** quando disponível; nunca dizer que verificou o que não verificou.
8. **Git flow.** `main` (versão da demo), `development` (integração), `feature/<assunto>` saindo da `development` e voltando com `--no-ff`; nunca commitar direto na `main` ou na `development`.
9. **Aprovação humana.** Criar o repositório remoto, mudar a visibilidade dele, push para `main`, push direto na `development` (o PR da fase é a exceção: o agente o abre e mergeia depois dos checks e dos revisores), merge na `main` e tag de versão só com o ok explícito do usuário, pedido a cada vez. Aprovação anterior não vale para a próxima. O app nunca vai para a App Store nem para o TestFlight.
10. **Paralelismo.** Frentes independentes = um subagente por frente em worktree, com `TAYCANCOMPANION_BUILD_ROOT` próprio, sem simulador; o coordenador integra uma por vez e roda a verificação pesada.
11. **Fiscalização.** O hook do plugin roda a auditoria (`.byescaleira-sdd.json`) ao encerrar e bloqueia com violações; commit ou merge de interface exige a aprovação do revisor de interface (`ui-reviewer`). Exceções legítimas só em `.byescaleira-sdd.json › allow`, com o motivo num ADR.
12. **CI.** GitHub Actions (`.github/workflows/ci.yml`) com os mesmos scripts do uso local, e o projeto gerado pelo XcodeGen a partir do `project.yml`, com o `.xcodeproj` fora do git (ADR [0003](adr/0003-github-actions-and-xcodegen-instead-of-xcode-cloud.md)). O CI não assina, não arquiva e não usa segredos.
13. **Versão.** Mínimo de sistema iOS e iPadOS 26, compilando com o SDK mais novo do runner; tudo do 27 atrás de `#available` com alternativa no 26 (ADR [0006](adr/0006-iphone-and-ipad-only.md)). `MARKETING_VERSION` em SemVer (`1.0.0`), igual em todos os alvos; `CHANGELOG.md` com `Unreleased` atualizado em todo PR; tag `vX.Y.Z` em cada versão da demo na `main`, com ok.
14. **Marca e dados.** O app é um conceito não oficial: o README, a tela Sobre e o rodapé dizem "Unofficial concept made for a job interview, not affiliated with Porsche." Os dados do carro são de exemplo, servidos pelo BFF simulado dentro do app (ADR [0005](adr/0005-simulated-bff-for-vehicle-data.md)); nada sai do aparelho, não há conta nem dado da pessoa, e as partes do template fora da demo ficam fora do repositório (ADR [0004](adr/0004-trim-template-to-demo-scope.md)).

## Onde cada coisa fica

| O quê | Onde |
| --- | --- |
| Problema, público e promessa | [brief.md](brief.md) |
| Análises, canvases e revisões | [spdd/](../spdd/README.md) |
| Decisão e o porquê | [adr/](adr/README.md) |
| Decisões da criação do app (histórico) | [decisions.md](decisions.md) |
| O que falta e o que vem depois | [backlog.md](backlog.md), [roadmap.md](roadmap.md) |
