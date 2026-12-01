# Backlog

O que falta, por prioridade. Itens concluídos saem daqui; o motivo das decisões fica em [adr/](adr/README.md) e as fases em [roadmap.md](roadmap.md).

## Produto

- **[P2] Catalão.** Um 11.º idioma para Barcelona, fora do padrão de 10 (`defaults.md`); pede ADR.
- **[P3] Mac e visionOS.** Fora da 1.0 da demo (ADR 0006).

- **[P2] Aviso de fim de carga.** Notificação local quando a carga chega ao limite, com o pedido de permissão (fora da fase 2).
- **[P3] Push da Live Activity.** APNs com um servidor pequeno, se o Rafael pedir depois da 1.0 (ADR 0008).
- **[P2] Planejador com várias paradas.** O "Can I make it?" planeja uma parada só; viagens como Lisboa dizem "Needs more than one stop" (fora da fase 3).
- **[P3] Carregadores reais e localização.** API pública de carregadores e Core Location "quando em uso" ficaram fora pelo ADR 0009; voltam só com ADR novo.
- **[P3] Preço da energia e reserva de carregador.** Fora da fase 3, sem fonte de dado.

## Qualidade de código

- **[P3] Snapshots da Live Activity e do mapa.** A extensão não está no pacote e o MapKit não é determinístico; os dois ficam com as capturas e os testes de interface (`TCC-004`).

- **[P2] Xcode 27 no runner do GitHub.** Quando o `macos-26` trouxer o Xcode 27:
  - tirar o `#if compiler(>=6.4)` do `GuideSheet` e conferir que o CI compila com o SDK 27;
  - devolver a `AccessibilityAuditTests` ao job de UI (hoje o iOS 26.5 dá falso positivo de contraste);
  - regravar os snapshots no novo aparelho de referência (ADR 0010).
- **[P3] `YearMonth` e `TaycanCompanionCalendar`.** Sobraram do template sem uso no app; sair quando uma fase mexer no domínio.

## Verificação visual pendente

- **[P1] iPhone físico.** As fases foram vistas no simulador (iPhone Duo); falta instalar no iPhone do Rafael. O menu do título, que não aparecia no título grande, virou título em linha na fase 4.
- **[P2] Roteiros que só o aparelho mostra.** VoiceOver ouvido, Reduzir movimento, o iPhone Duo aberto e meio aberto, a paisagem do iPad e "Open in Maps" ficaram sem prova executada na fase 4 (`docs/evidence/TCC-004/qa.md`).
