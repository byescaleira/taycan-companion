# 0007. Uma captura `nonisolated(unsafe)` no `MockBFFProtocol`

- **Estado:** Proposto
- **Data:** 2026-11-28
- **Mudança:** [`TCC-001`](../../spdd/prompt/TCC-001-202611281410-[Feat]-foundation-vehicle-status.md)

## Contexto

O BFF simulado (ADR [0005](0005-simulated-bff-for-vehicle-data.md)) é uma subclasse de `URLProtocol`. No SDK do iOS 27, o `URLProtocolClient` é `Sendable`, mas o `URLProtocol` não é. Para responder depois da latência simulada, o `startLoading()` cria uma `Task` que precisa passar a própria instância ao `client`. O Swift 6 recusa essa captura ("passing closure as a 'sending' parameter risks causing data races"), e declarar a subclasse `@unchecked Sendable` não resolve: a análise de regiões continua tratando `self` como não `Sendable`. As normas do canvas `TCC-001` proíbem `nonisolated(unsafe)` e `@unchecked Sendable` sem ADR.

## Decisão

- Use uma única captura `nonisolated(unsafe) let owner = self` no `MockBFFProtocol.startLoading()`, e nenhuma outra exceção de concorrência no app.
- A `Task` só repassa a resposta ao `client` (que é `Sendable`) e confere o cancelamento antes de responder; o cenário de rede e o registro das instâncias do BFF ficam em tipos `Sendable` verificados, com `Mutex`.
- A classe não é marcada `Sendable` de nenhuma forma.

## Consequências

- O BFF simulado responde com latência e cancelamento de verdade, sem bloquear a fila do sistema de carregamento.
- O `code-reviewer` confere que nenhum outro `nonisolated(unsafe)`, `@unchecked Sendable` ou `@preconcurrency` entrou no diff, além do `@unchecked Sendable` que já existia no `LanguageSetting` do template.
- Se o Foundation marcar o `URLProtocol` como `Sendable`, a captura vira uma captura comum de `self`.

## Alternativas consideradas

- **`@unchecked Sendable` na subclasse:** foi a primeira tentativa; o compilador continua recusando a captura.
- **Bloquear o `startLoading()` com `Thread.sleep`:** sem exceção, mas trava a fila do sistema e ignora o cancelamento.
- **Trocar o `URLProtocol` por um protocolo `HTTPClient` próprio:** mudaria o ADR 0005 e esconderia a `URLSession`, que é o que a demo quer mostrar.
