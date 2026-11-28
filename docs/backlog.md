# Backlog

O que falta, por prioridade. Itens concluídos saem daqui; o motivo das decisões fica em [adr/](adr/README.md).

## Antes de distribuir

- **[P1] Definir o produto.** Analisar a primeira feature real (`/byescaleira-workspace:spdd-analysis`, `TCC-001`), escrever o canvas e, com o ok dele, substituir o exemplo `Item`.
- **[P1] Ícone próprio.** Trocar `TaycanCompanionIcon.icon` pelo ícone do app e rodar `scripts/icons.sh`.
- **[P1] Links do Sobre.** Preencher `TaycanCompanionAppStoreID`, `TaycanCompanionSupportEmail`, `TaycanCompanionHelpURL`, `TaycanCompanionPrivacyURL`, `TaycanCompanionTermsURL` e `TaycanCompanionWebsiteURL` no `Info.plist`.
- **[P2] Container e App Group.** Criar `iCloud.taycancompanion` e conferir `group.com.byescaleira` no portal da Apple antes do primeiro build assinado.
