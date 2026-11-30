# Changelog

Todas as mudanças relevantes do Taycan Companion Concept. O formato segue o [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/) e o projeto usa [versão semântica](https://semver.org/lang/pt-BR/): o `MARKETING_VERSION` do app (igual em todos os alvos) é a versão deste arquivo, e cada versão enviada à loja ganha a tag `vX.Y.Z`.

## [Unreleased]

A versão `1.0.0` sai desta seção quando o Rafael der o ok da tag `v1.0.0` na `main`.

### Added

- App criado pelo template do byescaleira-workspace.
- Aba Vehicle com a carga, o alcance, o estado e os detalhes do Taycan 4S e do Macan 4 Electric, troca de carro pelo menu do título e os estados de carregamento, leitura velha, offline e erro (`TCC-001`).
- API REST simulada dentro do app, com cache da última leitura e os modos de rede em Ajustes › Demo.
- Design system inspirado no Porsche Design System, com a Porsche Next opcional fora do git.
- Projeto gerado pelo XcodeGen e CI no GitHub Actions.
- Aba Charging: iniciar e parar a carga, tempo até o limite por uma curva de carga, programação da hora de saída e do limite, e a Live Activity da carga na tela bloqueada e na Dynamic Island, com o botão Stop (`TCC-002`).
- Simulação de carga no BFF, com o carregador de cada carro e a velocidade da demo em Ajustes › Demo.
- Aba Trips: as viagens dos últimos 30 dias com o consumo, o gráfico e o detalhe de cada viagem (`TCC-003`).
- Aba Map: carregadores de exemplo perto do carro no mapa e na lista, o tempo até 80% em cada um e o "Can I make it?" com a parada sugerida (`TCC-003`).
- A posição do carro no status, e o alcance que acompanha a carga simulada.
- Testes de snapshot de todas as telas, comparados no CI num iPhone de referência, testes de interface dos fluxos principais e a auditoria automática de acessibilidade (`TCC-004`).
- Ícone próprio da demo, o "What's New" da 1.0.0 com todas as áreas e as capturas no README.

### Changed

- O título das abas Vehicle, Charging e Trips fica em linha, para o menu de carro ser um botão acessível.
- Textos secundários e rodapés usam o token de contraste médio; os chips passam de 4,5:1; as linhas empilham o valor nos tamanhos de acessibilidade.

### Removed

- Loja e assinatura, iCloud e CloudKit, atualização obrigatória, site, ponte, admin, textos da App Store, o exemplo `Item` e o Mac e o visionOS (ADRs 0004 e 0006).
