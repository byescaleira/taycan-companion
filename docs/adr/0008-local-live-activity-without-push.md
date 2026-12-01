# 0008. Live Activity da carga atualizada só pelo app, numa extensão gerada pelo XcodeGen

- **Estado:** Aceito
- **Data:** 2026-11-29
- **Mudança:** [`TCC-002`](../../spdd/prompt/TCC-002-202611291632-[Feat]-charging-live-activity.md)

## Contexto

A fase 2 mostra a carga do carro na tela bloqueada e na Dynamic Island. Um app de verdade atualiza a Live Activity por push do APNs, mandado pelo servidor quando o carro informa a carga. O padrão do workspace (`platform-integrations.md`, aprendido no Fiscal) é `pushType: .token`, um servidor que guarda o token, chave Topic Specific por ambiente e um App ID com Push.

O Taycan Companion Concept não tem servidor. Os dados vêm de um BFF simulado dentro do app (ADR [0005](0005-simulated-bff-for-vehicle-data.md)), e o app nunca vai para a App Store nem para o TestFlight (ADR [0004](0004-trim-template-to-demo-scope.md)). O projeto é gerado pelo XcodeGen (ADR [0003](0003-github-actions-and-xcodegen-instead-of-xcode-cloud.md)) e ainda não tem extensão.

## Decisão

- **Só o app atualiza a atividade:**
  - pede com `pushType: nil`;
  - atualiza a cada leitura com o app aberto, com `staleDate` de 10 min;
  - encerra no fim, ao parar e na reconciliação da abertura.
- **Sem atualização em segundo plano:**
  - o tempo restante anda sozinho por `Text(timerInterval:)` e por uma barra por tempo do design system;
  - depois do `staleDate`, a atividade fica atenuada com "No update since …".
- **Sem push e sem servidor:** nenhum `aps-environment`, chave APNs, App ID com Push ou servidor.
- **O "Stop" da atividade é um `LiveActivityIntent`:**
  - ele roda no processo do app e chama o mesmo repositório por um registro de comandos;
  - a extensão compila o tipo, mas nunca executa o comando.
- **Extensão gerada pelo XcodeGen:**
  - o alvo `TaycanCompanionWidgets` (`app-extension`) entra no `project.yml`, embutido no app;
  - usa o produto leve `TaycanCompanionWidgetKit` (Domain e DesignSystem);
  - tem `SWIFT_DEFAULT_ACTOR_ISOLATION` `nonisolated`, `ENABLE_DEBUG_DYLIB` `NO` e um `Localizable.xcstrings` próprio nos 10 idiomas;
  - o app ganha `NSSupportsLiveActivities`.

## Consequências

- **O que a demo mostra:** ActivityKit, WidgetKit e App Intents, sem conta de desenvolvedor configurada nem servidor no ar.
- **O que ela perde:** com o app suspenso, o % na atividade fica parado até o app voltar. Só o tempo restante anda. Um app de verdade precisaria do push.
- **CI:** compila dois alvos, e o catálogo da extensão entra na auditoria. As chaves do domínio que a extensão mostra ficam nos dois catálogos.
- **Prova visual:** a tela bloqueada e a ilha pedem toque no simulador ou o iPhone do Rafael.

## Alternativas consideradas

- **Push por APNs com um servidor pequeno:** é o caminho real, e o Fiscal tem o padrão. Mas pede chave por ambiente, App ID com Push, servidor público e push testado no aparelho, para uma demo sem TestFlight. Fica para depois da 1.0, se o Rafael pedir.
- **Background App Refresh para atualizar a atividade:** o sistema decide quando roda, sem garantia de ritmo, e não substitui o push.
- **Sem Live Activity, só a aba:** perde a parte da fase que mais mostra a plataforma.
