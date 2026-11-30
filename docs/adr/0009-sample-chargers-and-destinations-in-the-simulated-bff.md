# 0009. Viagens, carregadores e destinos de exemplo no BFF simulado, com o MapKit só para o mapa

- **Estado:** Aceito
- **Data:** 2026-11-30
- **Mudança:** [`TCC-003`](../../spdd/prompt/TCC-003-202611301137-[Feat]-trips-chargers.md)

## Contexto

A fase 3 mostra:
- as viagens recentes com o consumo;
- os carregadores perto do carro num mapa;
- se o carro chega a um destino com a carga atual.

O roadmap deixou para a análise a escolha entre dados de exemplo e uma API pública de carregadores.

A regra 14 da constituição diz que nada sai do aparelho. O mapa do MapKit, porém, baixa os blocos da Apple. A regra fica imprecisa assim que existir um mapa no app.

Na análise do `TCC-003`, o Rafael escolheu:
- os dados de exemplo no BFF simulado;
- o mapa centrado no carro, sem Core Location.

## Decisão

- **Viagens, carregadores e destinos são fixtures do BFF simulado** (ADR [0005](0005-simulated-bff-for-vehicle-data.md)):
  - servidos por `GET /api/v1/vehicles/{id}/trips`, `GET /api/v1/chargers` e `GET /api/v1/destinations`;
  - nomes e posições de exemplo na região de Barcelona e nas estradas para Valência e Madri;
  - nenhum operador real;
  - as datas das viagens são relativas à hora da leitura.
- **O carro tem posição:** o `GET /api/v1/vehicles/{id}/status` ganha o campo opcional `location`, e o mapa centra nele.
- **O alcance acompanha a carga:** o BFF recalcula o `estimated_range_km` pela carga simulada, na proporção da fixture.
- **Sem Core Location:**
  - nenhum pedido de permissão de localização;
  - nenhuma chave `NSLocation*` no `Info.plist`.
- **O MapKit só desenha o mapa base.**
  - Nenhum dado do app vai junto: nem posição do carro, nem destino, nem busca.
  - Não usa `MKLocalSearch` nem `MKDirections`.
  - "Open in Maps" só abre o Mapas da Apple com a coordenada de um carregador de exemplo, por um gesto da pessoa.
- **A regra 14 da constituição passa a dizer:** "nenhum dado do app sai do aparelho; o mapa base vem da Apple pelo MapKit, sem nenhum dado do app".

## Consequências

- **Testes:** são determinísticos, inclusive o alcance até o destino e a parada sugerida.
- **Offline:** a demo funciona sem rede, com o mapa trocado pela lista.
- **O que não é real:**
  - os carregadores, as vagas e as distâncias por estrada são de exemplo;
  - a lista, a folha e o resultado dizem isso no rodapé.
- **Privacidade:** o `PrivacyInfo.xcprivacy` continua sem dado coletado.
- **Rede:** o MapKit faz pedidos à Apple pelo próprio sistema.

## Alternativas consideradas

- **[Open Charge Map](https://openchargemap.org/site/develop/api):**
  - dado real;
  - pede chave e manda a região consultada para um terceiro;
  - tem licença de atribuição (CC BY 4.0);
  - os testes deixam de ser determinísticos.
- **Core Location "quando em uso":** mostra os carregadores perto do telefone, mas coleta um dado da pessoa. Num companion de carro, a referência é o carro.
- **`MKLocalSearch` e `MKDirections`:** dão o endereço e a rota reais, mas mandam o texto e a rota para a Apple, dependem de rede e mudam com o trânsito.
