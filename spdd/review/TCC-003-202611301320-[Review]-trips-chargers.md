# SPDD Review: Viagens e carregadores (fase 3)

- **Canvas:** [`TCC-003`](../prompt/TCC-003-202611301137-[Feat]-trips-chargers.md)
- **Escopo:** `development..07df779` (5 commits na `feature/tcc-003-trips-chargers`, todos com `Canvas:`)
- **Revisor:** agente `byescaleira-workspace:spec-reviewer`, uma rodada, só leitura
- **Veredito:** **Needs Rework** (1 crítico)

## Resumo por seção

| Seção | Estado | Achados |
| --- | --- | --- |
| Requirements | desvio leve | 2 |
| Entities | desvio | 2 |
| Approach | ok | 0 |
| Structure | desvio | 3 |
| Operations | desvio | 2 |
| Norms | ok | 0 |
| Safeguards | ok | 0 |
| Sincronia | desvio | 2 |

**O que o revisor conferiu à mão:**
- **Números:** Zaragoza chega com 25% e carrega até 65%. Montserrat no Macan dá 6%. O alcance a 80% dá 464 km.
- **Curva:** o `capKW` entra na curva de carga.
- **Regra 14:** revisada, com o ADR 0009 Aceito.

**O que não existe no código novo:**
- comentários;
- `CLLocationManager`, `MKLocalSearch`, `MKDirections` ou `NSLocation*`;
- `@unchecked Sendable` novo.

## Achados

| Severidade | Arquivo:linha | Achado | Próximo passo |
| --- | --- | --- | --- |
| crítica | canvas, Operação 11; `spdd/prompt/TCC-001-*` | O `spdd-sync` do `TCC-001` não foi feito, e o TCC-001 ainda diz que o alcance é fixo. Faltam `location` no status e o alcance que acompanha a carga. É uma operação do canvas ainda não entregue | `spdd-sync` do `TCC-001`, com o plano aprovado |
| importante | `FeatureCore/Navigation/Route.swift:5-17` | `Route.Kind.trip(Trip, cachedAt:)` em vez de `trip(VehicleID, TripID)`. O destino da pilha não herda o model da aba, e o rodapé offline do detalhe usa o `cachedAt` | `spdd-sync` |
| importante | `TaycanCompanionDomain/Chargers/PublicCharger.swift:3` | `ChargerID` ganhou `Identifiable` para o `.sheet(item:)` | `spdd-sync` |
| importante | `TaycanCompanionDesignSystem/Tokens/Size.swift:12` | Token `.chartHeight` (160) fora do canvas. A Structure não lista o DesignSystem | `spdd-sync` |
| importante | `Tests/FeatureCoreTests/NavigationTests.swift:51` | A ordem das abas é testada em `FeatureCoreTests` e não em `AppShellTests/AppSectionOrderTests`. Várias suítes mudaram de arquivo (`TripSummaryTests`, `ChargingCurveCapTests`, `MockBFFRangeTests`, `TripFixturesTests`, `HTTPTripRepositoryTests`, `HTTPChargerRepositoryTests`, `VehicleStatusLocationTests`) | `spdd-sync` |
| importante | `docs/evidence/TCC-003/qa.md` | Ficaram sem prova executada: AX5 e a barra sem "More", dobrável aberto e iPad, VoiceOver ouvido, Reduzir movimento, "Open in Maps", "Find a charger" e o toque no detalhe da viagem | Declarar no PR; ver no iPhone físico ou no iPad |
| importante | `FeatureMap/MapModel.swift` | Decisão implícita: sem `status.location`, a lista ordena por nome. Se a leitura do status falha, o `status` some sem aviso | Registrar no `spdd-sync` |
| importante | `TaycanCompanionDomain/Chargers/ReachabilityEstimate.swift` | Decisão implícita: `kilometers < total` descarta paradas além do destino | Registrar no `spdd-sync` |
| importante | `spdd/README.md` | A linha `TCC-003` ainda está como aprovado e sem PR | Fechamento |
| informativa | `qa.md` | A folha mostra a hora real do simulador em 24 h. O `verify.sh --full` estava pendente | Anexar ao PR |

