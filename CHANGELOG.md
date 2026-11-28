# Changelog

Todas as mudanças relevantes do Taycan Companion Concept. O formato segue o [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/) e o projeto usa [versão semântica](https://semver.org/lang/pt-BR/): o `MARKETING_VERSION` do app (igual em todos os alvos) é a versão deste arquivo, e cada versão enviada à loja ganha a tag `vX.Y.Z`.

## [Unreleased]

### Added

- App criado pelo template do byescaleira-workspace.
- Aba Vehicle com a carga, o alcance, o estado e os detalhes do Taycan 4S e do Macan 4 Electric, troca de carro pelo menu do título e os estados de carregamento, leitura velha, offline e erro (`TCC-001`).
- API REST simulada dentro do app, com cache da última leitura e os modos de rede em Ajustes › Demo.
- Design system inspirado no Porsche Design System, com a Porsche Next opcional fora do git.
- Projeto gerado pelo XcodeGen e CI no GitHub Actions.

### Removed

- Loja e assinatura, iCloud e CloudKit, atualização obrigatória, site, ponte, admin, textos da App Store, o exemplo `Item` e o Mac e o visionOS (ADRs 0004 e 0006).
