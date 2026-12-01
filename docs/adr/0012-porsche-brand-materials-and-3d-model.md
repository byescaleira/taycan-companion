# 0012. Marca da Porsche, materiais em Metal e carro 3D no repositório

- **Estado:** Aceito
- **Data:** 2026-12-01
- **Mudança:** [`TCC-005`](../../spdd/prompt/TCC-005-202612011722-[Feat]-materials-light-brand.md)
- **Substitui:** [0002](0002-porsche-inspired-visual-without-porsche-assets.md) na parte da marca e do visual. A fonte Porsche Next continua fora do git, como no 0002.

## Contexto

Em 2026-12-01, depois da 1.0, o Rafael pediu um visual mais ousado. Nas palavras dele: "como você não usou nenhum imagem da porshe, logos, cores, efeitos em metal. seja mais criativo e inovador, abuse disso, faça coisas fora da caixa."

Ele escolheu pôr a marca no repositório público. Confirmou a escolha depois de saber da regra da Porsche:
- o brasão é marca registrada desde 1952 e só pode ser usado com consentimento expresso da Porsche AG ([trademarks e IPRs](https://www.porsche.com/uk/legal/trademarks-and-other-iprs/));
- o uso nominativo cobre a palavra "Porsche", não o brasão ([PCA, fair use](https://www.pca.org/sites/default/files/FairUseRulesPCNA.pdf)).

Para o carro em 3D, ele decidiu: "3d você tem que baixar na internet, não vamos criar o 3d aqui".

## Decisão

- **Brasão e logotipo no repositório:**
  - em vetor, no catálogo de assets do pacote;
  - mostrados na splash e no Sobre, sempre com o aviso "Unofficial concept made for a job interview, not affiliated with Porsche." na mesma tela e no README;
  - o arquivo vem do pacote de mídia oficial do newsroom da Porsche, baixado pelo Rafael, ou por um agente só com o ok dele para aquele arquivo;
  - o ícone do app continua próprio.
- **Carro 3D:**
  - um modelo do Taycan com licença CC BY, baixado do Sketchfab pelo Rafael (o site pede conta);
  - em USDZ, com até 15 MB;
  - mostrado com RealityKit no Vehicle, com o crédito ao autor no README e no Sobre.
- **Materiais em Metal:**
  - shaders `[[stitchable]]` no design system: alumínio escovado e titânio, com o reflexo guiado pela inclinação do aparelho;
  - uma barra de luz no lugar da barra de carga dos heróis;
  - uma cor de pintura por carro, que vem do BFF simulado.
- **Continuam fora do git:**
  - a fonte Porsche Next, cuja licença proíbe redistribuir; ela é carregada da pasta local, como no 0002;
  - as fotos oficiais, de uso editorial.
- **Continuam valendo:**
  - barras, nunca anéis;
  - Reduzir movimento e `MotionBudget` param tudo que repete;
  - nenhum texto sobre o shader;
  - os efeitos ficam escondidos do VoiceOver;
  - contraste AA provado em teste.

## Consequências

- **O app passa a parecer do carro.** A demo mostra Metal, CoreMotion e RealityKit.
- **Risco de marca, assumido pelo Rafael:**
  - um uso não autorizado do brasão num repositório público, ligado a uma entrevista na própria Porsche;
  - o modelo 3D reproduz o desenho industrial do Taycan.

  Se a Porsche pedir, os arquivos saem num commit. O aviso não oficial fica em todo lugar público.
- **Constituição:** as regras 5 e 14 mudam no mesmo commit que aceita este ADR.
- **Repositório:** cresce com o modelo (até 15 MB) e com as referências de snapshot regravadas.
- **Snapshots:** o shader e o RealityKit não são desenhados sem app hospedeiro (ADR 0010). Nos snapshots, o material fica chapado e o 3D sai. O visual real fica nas capturas da vitrine.

## Alternativas consideradas

- **Só a palavra Porsche, sem brasão.** É o uso nominativo e o mais seguro; foi recomendado, e o Rafael escolheu o brasão.
- **Brasão só local, fora do git**, como a fonte. Também foi recomendado; o Rafael escolheu o repositório.
- **Modelar o carro 3D aqui.** Descartado pelo Rafael.
- **Fotos oficiais no herói.** Ficam fora, porque são de uso editorial e não redistribuíveis.
