# 0005. Dados do carro por uma API REST simulada dentro do app

- **Estado:** Aceito
- **Data:** 2026-11-28
- **Mudança:** [`TCC-001`](../../spdd/prompt/TCC-001-202611281410-[Feat]-foundation-vehicle-status.md)

## Contexto

O Taycan Companion Concept não tem acesso a carro nem a API da Porsche, e não pode ter: não há contrato, conta nem chave. Ao mesmo tempo, a vaga pede rede REST e BFF, `async`/`await`, concorrência estrita e testes, e um app que lê dados de uma constante em memória não mostra nada disso. Quem avalia precisa também ver os estados de erro, lentidão e falta de rede sem desligar o Wi-Fi do Mac.

## Decisão

- **O domínio define o contrato.** O `TaycanCompanionDomain` declara as entidades do carro como `struct` `Sendable` e o protocolo `VehicleRepository` (`vehicles()` e `status(for:)`, `async throws`), sem saber de HTTP.
- **O `TaycanCompanionData` fala HTTP de verdade.** Um `HTTPVehicleRepository` usa `URLSession` com `async`/`await` contra um BFF REST versionado (`GET /api/v1/vehicles`, `GET /api/v1/vehicles/{id}/status`), decodifica DTOs `Codable` e os mapeia para o domínio; erros de transporte, de status HTTP e de decodificação viram casos de `TaycanCompanionError`. O último status bom de cada carro fica num `actor` de cache que grava JSON na Application Support do app.
- **O BFF roda dentro do app.** Um novo target `TaycanCompanionMock` traz um `URLProtocol` que responde a essas rotas com fixtures JSON empacotadas (Taycan 4S e Macan 4 Electric), latência simulada e falhas injetáveis (`normal`, `slow`, `offline`, `serverError`). O app registra esse protocolo na `URLSessionConfiguration` que entrega ao repositório; nenhum pedido sai do aparelho. A troca para um BFF real seria só outra `baseURL` e outra configuração.
- **Os modos de rede ficam à vista.** Ajustes ganha uma seção "Demo" com o modo de rede simulado, para mostrar na entrevista os estados de carregamento, erro e offline.
- **Os números de exemplo são ilustrativos.** As fixtures usam valores próximos aos publicados pela Porsche (capacidade da bateria, potência de carga, consumo WLTP), conferidos na fase e marcados como exemplo no README; o app nunca diz que são dados oficiais.

## Consequências

- O código de rede, o mapeamento, o cache e os erros são testados com Swift Testing contra o mesmo `URLProtocol`, sem servidor, de forma determinística.
- Quem roda o app vê latência e falhas reais pelo mesmo caminho do código de produção.
- O `TaycanCompanionMock` é dependência do app (não só dos testes), e por isso entra no produto `TaycanCompanionKit`; o `docs/architecture.md` ganha a linha dele.
- Sem dado da pessoa e sem rede de saída: o `PrivacyInfo.xcprivacy` declara só as APIs de motivo obrigatório usadas (`UserDefaults`, data de arquivo).

## Alternativas consideradas

- **Dados fixos em memória no domínio:** não mostra rede, `Codable`, cache nem erro.
- **Servidor Node ou Vapor local:** mostraria um BFF de verdade, mas exige processo rodando ao lado do app e não funciona no iPhone fora da rede do Mac.
- **API pública de terceiros para o carro:** não existe API pública de carro sem conta do dono; carregadores públicos são outro assunto (fase 3).
