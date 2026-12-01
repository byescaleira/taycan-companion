# 0002. Visual inspirado no Porsche Design System, sem os assets da Porsche

- **Estado:** Substituído em parte por [0012](0012-porsche-brand-materials-and-3d-model.md) (marca e visual; a regra da fonte Porsche Next continua)
- **Data:** 2026-11-28
- **Mudança:** [`TCC-001`](../../spdd/prompt/TCC-001-202611281410-[Feat]-foundation-vehicle-status.md)

## Contexto

O padrão dos apps do Rafael é o visual nativo com o magenta da marca byescaleira como `tint` e a Bricolage Grotesque na ênfase (constituição, regra 5; skill `byescaleira-sdd`, `design-tokens.md` §5 e §6.3.1). O Taycan Companion Concept existe para uma entrevista na Porsche Digital Barcelona, e o Rafael pediu, em 2026-11-28, um visual que converse com o [Porsche Design System](https://designsystem.porsche.com/v3/) (PDS): preto quase puro e branco, cinzas neutros, tipografia sóbria, sem cor de marca de terceiros.

A [licença do PDS](https://designsystem.porsche.com/v3/license) separa duas coisas. O código-fonte está sob Apache License 2.0. Os "Porsche Design System Assets" (a fonte Porsche Next, os ícones, o brasão e o logotipo) têm licença própria, que só permite o uso para desenvolver software "on behalf of Porsche" e proíbe modificar, redistribuir ou criar obras derivadas deles. Um repositório público de entrevista não é um projeto para a Porsche.

## Decisão

- **Siga a linguagem do PDS, com tokens próprios.** O `TaycanCompanionDesignSystem` ganha uma paleta neutra própria (fundo, superfície, texto primário e secundário, contraste baixo, médio e alto, e as cores de estado sucesso, atenção, erro e informação) para claro e escuro, escolhida para lembrar o PDS e passar no contraste WCAG AA, sem copiar valores do pacote do PDS. O `tint` é o primário neutro (quase preto no claro, quase branco no escuro), não o magenta.
- **Fonte do sistema por padrão.** A ênfase deixa de ser a Bricolage Grotesque: títulos, números do herói e botões usam a SF Pro com pesos e tamanhos do próprio app, sempre com Dynamic Type. A Bricolage e o `OFL.txt` saem do pacote.
- **Porsche Next só se existir localmente, fora do git.** O app procura a fonte em `Assets/Porsche/Fonts/` (pasta no `.gitignore`, nunca commitada, nunca baixada por script nem por agente); o XcodeGen inclui a pasta como recurso opcional e o `TaycanCompanionDesignSystem` registra a fonte se ela estiver no bundle. Sem a pasta, que é o caso do repositório e do CI, tudo cai para a SF Pro sem aviso nem warning.
- **Sem brasão, logotipo nem ícones da Porsche.** Ícones são SF Symbols; o nome do carro é texto ("Taycan 4S", "Macan 4 Electric"); o ícone do app é próprio, sem brasão nem silhueta de carro com marca.
- **Aviso em todo lugar público.** O README, a tela Sobre e o rodapé do app dizem "Unofficial concept made for a job interview, not affiliated with Porsche." Marcas citadas aparecem só pelo nome.
- **Continua valendo da regra 5:** nunca anéis nem progresso circular (bateria e carga são barras, pelo `ProgressBar`), toolbar sem `.fill`, herói com a informação principal, chips de estado, rodapés que explicam, Reduzir movimento, layout adaptativo.

## Consequências

- O app lê como um produto da família Porsche sem usar nada licenciado; o repositório pode ser público sem risco de redistribuir assets.
- Os tokens de cor e tipografia do template mudam no `TaycanCompanionDesignSystem` (paleta retrô e magenta saem; a `allow › literal-color` do `.byescaleira-sdd.json` continua restrita ao design system).
- O `ui-reviewer` revisa contra este ADR, não contra o magenta e a Bricolage; o `docs/design-system.md` é reescrito na fase 1.
- A constituição, regra 5, muda no mesmo commit que aceita este ADR.
- Quem tiver a licença da Porsche Next põe os arquivos na pasta local e regenera o projeto; isso nunca vira passo do CI.

## Alternativas consideradas

- **Visual padrão (magenta e Bricolage):** coerente com os outros apps do Rafael, mas não conversa com a vaga nem com a marca do carro mostrado.
- **Copiar os tokens do pacote `@porsche-design-system/styles`:** o código é Apache 2.0, mas copiar valores um a um aproxima o app de um clone e pede atribuição e acompanhamento de versão; tokens próprios inspirados bastam para a demo.
- **Usar a Porsche Next e o brasão no repositório:** proibido pela licença dos assets fora de projetos para a Porsche, e o repositório será público.
- **Baixar os assets num passo do CI:** continuaria sendo uso e redistribuição fora da licença, só que escondido.
