# SPDD Analysis: Fundação e estado do carro (fase 1)

## Original Requirement

Pedido de 2026-11-28 (a sessão que coordena a candidatura do Rafael à vaga de iOS Engineer da Porsche Digital Barcelona), como tamanho **L** (app novo):

> O que o app é: um conceito de "companheiro do carro elétrico" no estilo Porsche, chamado **Taycan Companion Concept** [...]. Telas-alvo da 1.0 da demo: estado do carro e da bateria (dados de exemplo realistas do Taycan e do Macan Electric), carga (iniciar/parar, programar, tempo até cheio, Live Activity da carga), viagens e carregadores próximos (dados de exemplo ou API pública). A demo precisa mostrar exatamente o stack da vaga: Swift 6 com concorrência estrita (`Sendable`, `actor`, `@MainActor`), SwiftUI, modularização por SPM, Swift Testing, acessibilidade e localização, XcodeGen e GitHub Actions, e um README que explica como o app foi feito com IA pelo processo SPDD.

Desvios pedidos, cada um com ADR: visual inspirado no Porsche Design System no lugar do magenta e da Bricolage ([0002](../../docs/adr/0002-porsche-inspired-visual-without-porsche-assets.md)); GitHub Actions e XcodeGen no lugar do Xcode Cloud ([0003](../../docs/adr/0003-github-actions-and-xcodegen-instead-of-xcode-cloud.md)); partes do template fora da demo desligadas ou removidas ([0004](../../docs/adr/0004-trim-template-to-demo-scope.md)). Restrição não negociável: a Porsche Next, os ícones e o brasão nunca são baixados nem commitados; o código procura a fonte numa pasta local fora do git e cai para a do sistema; o README traz "Unofficial concept made for a job interview, not affiliated with Porsche".

**Escopo desta fase (do [roadmap](../../docs/roadmap.md)):** a fundação técnica (XcodeGen, GitHub Actions, template aparado, design system novo, BFF simulado com cache, README) e a primeira tela de produto, o estado do carro e da bateria com a troca entre os dois carros. Carga, Live Activity, viagens e carregadores ficam para as fases 2 e 3.

Critérios de aceite que vêm do pedido: o app abre no Taycan ou no Macan com carga, alcance e estado de exemplo realistas; o CI do GitHub compila e testa a cada PR; o projeto sai do `project.yml`; nenhum asset da Porsche no repositório; o README explica o processo e o aviso de marca; zero warnings no Swift 6 estrito; Swift Testing na lógica nova; VoiceOver, Dynamic Type e 10 idiomas na tela nova.

## Domain Concept Identification

### Existing Concepts

- **Seções e rotas** (`AppSection` em `FeatureCore/Navigation/AppSection.swift`, `Route` em `Route.swift`, `DeepLink` no `AppShell`): hoje `home` e `settings`, com a rota `item(id:)` e o link `taycancompanion://items`. A seção `home` vira `vehicle`; a rota de item sai.
- **Erro do app** (`TaycanCompanionError` em `TaycanCompanionDomain`): casos de banco (`onFetch`, `onSave`, `onRemove`, `persistence`). Ganha os casos de rede; os de gravação saem com o banco.
- **Flags** (`FeatureFlag`, `FeatureFlags` no `FeatureCore`, `RemoteFlag` no domínio): só `guides`, com fonte remota no CloudKit. Fica só a fonte local (ADR 0004).
- **Ajustes** (`SettingsScreen`, `SettingsSections`, `FlagsSection` no `FeatureSettings`): Aparência, Idioma, Guias, Sobre e a página "Developer" com as flags. Ganha a seção "Demo" do modo de rede.
- **Design system** (`TaycanCompanionDesignSystem`): `ProgressBar` (um `Gauge` linear), `Chip`, `SymbolBadge`, `AdaptiveList`, tokens de espaço, raio, opacidade e tipografia, `EmphasisFont` (registra a Bricolage do bundle por CoreText), `Color+Enxame` (magenta) e `Color+Retro`. A forma de registrar fonte por CoreText é reaproveitada para a Porsche Next opcional; a paleta e a Bricolage saem (ADR 0002).
- **Início de exemplo** (`FeatureHome`: `HomeModel`, `HomeScreen`, `ItemEditorModel`, sobre `Item` e `Repositories` do SwiftData). Sai inteiro; o Vehicle não reaproveita nada dele além do padrão de model e herói.
- **Composição** (`TaycanCompanionApp`, `TaycanCompanionBootstrap`, `TaycanCompanionWindow`, `TaycanCompanionServices`): hoje abre o banco com CloudKit e a atualização obrigatória antes da janela. Passa a montar o repositório do carro sobre a `URLSession` do BFF simulado.

### New Concepts Required

