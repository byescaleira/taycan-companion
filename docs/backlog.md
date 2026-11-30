# Backlog

O que falta, por prioridade. Itens concluídos saem daqui; o motivo das decisões fica em [adr/](adr/README.md) e as fases em [roadmap.md](roadmap.md).

## Produto

- **[P1] Ícone próprio.** Trocar o `TaycanCompanionIcon.icon` do template por um ícone da demo (sem brasão nem silhueta com marca, ADR 0002) e rodar `scripts/icons.sh`.
- **[P2] Catalão.** Um 11.º idioma para Barcelona, fora do padrão de 10 (`defaults.md`); pede ADR.
- **[P3] Mac e visionOS.** Fora da 1.0 da demo (ADR 0006).

- **[P2] Aviso de fim de carga.** Notificação local quando a carga chega ao limite, com o pedido de permissão (fora da fase 2).
- **[P3] Push da Live Activity.** APNs com um servidor pequeno, se o Rafael pedir depois da 1.0 (ADR 0008).
- **[P2] Planejador com várias paradas.** O "Can I make it?" planeja uma parada só; viagens como Lisboa dizem "Needs more than one stop" (fora da fase 3).
- **[P3] Carregadores reais e localização.** API pública de carregadores e Core Location "quando em uso" ficaram fora pelo ADR 0009; voltam só com ADR novo.
- **[P3] Preço da energia e reserva de carregador.** Fora da fase 3, sem fonte de dado.

## Qualidade de código

- **[P2] Xcode 27 no runner do GitHub.** Quando o `macos-26` trouxer o Xcode 27, tirar o `#if compiler(>=6.4)` do `GuideSheet` e conferir que o CI compila com o SDK 27.
- **[P3] `YearMonth` e `TaycanCompanionCalendar`.** Sobraram do template sem uso no app; sair quando uma fase mexer no domínio.

## Verificação visual pendente

- **[P1] iPhone físico.** A fase 1 foi vista no simulador (iPhone Duo); falta instalar no iPhone do Rafael e conferir a seta do menu do título, que não apareceu no título grande do iPhone Duo.
- **[P1] Roteiros com toque.** Sem acesso de toque ao simulador na fase 1: placeholder com "Slow", troca pelo menu do título, tela de erro, Reduzir movimento, Sobre, VoiceOver ligado, iPad e paisagem (`docs/evidence/TCC-001/qa.md`).
