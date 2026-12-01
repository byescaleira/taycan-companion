# 0010. Testes de snapshot com o swift-snapshot-testing num simulador fixo

- **Estado:** Aceito
- **Data:** 2026-11-30 (revisado no mesmo dia: gravação só no CI)
- **Mudança:** [`TCC-004`](../../spdd/prompt/TCC-004-202611301414-[Test]-quality-showcase.md)

## Contexto

A fase 4 fecha a 1.0 com testes de snapshot das telas, como pedem o roadmap e a vaga.

Uma imagem de referência só vale quando é comparada no mesmo ambiente em que foi gravada: mesmo modelo de aparelho, mesma versão de iOS e mesma escala.
- O CI roda no `macos-26`, com o Xcode 26.6 e o iOS 26.
- A máquina do Rafael tem o Xcode 27.2 e só os runtimes iOS 27.1 e 27.2.
- O iOS 26 e o iOS 27 desenham o vidro, as fontes e as barras de forma diferente, então uma referência gravada num quebra no outro.

A constituição pede uma ADR para toda dependência externa nova.

## Decisão

- **Biblioteca:** [`swift-snapshot-testing`](https://github.com/pointfreeco/swift-snapshot-testing) da Point-Free, a partir da 1.19, que já suporta o Swift Testing e anexa o diff ao resultado.
  - A versão fica fixada no `Package.resolved`.
  - Ela entra só no alvo de teste `TaycanCompanionSnapshotTests`, nunca no app nem nos outros alvos.
- **Aparelho de referência:** iPhone 17 Pro com o runtime iOS 26 que o Xcode do CI traz (26.5 em 2026-11-30, com o Xcode 26.6), na escala 3x do aparelho, com `precision` 0,99 e `perceptualPrecision` 0,98.
  - O CI escolhe esse aparelho pelo nome e pela versão, não "o primeiro iPhone".
  - **As referências são gravadas e comparadas só no CI.** A máquina do Rafael não ganha runtime nem simulador novo: lá a suíte compila e pula (revisão de 2026-11-30, a pedido dele, porque o simulador a mais pesa no processamento).
- **Fora do aparelho de referência, a suíte é pulada**, com o motivo no resultado.
  - No CI, a variável `TEST_RUNNER_TAYCANCOMPANION_SNAPSHOTS=required` faz a suíte falhar em vez de pular, para o CI nunca passar sem comparar.
- **Vidro desenhado chapado nos snapshots:** a captura de um teste de pacote (sem app hospedeiro) não desenha o Liquid Glass, e os botões e superfícies de vidro saem pretos. O design system lê o valor de ambiente `flatControls` (padrão `false`), e só a cena de snapshot o liga: o botão principal vira uma cápsula no token primário, e as superfícies, um fundo sólido. O vidro real fica coberto pelos testes de interface e pelas capturas da vitrine.
- **Prévia local:** com `TEST_RUNNER_TAYCANCOMPANION_SNAPSHOTS=preview`, a suíte desenha as imagens no simulador já ligado (o iPhone Duo) numa pasta temporária, sem comparar, para conferir uma tela antes de gravar pelo CI.
- **Gravar é sempre de propósito:** a `workflow_dispatch` do CI com `record_snapshots: true` sobe as referências como artefato, e `scripts/snapshot.sh --download <run-id>` as traz para o repositório. O commit que regrava diz qual tela mudou.

## Consequências

- **Positivas:**
  - toda mudança visual sem querer quebra o PR;
  - o diff aparece como anexo no `.xcresult`.
- **Negativas:**
  - o repositório ganha 43 PNGs, cerca de 9 MB;
  - o título e os botões da barra saem sem a vibrância do vidro no iOS 26.5, e o iPad fica fora dos snapshots (coberto pelas capturas reais do job de UI);
  - cada referência nova exige uma volta pelo CI, de 10 a 15 minutos.
- **Quando o runner trocar de Xcode** (26.x para outro, ou para o 27), as referências são regravadas no commit que troca o aparelho de referência. Isso também vale para o item "Xcode 27 no runner" do backlog.

## Alternativas consideradas

- **`ImageRenderer` e comparação própria, sem dependência.** O `ImageRenderer` não desenha `List`, `NavigationStack` e material como a tela real, e o diff, a tolerância e a gravação teriam de ser escritos à mão.
- **Runtime iOS 26 e simulador de referência na máquina do Rafael.** Era a primeira escolha: a iteração seria mais rápida. Saiu na revisão de 2026-11-30, porque o download e o simulador a mais pesam na máquina, e o Xcode 27 não oferece o iOS 26.5 para download.
- **Aparelho local (iOS 27) como referência e CI pulando a suíte.** Descartada porque o CI deixaria de proteger o PR.