- **Carro** (`Vehicle`): identidade (`id`, nome de exibição "Taycan 4S" ou "Macan 4 Electric", modelo, ano, cor de exemplo) e a ficha (`VehicleSpec`: bateria bruta e útil em kWh, potência máxima AC e DC em kW, consumo WLTP).
- **Estado do carro** (`VehicleStatus`): leitura num instante (`readAt`) com a carga em % (`StateOfCharge`, 0 a 100), o alcance estimado, a tomada (`PlugState`: desconectado, conectado, carregando), as portas (`LockState`), a cabine (temperatura e se a climatização está ligada), o hodômetro e a pressão de cada pneu, que pode faltar.
- **Frescor da leitura** (`ReadingFreshness`): atual, velha (mais de 15 min) ou do cache offline, calculada a partir de `readAt` e de um relógio injetável.
- **Repositório do carro** (`VehicleRepository`, protocolo do domínio): lista os carros e lê o estado de um; a implementação HTTP mora no `TaycanCompanionData`.
- **BFF simulado** (`TaycanCompanionMock`): `URLProtocol` com as rotas `GET /api/v1/vehicles` e `GET /api/v1/vehicles/{id}/status`, fixtures JSON e o cenário de rede (`NetworkScenario`: normal, lento, offline, erro do servidor) (ADR 0005).
- **Cache da última leitura** (`actor` no `TaycanCompanionData`): guarda o último estado bom de cada carro em JSON na Application Support, para o estado offline.
- **Carro escolhido** (`GarageSelection`): o `id` do carro lembrado no aparelho; inválido ou ausente cai no primeiro da lista.
- **Feature Vehicle** (`FeatureVehicle`, model `VehicleModel`): a tela principal, no lugar do `FeatureHome`.

### Key Business Rules

