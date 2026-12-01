# Taycan Companion Concept

Guia para qualquer agente de código (Claude Code, Codex, Cursor e afins) e para quem chega ao repositório. É a fonte compartilhada das regras, dos comandos e da estrutura; o `CLAUDE.md` importa este arquivo e acrescenta só o que é do Claude Code.

App demo SwiftUI para iPhone e iPad (iOS 26 ou mais novo): um conceito não oficial de app companheiro de carro elétrico, feito para uma entrevista de iOS Engineer na Porsche Digital Barcelona. Dados de exemplo do Taycan 4S e do Macan 4 Electric vêm de uma API REST simulada dentro do app; nada sai do aparelho. Problema, público e promessa em [docs/brief.md](docs/brief.md).

## Regras

- **Constituição:** [docs/constitution.md](docs/constitution.md) traz as regras inegociáveis (processo, arquitetura, código, design, textos, verificação, git, aprovação humana). Ela vence qualquer outro texto do repositório, inclusive os canvases.
- **Idioma:** responda em pt-BR, inclusive nas notas de andamento; código, chaves de texto, nomes de tipos e commits em inglês.
- **Código:** zero comentários, zero warnings, Swift Testing para toda lógica nova, tokens do design system em vez de números soltos.
- **Aprovação humana:** push para `main`, push direto na `development` (o PR da fase é a exceção: o agente o abre e mergeia depois dos checks e dos revisores), merge na `main`, tag de versão e mudança de visibilidade do repositório só com o ok explícito do usuário, pedido a cada vez. O app nunca vai para a App Store nem para o TestFlight.
- **Marca e licença:** a fonte Porsche Next, os ícones e o brasão da Porsche nunca são baixados nem commitados; a fonte só entra se existir em `Assets/Porsche/Fonts/` (fora do git). Todo lugar público traz "Unofficial concept made for a job interview, not affiliated with Porsche." ([ADR 0002](docs/adr/0002-porsche-inspired-visual-without-porsche-assets.md)).
- **CI:** GitHub Actions (`.github/workflows/ci.yml`) e o projeto gerado pelo XcodeGen a partir do `project.yml`, com o `.xcodeproj` fora do git ([ADR 0003](docs/adr/0003-github-actions-and-xcodegen-instead-of-xcode-cloud.md)). Rode `scripts/generate.sh` antes de abrir o workspace.
- **Simulador:** só pelo sim-monitor ou por `scripts/simulator.sh acquire/release <udid>`, no máximo dois ligados na máquina; verificação visual no iPhone físico quando houver.
- **Cache de build:** `~/Library/Developer/TaycanCompanionBuild`, ou `TAYCANCOMPANION_BUILD_ROOT` próprio por agente em paralelo; um build pesado por vez.

## Fluxo de trabalho (SPDD)

