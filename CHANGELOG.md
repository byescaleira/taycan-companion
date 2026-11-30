# Changelog

Todas as mudanças relevantes do Taycan Companion Concept. O formato segue o [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/) e o projeto usa [versão semântica](https://semver.org/lang/pt-BR/): o `MARKETING_VERSION` do app (igual em todos os alvos) é a versão deste arquivo, e cada versão enviada à loja ganha a tag `vX.Y.Z`.

## [Unreleased]

### Added

- App criado pelo template do byescaleira-workspace.
- Aba Vehicle com a carga, o alcance, o estado e os detalhes do Taycan 4S e do Macan 4 Electric, troca de carro pelo menu do título e os estados de carregamento, leitura velha, offline e erro (`TCC-001`).
- API REST simulada dentro do app, com cache da última leitura e os modos de rede em Ajustes › Demo.
- Design system inspirado no Porsche Design System, com a Porsche Next opcional fora do git.
- Projeto gerado pelo XcodeGen e CI no GitHub Actions.
- Aba Charging: iniciar e parar a carga, tempo até o limite por uma curva de carga, programação da hora de saída e do limite, e a Live Activity da carga na tela bloqueada e na Dynamic Island, com o botão Stop (`TCC-002`).
- Simulação de carga no BFF, com o carregador de cada carro e a velocidade da demo em Ajustes › Demo.

### Removed

- Loja e assinatura, iCloud e CloudKit, atualização obrigatória, site, ponte, admin, textos da App Store, o exemplo `Item` e o Mac e o visionOS (ADRs 0004 e 0006).