- Carga mostrada em % inteiro de 0 a 100; **bateria baixa** com 20% ou menos (chip "Low battery" na cor de atenção, com símbolo e texto).
- O alcance vem do BFF (estimativa do carro), em km; a tela formata pela localidade (`Measurement` com uso `.road`: km na maior parte, mi em en-US), sem recalcular.
- **Leitura velha:** `readAt` há mais de 15 min mostra "Last reading 3 h ago" e a ação "Refresh"; até 15 min, "Updated 5 min ago".
- **Offline com cache:** mostra a última leitura com "Offline. Showing the reading from 10:42"; offline sem cache é erro.
- Trocar de carro cancela a leitura em andamento; a resposta do carro anterior nunca aparece no novo.
- Os dois carros de exemplo, com números próximos aos publicados pela Porsche e conferidos na geração (o consumo WLTP do Taycan 4S, "20.1 – 17.6 kWh/100 km", está na [newsroom](https://newsroom.porsche.com/en/products/taycan/)):

  | Carro | Bateria bruta / útil | DC máx. | AC | Leitura de exemplo |
  | --- | --- | --- | --- | --- |
  | Taycan 4S | 105 / 97 kWh | 320 kW | 11 kW | 78%, 452 km, conectado sem carregar, trancado, 21 °C, 12 480 km, quatro pneus |
  | Macan 4 Electric | 100 / 95 kWh | 270 kW | 11 kW | 18%, 98 km, desconectado, destrancado, 19 °C, 5 210 km, pneu traseiro direito sem leitura |

## Strategic Approach

### Solution Direction

Primeiro a base que todas as fases usam: o projeto passa a ser gerado pelo XcodeGen, o GitHub Actions roda lint, build, testes e auditoria em cada PR, e o template perde tudo o que a demo não usa (loja, CloudKit, atualização obrigatória, web, ponte, admin, o exemplo `Item`). O design system troca o magenta e a Bricolage por uma paleta neutra inspirada no PDS, com a fonte do sistema e o registro opcional da Porsche Next a partir de uma pasta fora do git. Os dados do carro vêm de um repositório HTTP de verdade (`URLSession`, `Codable`, erros tipados) que conversa com um BFF simulado por `URLProtocol` dentro do app, com cache da última leitura num `actor`. Sobre isso, a aba Vehicle mostra o carro escolhido: herói com a carga e o alcance, chips de estado, detalhes e o frescor da leitura, com os estados de carregamento, parcial, erro e offline à vista, e a troca entre Taycan e Macan no menu do título. O README fecha a fase contando o processo SPDD e o aviso de marca.

### Experience Map

Do agente `ux-designer` (2026-11-28), revisto com as decisões desta análise.

**Jornada.** Entra pelo ícone do app na aba Vehicle (não há widget, link nem notificação nesta fase). Quer saber se o carro chega aonde vai. Termina ao ver "78%" e "452 km" no topo com a hora da leitura; o carro escolhido fica lembrado.

**Fluxos.**

| Fluxo | Passo | Tela | O que a pessoa faz | Saída |
| --- | --- | --- | --- | --- |
| A. Ver e atualizar | 1 | Vehicle | Abre o app | Último carro escolhido; placeholder da forma até a resposta |
| | 2 | Vehicle | Puxa para atualizar ou toca "Refresh" | Dados novos e "Updated just now" |
| B. Trocar carro | 1 | Vehicle | Toca no título (nome do carro) | Menu com "Taycan 4S" e "Macan 4 Electric", o atual marcado |
| | 2 | Vehicle | Escolhe o outro | O Vehicle passa ao carro novo, com a leitura dele |
| C. Modo de rede | 1 | Settings › Demo | Escolhe "Offline", "Slow" ou "Server error" | O próximo "Refresh" mostra o estado correspondente |

Nada destrutivo nem digitado; não há confirmação. Fechar o menu sem escolher não muda nada.

**Matriz de estados.**

| Tela | Conteúdo | Parcial | Vazio | Carregando | Erro | Sem permissão | Offline | Limite do Pro |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Vehicle | Herói "78%" e "452 km" com `ProgressBar`; chips "Locked", "Plugged in", "Charging", "Low battery"; detalhes; "Updated 5 min ago". O % só no herói | Leitura velha: conteúdo fica, "Last reading 3 h ago" e "Refresh". Pneu sem leitura: "Unavailable" na linha | n/a: sempre há um carro (fixtures) | Primeira leitura: placeholder da forma (`redacted`), sem nada abaixo de 1 s. Atualizar: o conteúdo antigo fica, com o indicador do sistema | Sem dado: "Couldn't reach your car" com "Try Again" na tela, sem alerta. Com dado: conteúdo preservado e o aviso no rodapé. Tempo esgotado: "This is taking too long. Try again." | n/a: sem localização nem notificação nesta fase | Com cache: "Offline. Showing the reading from 10:42", sem alerta. Sem cache: estado de erro | n/a: não há Pro |
| Menu do carro | Os dois carros, o atual com marca | n/a: lista local | n/a: lista fixa | n/a: local, abaixo de 1 s | n/a: escolha salva inválida cai no primeiro carro | n/a | n/a: funciona sem rede | n/a |
| Settings | Aparência, Idioma, Guias, Demo, Sobre, rodapés que explicam | n/a | n/a | n/a | n/a | n/a | n/a: tudo local | n/a |

**Por plataforma.** iPhone: uma coluna; "Refresh" visível na toolbar além do puxar. iPad: herói e detalhes em duas colunas pelo `AdaptiveList`; mesmo menu no título. Mac e visionOS: fora da 1.0 se o ADR 0006 for aceito; senão, "Refresh" no menu com ⌘R e sem puxar.

**Crítica da versão atual** (o `FeatureHome` que sai; o Vehicle é tela nova):

| Defeito | Onde | Problema |
| --- | --- | --- |
| Texto que parece botão | `HomeScreen.swift:36` | "Add Item" não tem relação com um carro |
| Promessa sem função | `HomeScreen.swift:47-52` | O vazio com o exemplo "First idea" ensina um fluxo que não existe |
| Estado que mente | `HomeScreen.swift:26` | Falha de carga vira alerta; o erro deveria ficar na tela |
| Informação que falta | `HomeScreen.swift:25` | O `load()` não diz quando foi a leitura nem se o dado é velho |

A Solution Direction responde a cada um: a tela nova não tem criação, o vazio não existe (sempre há carro), o erro fica na tela e o frescor da leitura é parte do herói.

### Key Design Decisions

| Decisão | Escolha | Trade-off | Porta |
| --- | --- | --- | --- |
| Plataformas da 1.0 | iPhone e iPad (ADR 0006) | CI e verificação mais curtos; perde Mac e visionOS, que a vaga não pede | pergunta |
| Repositório no GitHub | Criar `byescaleira/taycan-companion` público agora, push só da `feature/*` e o PR da fase pelo `gh` | Checks visíveis no PR e runner macOS sem custo em repositório público; o trabalho em andamento fica visível | pergunta |
| Visual | Tokens próprios inspirados no PDS, fonte do sistema, Porsche Next opcional fora do git (ADR 0002) | Lê como Porsche sem usar asset licenciado; os tokens do template mudam | reversível (pedido do Rafael) |
| CI e projeto | GitHub Actions e XcodeGen, `.xcodeproj` fora do git, `swift-format` no lugar do SwiftFormat (ADR 0003) | Mostra o stack da vaga; obriga a manter o `project.yml` e fixar a versão do Xcode no runner | reversível (pedido do Rafael) |
| Aparar o template | Remover loja, CloudKit, atualização obrigatória, web, ponte, admin, App Store, `Item` e o banco SwiftData (ADR 0004) | Repositório legível e build curto; o que sai fica no histórico | veto |
| Dados do carro | `HTTPVehicleRepository` com `URLSession` contra um BFF simulado por `URLProtocol` no target `TaycanCompanionMock` (ADR 0005) | Mostra rede, `Codable`, erros e testes determinísticos; um target a mais no app | veto |
| Cache | Última leitura boa por carro em JSON na Application Support, num `actor` | Permite o estado offline; não guarda histórico | reversível |
| Troca de carro | Menu no título da navegação (`toolbarTitleMenu`), não uma folha "Garage" como sugeriu o `ux-designer` | Duas opções fixas cabem num menu do sistema (HIG, menus para poucas escolhas); a folha volta se a garagem crescer | veto |
| Modos de rede | Seção "Demo" em Ajustes, também no Release, com "Normal", "Slow", "Offline" e "Server error" | Mostra os estados na entrevista sem mexer no Wi-Fi; é um controle que um app real não teria | veto |
| Limiar de leitura velha | 15 min | Valor de produto sem fonte; fácil de mudar no Safeguard | reversível |
| Idiomas | Os 10 do padrão (`defaults.md`) | Catalão e alemão em destaque para Barcelona ficam no backlog | reversível (padrão) |
| Unidades | `Measurement` pela localidade (km ou mi, °C ou °F, bar ou psi) | Mostra localização de verdade; os testes fixam en-US e de-DE | reversível |

### Alternatives Considered

- **Fase 1 só técnica, sem tela:** deixaria a primeira entrega sem nada para mostrar; o Vehicle é pequeno e usa toda a fundação.
- **Dados fixos em memória:** não mostra rede, `Codable`, cache nem erro (ADR 0005).
- **Folha "Garage" para trocar de carro:** o `ux-designer` sugeriu; para duas opções fixas, o menu do título é mais leve e é do sistema.
- **Guardar a leitura no SwiftData:** schema e migração para duas leituras; o JSON basta (ADR 0004).
- **Copiar o app My Porsche tela a tela:** recriação de produto existente, fora do que a demo pode ser; o concept segue a linguagem, não as telas.

## Risk & Gap Analysis

| Critério de aceite | Coberto pela direção? | Lacuna ou risco |
| --- | --- | --- |
| Abre no Taycan ou no Macan com dados realistas | sim | Números da ficha conferidos na geração; o README diz que são exemplo |
| CI do GitHub compila e testa a cada PR | parcial | Depende de o Rafael criar o repositório; sem remoto, o workflow só é validado localmente |
| Projeto sai do `project.yml` | sim | Workspace e schemes precisam sair iguais aos do template |
| Nenhum asset da Porsche no repositório | sim | Safeguard com `git ls-files` e `.gitignore` |
| README com o processo e o aviso | sim | — |
| Zero warnings no Swift 6 estrito | sim | `URLProtocol` é uma classe do Foundation com estado estático; precisa de isolamento explícito |
| Swift Testing na lógica nova | sim | — |
| VoiceOver, Dynamic Type e 10 idiomas na tela nova | sim | Traduções de termos de carro ("state of charge") revisadas pela terminologia fixa |

- **Riscos:**
  - O runner macOS do GitHub pode não ter o Xcode com o SDK que o Mac do Rafael usa → o workflow escolhe a versão instalada mais nova por `xcode-select`, o código da fase não usa API só do 27 e o primeiro PR confirma o ambiente.
  - `URLProtocol` com estado global (o cenário de rede) em Swift 6 estrito → o cenário fica num tipo `Sendable` protegido (`Mutex` ou `actor`) e cada teste usa a própria `URLSessionConfiguration`, sem estado compartilhado entre testes paralelos.
  - Remover o banco e o CloudKit mexe na composição do app inteiro → a operação de aparar vem antes de qualquer tela nova, com build e testes verdes sozinha.
  - Pastas pessoais na árvore de trabalho (`curriculo/`, `documentos-diploma/`, `entrevista-kit/`, `entrevista-porsche/`, `fontes-latex/`, `fontes-orig/`, criadas por outra sessão) num repositório que vai ser público → já estão no `.git/info/exclude` (local, nunca commitado); o ideal é movê-las para fora do repositório antes do primeiro push.
  - Uso das marcas "Porsche" e "Taycan" num repositório público → nome sempre com "Concept", aviso em todo lugar público, sem logotipo nem fonte, nunca na App Store (constituição, regra 14).
- **Lacunas:** nenhuma sem padrão além das duas perguntas (plataformas e repositório). O canvas foi escrito com as opções recomendadas; se o Rafael escolher outra, o canvas muda antes do ok.
- **Quebra:** nenhuma para pessoas, porque não há versão publicada. Para o repositório: o `.xcodeproj` sai do git, o link `taycancompanion://items` e o atalho "New Item" deixam de existir, e as chaves de texto do exemplo saem do catálogo.