O repositório segue o SPDD (Structured-Prompt-Driven Development, do [open-spdd](https://github.com/gszhangwei/open-spdd)): o prompt estruturado de cada mudança, o **REASONS Canvas**, é versionado junto do código, aprovado antes de gerar e mantido em sincronia depois. **Quando a realidade diverge, corrija o canvas primeiro e depois o código.**

1. **Índice** em [spdd/README.md](spdd/README.md): o código do projeto (`TCC`), a próxima sequência e uma linha por mudança (ID `TCC-<NNN>`, canvas, estado, branch, PR).
2. **Análise** em `spdd/analysis/<ID>-<AAAAMMDDHHmm>-[Analysis]-<descricao>.md`: o quê e o porquê, sem código (Original Requirement, Domain Concept Identification, Strategic Approach, Risk & Gap Analysis). Para tela existente, crítica honesta antes de redesenhar. Termina com as decisões genuínas e "sigo para o canvas?".
3. **REASONS Canvas** em `spdd/prompt/<ID>-<AAAAMMDDHHmm>-[<Tipo>]-<escopo>-<descricao>.md`: Requirements (definição de pronto em Given/When/Then), Entities, Approach, Structure, Operations, Norms e Safeguards. **Nenhum código antes do ok do usuário no canvas.**
4. **Geração** operação por operação, na ordem do canvas, com as Norms e os Safeguards. A análise e o canvas entram no primeiro commit de código, e todo commit da mudança traz `Canvas: spdd/prompt/<arquivo>.md` no corpo. "Em etapas" quer dizer parar e esperar o ok entre uma etapa e outra.
5. **Correção e sincronia:** requisito ou comportamento mudou, o canvas muda antes do código (`spdd-prompt-update`); refatoração muda o código e depois o canvas (`spdd-sync`, com o plano aprovado). O canvas nunca é editado à mão depois do ok.
6. **Revisão e fechamento:** o diff da fase é revisado contra o canvas e pelos revisores que ele toca, uma vez; o PR da fase leva o canvas, a sincronia, os Safeguards e as evidências (`docs/evidence/<ID>/`). Depois do merge, a linha em `spdd/README.md` fica **entregue**; o canvas fica em `spdd/prompt/` como contexto da próxima mudança, sem arquivar.
7. **Decisões** de arquitetura, dados, dependências, plataforma ou exceções do lint e da auditoria viram um ADR em [docs/adr/](docs/adr/README.md), citado em Approach. O `docs/decisions.md` é só o histórico da criação do app.

## Caminho rápido

1. **Dimensione antes de começar:** S (ajuste, bug, polimento, texto) vai direto ao código num commit; se muda um comportamento descrito num canvas, rode antes o `spdd-prompt-update`, e se só refatora uma área com canvas, o `spdd-sync` depois. M (uma feature, uma tela nova ou refeita) passa por análise e canvas. L (app ou área nova) ganha as fases no [roadmap](docs/roadmap.md), com a 1.0 em até ~8 fases, e cada fase segue como uma M.
2. **Padrão em vez de pergunta:** quando a constituição, a skill `byescaleira-sdd` ou o template já respondem, siga e registre a escolha em Approach do canvas. Pergunte só o que muda produto, dinheiro, dados da pessoa ou o que é publicado, com a opção recomendada primeiro, num único lote no fim da análise.
3. **Uma rodada de revisão por fase:** a revisão contra o canvas e os revisores de código, design e acessibilidade, juntos, uma vez, no fim da fase, com as correções na mesma fase; não reabra etapas já aprovadas.
4. **Checkpoint no fim da fase:** `scripts/verify.sh --full`, commit da fase, `spdd/README.md`, roadmap e backlog em dia, canvas em sincronia com o código, e um relatório curto (o que mudou, o que não foi verificado, decisões pendentes). Em trabalho "em etapas", pare ali e espere o ok.

## Comandos

| Comando | Para quê |
| --- | --- |
| `scripts/generate.sh` | Gera o `TaycanCompanion.xcodeproj` pelo XcodeGen fixado (2.46.0); os scripts de build e teste já chamam |
| `scripts/verify.sh --quick` | Durante o trabalho: build iOS e testes dos alvos afetados |
| `scripts/verify.sh --full` | Uma vez, antes do merge da fase: lint, build iOS, suíte inteira e auditoria |
| `scripts/format.sh` | Formata o Swift (`--check` só confere) |
| `scripts/lint.sh` | Formatação e SwiftLint estrito (`.swiftlint.yml`) |
| `scripts/build.sh Debug [ios]` | Build do app |
| `scripts/test.sh [--affected]` | Suíte `TaycanCompanionKitTests` no simulador (só os alvos afetados com `--affected`) |
| `scripts/ui-test.sh` | `TaycanCompanionUITests` |
| `scripts/strings.sh` | Sincroniza o `Localizable.xcstrings` com os textos do último `scripts/build.sh Debug`; depois traduza os 10 idiomas |
| `scripts/audit.sh` | Auditoria do pacote (pula enquanto não houver o `TaycanCompanionAudit`) |
| `scripts/simulator.sh acquire\|release <udid>`, `status` | Reserva, devolve e lista simuladores (limite de 2) |
| `scripts/icons.sh`, `python3 scripts/animations.py`, `node scripts/animation-sheet.mjs <pasta>` | Ícone, animações Lottie em loop e a folha de quadros |

Durante o trabalho e antes de cada commit, `scripts/verify.sh --quick`; uma vez antes do merge da fase, `scripts/verify.sh --full` (`scripts/ui-test.sh` quando a mudança tocar fluxos de interface) e o CI do GitHub verde no PR. Nunca diga que verificou o que não verificou.

## Estrutura

```text
taycan-companion/
├── AGENTS.md, CLAUDE.md           regras para agentes (este arquivo e as notas do Claude Code)
├── project.yml                    projeto do app para o XcodeGen; o .xcodeproj é gerado e fica fora do git
├── .github/workflows/ci.yml       CI no GitHub Actions
├── .claude/                       settings.json (permissões e plugin)
├── .byescaleira-sdd.json          configuração da auditoria do plugin
├── TaycanCompanion.xcworkspace    projeto gerado + pacote; scheme compartilhado TaycanCompanionKitTests
├── TaycanCompanion/               app fino e TaycanCompanionUITests
├── TaycanCompanionKit/            pacote com um target por feature (Sources/<Target>, Tests/<Target>Tests)
├── scripts/                       ferramentas locais e do CI
├── spdd/                          índice, análises, canvases, revisões e histórias (SPDD)
└── docs/                          brief, constituição, ADRs, evidências dos PRs e guias
```

## Documentação

- [Brief](docs/brief.md), [constituição](docs/constitution.md), [SPDD: análises e canvases](spdd/README.md), [ADRs](docs/adr/README.md) e o [histórico de decisões](docs/decisions.md).
- [Arquitetura](docs/architecture.md), [design system](docs/design-system.md), [validação](docs/validation.md), [backlog](docs/backlog.md) e [roadmap](docs/roadmap.md).
- Padrão completo dos apps (processo, arquitetura, design, textos, testes): skill `byescaleira-sdd` do plugin `byescaleira-workspace`; onde esta demo foge dele, valem os ADRs 0002 a 0007.

## Versão

Mínimo iOS e iPadOS 26, tudo do 27 por `#available` (e `#if compiler(>=6.4)` quando a API só existe no SDK 27, porque o runner do GitHub ainda usa o Xcode 26); `MARKETING_VERSION` SemVer igual em todos os alvos; [CHANGELOG.md](CHANGELOG.md) com `Unreleased` atualizado em todo PR; tag `vX.Y.Z` em cada versão da demo na `main`, com o ok do usuário ([constituição](docs/constitution.md), regra 13).

## Git flow

`main` (loja), `development` (integração) e `feature/<assunto>` saindo da `development` e voltando com `git merge --no-ff`. Nunca commite direto na `main` ou na `development`; `main` só por merge pedido pelo usuário. Frentes independentes em paralelo usam um worktree por frente, com `TAYCANCOMPANION_BUILD_ROOT` próprio e sem simulador.
