# SPDD Analysis: Qualidade e vitrine (fase 4)

## Original Requirement

Pedido do Rafael em 2026-11-30, depois do merge da fase 3 (PR #3):

> ok, pode seguir para fase 4

**Escopo desta fase** (do [roadmap](../../docs/roadmap.md), eixo "Qualidade e vitrine"):
- testes de snapshot e de interface no CI;
- auditoria de acessibilidade das telas;
- Fastlane, se a análise justificar;
- capturas no README;
- a versão `1.0.0` na `main`.

A tecnologia prevista é Swift Testing, XCUITest, snapshot (dependência por ADR) e Fastlane (a decidir). Tamanho **M**, a última fase da 1.0.

**Critérios de aceite**, do roadmap, do brief ("prove o stack em cinco minutos de leitura") e da constituição:
- cada tela tem snapshots dos estados principais, em claro, escuro e tamanho de acessibilidade, e o CI falha quando um deles muda sem querer;
- o CI roda os testes de interface dos fluxos principais em todo PR;
- uma auditoria automática de acessibilidade passa em cada aba, e o que ela achar é corrigido ou justificado por escrito;
- os roteiros que ficaram sem prova nas fases 1 a 3 são vistos rodando: AX5, VoiceOver, Reduzir movimento, iPad e dobrável aberto;
- o README mostra o app em capturas e explica como o app é testado;
- a `1.0.0` fica pronta: CHANGELOG, "What's New" e versão iguais nos alvos;
- o CI fica verde, com zero warnings e o projeto saindo do `project.yml`.

## Domain Concept Identification

### Existing Concepts

**Testes de lógica.** 298 testes Swift Testing em 13 alvos do pacote, rodados pelo scheme `TaycanCompanionKitTests`.
- Cada feature já tem stubs de repositório e fixtures (por exemplo, `MapFixtures` e `StubChargerRepository`), com relógio, calendário e locale injetados.
- Os stubs servem para montar uma tela num estado exato sem o BFF.

**Testes de interface.** O alvo `TaycanCompanionUITests` (XCTest, a exceção permitida pela skill) tem um teste só, `LaunchTests`.
- Ele confere as cinco abas e abre Ajustes.
- O auxiliar `XCUIApplication.taycanCompanion()` abre em inglês, em `en_US`.
- `scripts/ui-test.sh` roda o alvo (padrão: iPad Pro 13", iOS 27) e exporta as capturas anexadas.
- **O CI não roda esse alvo.**

**CI.** `.github/workflows/ci.yml` tem um job só (`macos-26`, Xcode 26, o iPhone mais novo disponível): lint, gerar o projeto, build, `scripts/test.sh` e a auditoria.
- A última execução levou cerca de 7 min 30 s.
- O repositório é **público**, então os minutos de macOS do GitHub Actions não custam.

**Estado do app nos testes.** O app guarda a simulação da carga e o cache em Application Support, e os modos da demo (rede, velocidade, carregador) em Ajustes › Demo.
- O único gancho de teste hoje é a chave de depuração `taycancompanion.developer.openURL`, que abre um link do app.
- Não existe um jeito de começar o app num cenário (offline, erro) ou com o estado limpo, a não ser tocando em Ajustes.

**Acessibilidade.** As telas já têm:
- rótulos combinados no herói;
- `accessibilityChartDescriptor` no gráfico;
- a lista como alternativa ao mapa;
- `AdaptiveRow` e uma coluna nos tamanhos de acessibilidade;
- contraste WCAG AA testado em `ConceptColorTests`.

O que nunca foi visto rodando:
- AX5 e a barra de abas em AX5;
- o VoiceOver ligado;
- Reduzir movimento;
- o iPad e o dobrável aberto;
- "Open in Maps";
- o toque em "Find a charger" e numa viagem.

Está registrado nos `qa.md` das fases 1 a 3 e no [backlog](../../docs/backlog.md).

**Versão.**
- `MARKETING_VERSION` já é `1.0.0` no `project.yml`.
- O `CHANGELOG.md` tem tudo em `Unreleased`.
- A tela "What's New" (`Release`, `ReleaseNote.firstVersion`) ainda lista só Vehicle Status, Guides e Ten Languages: faltam Charging, Trips e Map.

**README.** Já tem a tabela "What the job asks for", o processo SPDD e o status por fase. Faltam:
- as capturas;
- a seção de testes, que ainda diz "Snapshot and UI tests come in phase 4".

**Ícone.** O app ainda usa o `TaycanCompanionIcon.icon` do template. O backlog tem "[P1] Ícone próprio".

**Ferramentas locais.**
- Os simuladores instalados são iOS 27.1 e 27.2; **não há runtime iOS 26**, que é o do CI.
- O Ruby é o do sistema (2.6, via rbenv) e o `fastlane` está instalado na máquina do Rafael.

### New Concepts Required

**Snapshot de tela.** A imagem de referência de uma tela num estado fixo, com a aparência, o tamanho de texto e a largura fixados, comparada pixel a pixel com uma tolerância.
- Os dados vêm dos stubs, com relógio, locale e fuso fixos, para a imagem não mudar com o dia.

**Matriz de snapshots.** A lista de quais telas, em quais estados e em quais variações (claro, escuro, AX), sai das matrizes de estados dos Experience Maps das fases 1 a 3.

**Cenário de execução de teste.** Argumentos de execução que o app lê só em build Debug, para o teste de interface abrir:
- com o estado limpo (sem simulação de carga nem cache anterior);
- num modo de rede (normal, lento, offline, erro);
- numa velocidade de carga.

O cenário é o mesmo que Ajustes › Demo já oferece, só que sem tocar na tela.

**Auditoria de acessibilidade automática.** A auditoria do XCTest (`performAccessibilityAudit`, iOS 17 ou mais novo) rodada em cada aba e nas folhas principais.
- Ela acha contraste, alvo pequeno, texto cortado no Dynamic Type, elemento sem rótulo e traço errado.
- Toda exceção é filtrada no teste com o motivo escrito.

**Capturas da vitrine.** As imagens do README, geradas pelos testes de interface em vez de capturadas à mão, para serem refeitas com um comando quando a tela mudar.

### Key Business Rules

- **Determinismo:**
  - um snapshot nunca depende da hora real, da rede, do MapKit nem da animação;
  - o teste de interface nunca depende do estado deixado por outra execução.
- **Uma fonte de verdade para o estado:** o cenário de teste usa os mesmos modos de Ajustes › Demo. Nada de um segundo BFF só para teste.
- **O gancho de teste não chega à versão Release:** os argumentos de execução só valem em Debug.
- **A auditoria não é silenciada em bloco:** cada exceção cita o elemento e o motivo (por exemplo, o controle do sistema que o app não desenha).
- **Uma referência só é regravada de propósito:** a regravação é um comando explícito. O commit que muda uma referência diz por quê.
- **Marca e licença** (ADR 0002): as capturas do README nunca mostram fonte, ícone ou brasão da Porsche. O aviso "Unofficial concept made for a job interview, not affiliated with Porsche." fica junto delas.

## Strategic Approach

### Solution Direction

1. **Snapshots num alvo de teste próprio** (`TaycanCompanionSnapshotTests` no pacote), o único que depende da biblioteca de snapshot.
   - Ele monta cada tela com o model e os stubs da feature, em largura de iPhone e, nas telas com raiz e detalhe, em largura de iPad.
   - Cobre claro, escuro e AX3 nos estados de conteúdo, e só claro nos estados de carregando, vazio, erro e offline.
   - As referências ficam ao lado dos testes, em `__Snapshots__`.
2. **Simulador fixo para os snapshots:** o mesmo modelo e a mesma versão de iOS no CI e na máquina do Rafael, com precisão perceptual de 98%, para o CI não quebrar por diferença de antialiasing.
   - A máquina ganha o runtime iOS 26 que o CI usa.
   - `scripts/test.sh` escolhe esse destino para o alvo de snapshot.
   - `scripts/snapshot.sh --record` regrava as referências.
3. **Cenário de teste no app:** argumentos de execução lidos no `AppShell`, só em Debug, que zeram o estado e aplicam o modo de rede e a velocidade antes da primeira leitura.
4. **Testes de interface dos fluxos principais:**
   - **abas:** as cinco abas abrem;
   - **troca de carro:** pelo menu do título;
   - **carga:** iniciar e parar na velocidade rápida;
   - **mapa:** a lista, a folha do carregador e o "Can I make it?" até Madrid;
   - **viagens:** abrir uma viagem;
   - **offline:** o aviso nas abas.

   Cada aba passa pela auditoria de acessibilidade. Um teste à parte gera as capturas da vitrine.
5. **Um job `ui` no CI**, em paralelo ao job atual, roda `scripts/ui-test.sh` num iPhone e sobe as capturas e o `.xcresult` como artefato. O snapshot entra no job atual, pelo `scripts/test.sh`.
6. **Passada manual de acessibilidade e layout** no simulador, reservada pelo `scripts/simulator.sh`:
   - AX5 e a barra;
   - o VoiceOver ligado nas cinco abas;
   - Reduzir movimento;
   - o iPad;
   - o iPhone Duo aberto e meio aberto.

   O que a auditoria e a passada acharem é corrigido nesta fase. Um redesenho maior vai para o backlog.
7. **Vitrine e versão:**
   - as capturas em `docs/screenshots/` e uma galeria no README;
   - a seção "How it is tested";
   - a linha Testing e o status da fase 4;
   - o "What's New" da `1.0.0` com Vehicle, Charging, Trips, Map, Guides e idiomas, nos 10 idiomas;
   - o `CHANGELOG.md` com a seção `[1.0.0]`.

   O merge na `main` e a tag `v1.0.0` ficam para o fim, com o ok do Rafael na hora (parada 5).

### Experience Map

**Não se aplica: esta fase não cria tela nem fluxo novo.** A matriz de estados de cada tela já está nos Experience Maps das análises [`TCC-001`](TCC-001-202611281410-[Analysis]-foundation-vehicle-status.md), [`TCC-002`](TCC-002-202611291632-[Analysis]-charging-live-activity.md) e [`TCC-003`](TCC-003-202611301137-[Analysis]-trips-chargers.md). Ela vira a matriz de snapshots no canvas, uma linha por célula aplicável.

Por isso o `ux-designer` não foi chamado. As únicas mudanças visíveis previstas são:
- as correções que a auditoria achar;
- o conteúdo do "What's New";
- o ícone, se entrar.

Cada uma passa pelo `ui-reviewer` no fim da fase.

### Key Design Decisions

| # | Decisão | Escolha | Porta | Por quê |
| --- | --- | --- | --- | --- |
| 1 | Biblioteca de snapshot | `swift-snapshot-testing` (Point-Free), fixada no `Package.resolved`, só no alvo `TaycanCompanionSnapshotTests` | `veto` | É a referência de mercado, funciona com Swift Testing e fica fora do app. Vira o ADR 0010 (Proposto com o canvas) |
| 2 | Onde gravar e comparar | Um iPhone fixo no runtime iOS 26 do CI, com precisão perceptual de 98%. O runtime iOS 26 é baixado na máquina do Rafael (cerca de 8 GB) | `veto` | O iOS 27 local e o iOS 26 do CI desenham diferente (Liquid Glass, fontes), e uma referência de um quebra no outro. Plano B: gravar pelo CI num `workflow_dispatch` e baixar o artefato |
| 3 | O mapa nos snapshots | Fora: entram a lista, a folha do carregador, os destinos e o resultado | `reversível` | Os tiles do MapKit carregam pela rede e mudam. O mapa fica coberto pelo teste de interface e pela captura |
| 4 | Locale e relógio dos snapshots | `en_US@measure=metric`, fuso de Nova York e 30/11/2026 10:00, como os testes das features | `reversível` | Os textos já conferidos nos testes de lógica valem nas imagens |
| 5 | Variações | Conteúdo em claro, escuro e AX3. Os outros estados só em claro. A largura do iPad nas telas com detalhe ao lado | `reversível` | Cobre o que quebra (cor, Dynamic Type, coluna dupla) com cerca de 30 imagens, não 200 |
| 6 | Cenário de teste no app | Argumentos de execução lidos no `AppShell` só em Debug: estado limpo, modo de rede e velocidade | `veto` | É código no app, mas não chega ao Release. Sem ele, cada teste dependeria da execução anterior |
| 7 | Testes de interface no CI | Um job `ui` em paralelo no mesmo workflow, num iPhone, com as capturas como artefato | `veto` | O repositório é público, sem custo de minutos. Em paralelo, o PR não espera o dobro |
| 8 | Auditoria de acessibilidade | `performAccessibilityAudit` em cada aba e nas folhas principais, com exceções filtradas por elemento e motivo | `veto` | É a forma automática e repetível de "auditoria das telas". As exceções escritas mostram o critério |
| 9 | Fastlane | Sem Fastlane, com o porquê num ADR e no README (decidido pelo Rafael em 2026-11-30) | `pergunta` | O app não assina nem distribui. Scripts e GitHub Actions cobrem build, testes e capturas |
| 10 | Ícone próprio | Entra na 1.0, sem marca nem silhueta da Porsche, pelo `scripts/icons.sh` (decidido pelo Rafael em 2026-11-30) | `pergunta` | O backlog o tem como P1, e a 1.0 aparece na tela de início e no README |
| 11 | Capturas do README | Geradas pelo teste de interface: iPhone claro e escuro e iPad, em inglês, em `docs/screenshots/` | `reversível` | São refeitas com um comando, e o README não fica com captura velha |
| 12 | Achados grandes da passada manual | Corrigidos nesta fase quando cabem numa tela. Um redesenho vai para o backlog e é declarado no PR | `reversível` | Mantém a fase como M e fecha a 1.0 |

### Alternatives Considered

**Snapshot sem dependência**, com o `ImageRenderer` do SwiftUI e uma comparação própria de PNG. Descartada:
- reescreve o que a biblioteca já faz (diff, tolerância, gravação);
- o `ImageRenderer` não desenha `List`, `Map`, `NavigationStack` nem material de vidro como a tela real.

**Snapshot só no CI**, sem o runtime iOS 26 local. Fica como plano B:
- cada referência nova exige uma volta pelo CI;
- a iteração da fase fica lenta.

**Testes de interface no mesmo job.** Descartada:
- soma cerca de 5 minutos ao caminho do PR;
- em paralelo, o tempo total fica quase o mesmo do job atual.

**Fastlane para tudo** (`scan`, `snapshot`, `gym`). Descartada:
- o app nunca vai para a App Store nem para o TestFlight (constituição, regra 9);
- `gym`, `match` e `pilot` não têm uso;
- `scan` repetiria o `scripts/test.sh`.

**Fastlane só para as capturas** (`fastlane snapshot` em vários idiomas e aparelhos). É a opção mais defensável, se o Rafael quiser mostrar Fastlane:
- gera as capturas do README em mais de um idioma;
- custa um `Gemfile`, o Ruby no CI ou só local, e um segundo caminho de captura ao lado do teste de interface.

**Sem Fastlane, com o porquê escrito.** Recomendada:
- um ADR e um parágrafo no README dizem que Fastlane entra quando houver assinatura e distribuição;
- os scripts e o GitHub Actions cobrem build, teste e capturas;
- mostra critério em vez de uma ferramenta decorativa.

## Risk & Gap Analysis

| Critério de aceite | Coberto pela direção? | Lacuna ou risco |
| --- | --- | --- |
| Snapshots dos estados, em claro, escuro e AX, quebrando o CI quando mudam | sim | Diferença de renderização entre runtimes. Mitigada pelo simulador fixo e pela precisão de 98%. Uma atualização da imagem `macos-26` pode trocar o iOS 26.x e exigir regravar |
| Testes de interface no CI em todo PR | sim | Testes de interface no CI são lentos e às vezes instáveis. Esperas por elemento (`waitForExistence`), nunca `sleep`, e o estado limpo por argumento |
| Auditoria de acessibilidade em cada aba | sim | A auditoria acusa controles do sistema (barra de abas, `Map`) que o app não controla. Cada exceção é filtrada com o motivo |
| Roteiros pendentes das fases 1 a 3 vistos rodando | parcial | iPad e iPhone Duo pelo simulador. A postura aberta do Duo pede o fluxo `app-resizability`, que não está entre as skills desta sessão; o Duo meio aberto fica "não executável aqui" se não houver outro caminho. O iPhone físico é do Rafael |
| README com capturas e seção de testes | sim | As capturas mostram a fonte do sistema, nunca a Porsche Next, mesmo que ela exista na máquina. O teste de captura roda sem a pasta `Assets/Porsche/Fonts/` |
| `1.0.0` pronta | sim | O "What's New" muda textos já traduzidos: chaves novas nos 10 idiomas. A tag e o merge na `main` só com o ok |
| CI verde, zero warnings, `project.yml` | sim | Uma dependência nova no pacote, só de teste. O tempo do job atual cresce com o alvo de snapshot (estimado em 1 a 2 minutos) |

**Riscos:**
- **Tamanho do repositório:** cerca de 30 referências PNG e 3 a 6 capturas de README somam alguns MB. É aceitável para uma demo. As referências ficam em escala 2x para pesar menos.
- **Ruído no diff do PR:** cada mudança de tela regrava imagens. O commit de regravação vem separado e diz qual tela mudou.
- **Runtime local:** baixar o iOS 26 ocupa disco na máquina do Rafael. Se ele preferir não baixar, vale o plano B (gravar pelo CI).
- **Gancho de teste:** um argumento de execução esquecido no Release mudaria o comportamento da demo. Fica atrás de `#if DEBUG`, com um teste que confere o Release sem ele.
- **Live Activity:** a extensão não está no pacote. Os snapshots dela ficam fora; ela continua coberta pela regra `ChargingActivityPlan` e pelas capturas da fase 2.

**Lacunas:**
- Fastlane e ícone decididos pelo Rafael em 2026-11-30: sem Fastlane, com o porquê escrito, e o ícone próprio na 1.0. O ícone é peça criativa e pede referências citadas no Approach do canvas.
- O texto final do "What's New" e da galeria do README é escrito no canvas.

**Quebra:**
- **Pessoas:** nenhuma, porque não há versão publicada antes da `1.0.0`.
- **Repositório:**
  - um alvo de teste e uma dependência de teste novos;
  - um job novo no CI;
  - os argumentos de execução em Debug;
  - o "What's New" com notas novas.

  Nenhum contrato do BFF muda.

**Parada 5, no fim da fase e não nesta análise:** o merge da `development` na `main` e a tag `v1.0.0`, com o ok do Rafael pedido na hora.
