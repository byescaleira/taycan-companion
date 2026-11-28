# SPDD Review: Fundação e estado do carro (fase 1)

- **Canvas:** [`TCC-001`](../prompt/TCC-001-202611281410-[Feat]-foundation-vehicle-status.md)
- **Escopo:** `bc478b9..91c59b0` (3 commits na `feature/tcc-001-foundation`)
- **Revisor:** agente `byescaleira-workspace:spec-reviewer`, uma rodada, só leitura
- **Veredito:** **Needs Rework** (2 críticos)

## Resumo por seção

| Seção | Estado | Achados |
| --- | --- | --- |
| Requirements | desvio | 2 |
| Entities | ok (`DemoNetwork` espelha `NetworkScenario`) | 1 |
| Approach | desvio | 1 |
| Structure | desvio | 1 |
| Operations | ok | 0 |
| Norms | desvio | 1 |
| Safeguards | desvio | 1 |
| Sincronia | desvio | 2 |

## Achados

| Severidade | Arquivo:linha | Achado | Próximo passo |
| --- | --- | --- | --- |
| crítica | `TaycanCompanionData/Vehicles/HTTPVehicleRepository.swift:18`, `FeatureVehicle/VehicleModel.swift:41` | Divergência: o canvas pede abrir offline com o cache ("Offline. Showing the reading from 10:42"), mas só `status(for:)` cai no cache; `vehicles()` não, e numa abertura a frio offline a tela mostra "Couldn't reach your car" | Corrigir o código: guardar a lista de carros no cache e cair nela offline; teste de repositório e de model |
| crítica | `docs/evidence/TCC-001/qa.md` | Sem prova visual: placeholder com `slow`, troca pelo menu do título (a seta não apareceu no iPhone Duo), Reduzir movimento, aviso do Sobre, tela de erro, VoiceOver ligado e AX5 (só AX3 capturado) | Colher as evidências possíveis no simulador; o que pede toque ou o aparelho entra em "O que não foi verificado" com o roteiro para o Rafael |
| importante | `docs/adr/0007-…md:3`, Approach do canvas | ADR 0007 necessário, mas "Proposto" e não citado no canvas | `spdd-sync` e aceite do ADR pelo Rafael |
| importante | `TaycanCompanion/TaycanCompanion/PrivacyInfo.xcprivacy` | O canvas diz que o manifesto declara `UserDefaults` e data de arquivo; o código não usa API de data de arquivo e o manifesto não mudou (está certo) | `spdd-sync` corrigindo o canvas |
| importante | `FeatureVehicle/VehicleChips.swift:9-19` | Norm "chips pelo `Chip`": chips próprios porque o `Chip` não aceita símbolo | Corrigir o código: `Chip` com símbolo opcional no design system |
| importante | `FeatureVehicle/VehicleScreen.swift:78` | `.tint(Color.primary)` no lugar de um token `concept*` | Corrigir o código |
| importante | `TaycanCompanionMock/MockBFF.swift`, `FeatureSettings/DemoNetwork.swift` | Structure prevê `MockBFFConfiguration.session(scenario:)`; o código tem `MockBFF` com `baseURL` própria e `DemoNetwork` novo; `broken-status.json` e `project-porsche-fonts.yml` fora de Structure | `spdd-sync` |
| informativa | `FeatureVehicle/VehicleModel+Freshness.swift:31`, `MockBFF.swift` | "Last reading N d ago" e 405 em método não GET não pedidos; `.isHeader` no herói | `spdd-sync` (e o `.isHeader` sai pela revisão de interface) |
| informativa | `FeatureVehicle/VehicleModel.swift:55` | `select` não cancela a tarefa; quem cancela é `.task(id:)`, e o model confere o `id` antes de publicar | Nenhum |

## Desvio de intenção

- **Acréscimo não autorizado:** "N d ago", resposta 405 do mock, `broken-status.json` (fixture de teste), `Route` como `struct` vazia (para manter zero warnings), textos de rodapé e de descrição do erro.
- **Omissão:** cache da lista de carros para a abertura offline (crítico 1); provas visuais (crítico 2).
- **Divergência:** `MockBFF` no lugar de `MockBFFConfiguration`; chip próprio; `PrivacyInfo` sem data de arquivo; `GarageSelectionStore` sem `resolve`, com a escolha resolvida no model.

