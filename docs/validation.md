# Validação

Como verificar o Taycan Companion Concept, do automático ao que depende do simulador e do iPhone. O app não vai para a App Store nem para o TestFlight ([ADR 0004](adr/0004-trim-template-to-demo-scope.md)); a validação serve à demo e aos PRs de cada fase. As evidências de cada fase ficam em `docs/evidence/<ID>/`.

## Automático

Rode antes de cada commit; o GitHub Actions repete os mesmos passos em cada PR ([ADR 0003](adr/0003-github-actions-and-xcodegen-instead-of-xcode-cloud.md)).

```sh
scripts/format.sh
scripts/lint.sh
scripts/generate.sh
scripts/build.sh Debug ios
scripts/test.sh
scripts/audit.sh
```

- Zero warnings do compilador no app e nos testes do pacote, no Xcode do Mac e no do runner do GitHub.
- `scripts/test.sh` usa o simulador só pelo sim-monitor (`scripts/simulator.sh acquire`, `TAYCANCOMPANION_TEST_DESTINATION="platform=iOS Simulator,id=<udid>"`, `release`).
- `TaycanCompanionSnapshotTests` compara as telas com as referências em `__Snapshots__/` só no aparelho de referência do CI, o iPhone 17 Pro com o iOS 26.5 ([ADR 0010](adr/0010-snapshot-tests-on-a-pinned-simulator.md)). Fora dele, a suíte compila e pula. Para regravar, rode o workflow "CI" à mão com `record_snapshots` e traga as imagens com `scripts/snapshot.sh --download <run-id>`.
- `scripts/ui-test.sh` roda os fluxos de interface e a auditoria de acessibilidade (`performAccessibilityAudit`, com as exceções nomeadas em `AccessibilityAuditTests`). Localmente, use só o iPhone Duo já instalado: é lá que a auditoria de acessibilidade é o portão da fase. No CI, o job "UI tests (iOS)" roda os fluxos no iPhone 17 Pro, sem a auditoria (o iOS 26.5 do runner dá falso positivo de contraste), e gera as capturas da vitrine no iPad Pro 13", trazidas com `scripts/screenshots.sh <run-id>`.
- Nunca crie simulador nem baixe runtime na máquina do Rafael: o que precisa de outro aparelho roda no CI.
- `scripts/audit.sh` só roda quando o pacote tiver o target `TaycanCompanionAudit`.

## Roteiro manual da fase

Marque na build da fase e registre o resultado em `docs/evidence/<ID>/qa.md`.

### Aparelhos

- [ ] Simulador de iPhone e de iPad pelo sim-monitor.
- [ ] iPhone físico do Rafael, quando estiver disponível.

### Vehicle

- [ ] Taycan 4S e Macan 4 Electric: herói, chips, detalhes e pneus com os valores de exemplo.
- [ ] Trocar de carro pelo menu do título; o carro escolhido volta depois de fechar e abrir o app.
- [ ] Ajustes › Demo › Network em "Slow", "Offline" e "Server error": placeholder, offline com o cache, erro na tela com "Try Again", e o rodapé "Couldn't refresh. Showing the last reading." quando havia leitura.
- [ ] Localidade en-US (mi, °F, psi) e de-DE (km, °C, bar).

### Charging

- [ ] Taycan em casa: "Start charging", a carga andando, "Full in … · …", potência e energia; "Stop charging" volta a "Plugged in".
- [ ] Macan com "Unplugged": "Plug in to charge"; com "Fast charger": "Charges to 80% in 18 min".
- [ ] Folha "Schedule": hora de saída, limite, "Starts at … · Ready by …", o aviso "Can't reach …", salvar e "Remove schedule".
- [ ] Ajustes › Demo › "Speed" em "Fast": uma carga inteira em minutos.
- [ ] Live Activity na tela bloqueada e na Dynamic Island (compacta, mínima, expandida), "Stop" pela atividade, atividade atenuada sem atualização e encerrada no fim.
- [ ] Live Activities desligadas nos Ajustes do sistema: a carga começa e a aba mostra o aviso.

### Trips e Map

- [ ] Trips: "20.6 kWh/100 km", "448 km · 8 trips", o gráfico e as viagens; o detalhe na pilha no iPhone e ao lado no iPad e no dobrável aberto.
- [ ] Map: o carro e os carregadores no mapa; "List" troca para a lista e "Map" volta; o filtro "Fast (DC)" muda os dois.
- [ ] Folha do carregador: "80% in … here", "Open in Maps" abre o Mapas da Apple.
- [ ] "Can I make it?": Valencia "Reachable", Montserrat com o Macan "Tight", Madrid com a parada em Zaragoza.
- [ ] Ajustes › Demo › Network em "Offline": o Map abre na lista com o aviso.
- [ ] Vehicle: "Can I make it?" abre o Map na folha; Charging desconectada: "Find a charger".

### Interface

- [ ] iPhone retrato e paisagem, iPhone dobrável aberto e fechado, iPad em Split View e Slide Over.
- [ ] Tema claro e escuro e os 10 idiomas (textos longos em alemão e russo, sem corte).

### Acessibilidade

- [ ] VoiceOver: o herói é um elemento só ("Taycan 4S. Battery, 78 percent. Estimated range, …"); chips lidos pelo texto; ordem de leitura faz sentido.
- [ ] VoiceOver na Charging: "Taycan 4S. Charging, 78 percent. Limit 80 percent. Full in …, at …." e o botão de carga à parte.
- [ ] Dynamic Type até AX5, sem texto cortado nem sobreposto.
- [ ] Reduzir movimento: a barra de carga aparece já no valor; as animações Lottie ficam no pôster.
- [ ] Contraste aumentado e Diferenciar sem cor: o estado não depende só da cor (chips com símbolo e texto).

### Marca e licença

- [ ] `git ls-files | grep -i -E '\.(otf|ttf|woff2?)$|porsche.*\.(svg|png|pdf)$'` não lista nenhum arquivo de fonte, ícone ou brasão.
- [ ] O Sobre e o README trazem "Unofficial concept made for a job interview, not affiliated with Porsche."