## Desvio de intenção

- **Acréscimo não autorizado:**
  - `ChargerID: Identifiable`;
  - o token `.chartHeight`.
- **Omissão:**
  - o `spdd-sync` do `TCC-001`;
  - a prova visual de AX5, dobrável e iPad, VoiceOver, Reduzir movimento, "Open in Maps" e "Find a charger".
- **Divergência:**
  - o `Route` carrega a viagem;
  - os testes ficaram em outros arquivos.

## Decisões implícitas da IA

- Sem posição do carro, a lista ordena por nome.
- O `status` fica nulo, sem aviso, quando a leitura do carro falha.
- Uma parada além do destino nunca é sugerida.
- O `layout` vira lista só quando o mapa vem do cache.

## Fora do escopo

Cumprido. A fase não trouxe:
- Core Location;
- rota desenhada;
- mais de uma parada;
- preço;
- dependência nova;
- snapshot.

## Painel da mesma rodada (2026-11-30)

`review-panel` sobre `development..07df779`, dimensões `ui`, `code` e `security`: **Aprovado**, 0 bloqueadores.

| Achado | O que foi feito |
| --- | --- |
| Deveria, interface: filtro ativo sem sinal | Corrigido: `navigationSubtitle` com "Fast (DC)", `badge` e `accessibilityValue` no menu do filtro |
| Deveria, interface: lista e mapa lado a lado em tamanhos de acessibilidade | Corrigido: com `isAccessibilitySize`, a aba usa uma coluna e o botão "List" e "Map" |
| Deveria, interface: aviso do mapa num `HStack` fixo | Corrigido: `AdaptiveRow`, que empilha em AX |
| Deveria, spec: sincronia do `TCC-001` e da Structure do `TCC-003` | Plano aprovado pelo Rafael em 2026-11-30 e aplicado: o `Route` com a viagem, o `ChargerID` `Identifiable`, o token `.chartHeight`, os arquivos reais dos testes, as decisões implícitas (ordem por nome sem posição, `status` nulo com "Range unavailable", nenhuma parada além do destino, proteção de arquivo, uma coluna em AX) no `TCC-003`; a `location` no status, o alcance que acompanha a carga e os arquivos novos do cache no `TCC-001` |
| Detalhes corrigidos | Categorias do gráfico pela data (únicas); `floor` renomeado para `clampedPercent`; `isRefreshing` por `defer`; a releitura ao trocar de carro fica com o `.task(id:)` da tela, sem `Task` solta; folhas só em `.large` em AX; o rótulo que escondia os marcadores do VoiceOver saiu do `Map`; cache de viagens e do mapa com `.completeFileProtection` |
| Detalhes mantidos | `privacySensitive` na posição do carro (dado de exemplo); o `Picker` do filtro já é do estilo menu, e o `bin/audit` passa |
| Teste de interface | `LaunchTests` procurava uma aba "Home" do template; agora confere as cinco abas e passa |

## Re-revisão (2026-11-30)

- **Escopo:** `07df779..36226f3`, só o crítico e o delta.
- **Veredito:** **Ready to Merge** (0 críticos, 0 importantes).
- **Crítico, sincronia do `TCC-001`:** resolvido.
  - A `VehicleLocation` está em Entities.
  - A `location` e o alcance pela carga estão na Operação 6.
  - A `location` opcional e os arquivos novos do cache estão na Operação 7.
- **Sincronia do `TCC-003`:** os nomes do canvas batem com o código:
  - o `Route` com a viagem;
  - o `ChargerID` `Identifiable`;
  - o token `.chartHeight`;
  - os arquivos de teste;
  - as decisões implícitas.
- **Delta:** sem acréscimo, omissão ou divergência nova.