## Decisões implícitas da IA

- `DemoNetwork` espelha `NetworkScenario` e `setNetwork` converte pelo `rawValue`.
- `TaycanCompanionServices.vehicles` cria um repositório e uma sessão por acesso.
- Unidade "d" no frescor depois de 24 h.
- O `GuideSheet` do template ganhou `#if compiler(>=6.4)` para o runner com Xcode 26.6.

## Fora do escopo

Nada do que o canvas exclui foi feito: sem carga remota, Live Activity, Mac ou visionOS, `URLSession` só no mock, nenhum asset da Porsche no git, nenhum comentário no código.

## Correções (2026-11-28)

Painel da mesma rodada: interface **Aprovado** (3 deveria, 2 detalhes), código **Aprovado** (4 deveria, 3 detalhes), segurança **Aprovado** (2 deveria, 4 detalhes).

| Achado | O que foi feito |
| --- | --- |
| Crítico 1, abertura a frio offline | Corrigido no código: o `VehicleSnapshotCache` guarda também a lista de carros e o `HTTPVehicleRepository.vehicles()` cai nela offline; testes `offlineColdStartUsesTheCachedVehiclesAndReading` e `offlineColdStartWithoutCacheThrowsOffline` |
| Crítico 2, provas visuais | AX5 capturado. Placeholder lento, troca pelo menu do título, Reduzir movimento, Sobre, tela de erro e VoiceOver ligado pedem toque no simulador (o acesso não foi concedido nesta sessão) ou o iPhone: ficam em "O que não foi verificado" no PR, com o roteiro em `docs/validation.md`. Rebaixado a importante, porque o processo manda o "não executável aqui" para o PR e nunca para "passou" |
| Chip próprio (Norm) | Corrigido: o `Chip` do design system ganhou `symbol` opcional e o `VehicleChips` usa o `Chip` |
| `.tint(Color.primary)` | Corrigido para `Color.conceptPrimary` |
| Interface: "Refresh" do herói fora do VoiceOver e `.isHeader` | Corrigido: o elemento combinado cobre só os números, a barra e os chips; o frescor visível fica oculto do leitor (já está na frase) e o botão é focável; sem `.isHeader` |
| Interface: placeholder oculto do VoiceOver | Corrigido: lido como "Loading the car's status", traduzido nos 10 idiomas |
| Código: repositório e sessão recriados a cada acesso | Corrigido: `TaycanCompanionServices` cria o BFF e o repositório uma vez |
| Código: `.server` com código de `URLError` e `.server(statusCode: 0)` | Corrigido: caso novo `TaycanCompanionError.unexpected` |
| Código: teste de troca com `Task.sleep` | Corrigido: o teste espera a primeira leitura começar (`statusCalls`) |
| Código: registro do BFF com referência forte | Descartado: a `URLSession` precisa do BFF vivo enquanto existir; com referência fraca, os pedidos de uma sessão cujo BFF saiu de escopo caíam nos protocolos do sistema (testado e revertido). O custo é uma instância por sessão, no app só uma |
| Segurança: actions fixadas por tag | Corrigido: `checkout`, `cache` e `upload-artifact` fixadas pelo SHA do commit |
| Segurança: `.gitignore` só na raiz | Corrigido: `**/PorscheNext*` e `**/Porsche*/Fonts/` |
| Sincronia (ADR 0007, `PrivacyInfo`, `MockBFF`, `DemoNetwork`, `Route`, "N d ago", 405, valores exatos de formato "70°F" e a frase do VoiceOver em en-US) | Plano aprovado pelo Rafael: `spdd-prompt-update` em Requirements ("70°F", psi e bar, a frase do VoiceOver em en-US, a abertura a frio offline) e `spdd-sync` em Entities, Approach (ADR 0007, `.unexpected`), Structure, Operations, Norms e Safeguards; ADR 0007 aceito |
| Detalhes restantes (texto de erro cita Settings › Demo, cabeçalho "Demo" sem `sectionTitle`, `try?` no cache, checksum só no download, Porsche Next num build Release, URL fora do host do mock) | Mantidos; registrados aqui |

Re-revisão: só a dimensão `spec` teve achado crítico; volta depois da sincronia do canvas, sobre o delta `91c59b0..HEAD`.
