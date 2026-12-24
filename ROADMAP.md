# Poke-Dungeon — Roadmap Vivo & Arquitetura

> **Status:** Ativo (Fase 1 em andamento) | **Prioridade:** Média | **Tipo:** Pessoal (fangame de estudo, aprendizado de Godot)

Checklist vivo consolidando entregas validadas e próximos passos em blocos pequenos e numerados. O desenho do jogo e a visão das 9 fases ficam em [`GAME_DESIGN.md`](./GAME_DESIGN.md) (seção 10); aqui fica o estado real e o detalhe do que vem a seguir.

Decisões de arquitetura: [`docs/decisoes.md`](./docs/decisoes.md) · Créditos e licenças: [`docs/creditos.md`](./docs/creditos.md)

> **Como a validação é feita neste projeto:** não há testes automatizados. Cada `✓` abaixo foi **rodado e conferido pelo usuário no Godot 4.8** (F5) e lido/registrado no código; o que não foi rodado está escrito como pendente.

---

## ✅ Já Concluído e Validado

- **✓ Bloco 0.1 — Fundação 2.5D (Fase 0 do GDD):**
  - Projeto Godot 4, inputs, sprites PMDCollab (`PMDSprite3D`), arena com iluminação, movimento WASD, Dash e Gengar estático. Marcado como concluído no GDD (seção 10); **não reverificado nesta sessão**.

- **✓ Bloco 1.1 — Componente `Health` (`scripts/health.gd`):**
  - Sinais `changed(current, maximum)` e `died`; `take_damage` rejeita negativo (sem `abs()`), guarda de "já morto", `died` emitido uma vez. ADR 1.
  - Verificado rodando: barra desce de 10 em 10 e `died` dispara uma vez (teste de mutação feito antes).

- **✓ Bloco 1.2 — Barra de HP do boss (`scripts/health_bar.gd`, `HUD/Control/BossBar` em `scenes/dungeon_arena.tscn`):**
  - HUD de tela, topo central; recebe o `Health` por referência exportada (mantém a ligação ao renomear o nó). ADR 2 e 3.
  - Verificado rodando: 2000/2000 inicial e descida com o ataque. **Não testado:** a barra chegando a 0 (ver Passo 1).

- **✓ Bloco 1.3 — Camadas de colisão 3D:**
  - 1 = mundo, 2 = jogador, 3 = inimigos. Player: Layer 2, Mask 1+3; Gengar: Layer 3, Mask 1+2; `AttackHitbox`: Layer 0, Mask 3.
  - Verificado rodando: Charmander esbarra no Gengar e pisa no chão.

- **✓ Bloco 1.4 — Ataque básico da tecla 1 (`scripts/hitbox.gd`, `scripts/player_controller.gd`):**
  - `Hitbox` (`Area3D`) liga/desliga por `activate(duration)`, lista de alvos já atingidos, sinal `hit(target)`. Cooldown de 1 s armado **antes** do `await`; acerto adiado por `attack_hit_delay` (0,24 s) para casar com o HitFrame da animação. ADR 6.
  - Verificado rodando: spam de cliques dá uma animação e 10 de dano por segundo; golpe só acerta se o alvo ainda estiver dentro da caixa quando ela liga.

- **✓ Bloco 1.5 — Efeito de impacto (`assets/BinbunVFX/`, `Player._on_attack_hit`):**
  - Clarão (`short_flash_06`, CC0) instanciado no ponto da caixa de ataque mais próximo do alvo (`Vector3.clamp`), girado com `atan2`. Créditos em `docs/creditos.md`.
  - Verificado rodando: clarão aparece na borda da caixa que encosta no Gengar.

- **✓ Bloco 1.6 — Câmera fixa só com zoom (`scripts/camera_rig.gd`, `CameraRig` na cena):**
  - Yaw 45°, pitch -35°, Start Zoom 16, Max Zoom 20; `rotation_enabled` desligado por padrão. Provisória. ADR 5; GDD atualizado.
  - Verificado rodando nos dois sentidos (desmarcado fica parada, marcado gira).

---

## 🎯 Próximos Passos (Um Bloco Pequeno por Vez)

### Fase 1 — Combate Básico & Alvo (restante)

- [ ] **Passo 1 — Morte do Gengar (`scripts/boss_dummy.gd`, `scripts/health.gd`, cena):**
  - Hoje, ao chegar a 0, o sinal `died` dispara só um `print`. Decidir o que acontece com a barra, o sprite e a `Hitbox`/colisão do boss (e se usa `queue_free` ou só desliga). Testar a barra chegando a 0 com 2000 de vida.
  - *Em aberto:* o comportamento definitivo (vitória/wipe) é da Fase 2; aqui basta um estado de "derrotado" coerente.
  - *Observação:* hoje o `boss_dummy.gd` ainda tem os prints `[TESTE]` (linhas 23 e 27).

- [ ] **Passo 2 — Ember, 1ª skill de projétil (tecla 2) (nova cena do projétil + `player_controller.gd`):**
  - Cena própria do projétil, com a `Hitbox` dentro dele (e não no Player), mirando no cursor. Visual vindo de `addons/pyrolux_fx` com `hit_mode = NONE`; o dano é da `Hitbox`.
  - *Em aberto / Riscos:* o pacote diz testado em 4.4.1 e 4.7.2, **não na 4.8**; `set_deferred("monitoring", ...)` pode ser necessário se o Debugger reclamar de mudar `monitoring` dentro de `_physics_process`.

- [ ] **Passo 2.1 — Generalizar cooldowns por skill (`player_controller.gd`):**
  - Hoje há `_dash_cd_timer` e `_attack_1_cd_timer`. Com o Ember vira a 3ª; trocar por um `Dictionary` nome → valor (regra do terceiro caso).

- [ ] **Passo 3 — Barra de Stagger / Break (`Health` ou componente próprio + HUD):**
  - Acertar fraqueza elemental enche a barra; ao encher, estado de Break (atordoado + dano extra). Ver GDD seção 1.
  - *Em aberto:* se o Stagger mora no `Health` ou num componente separado.

- [ ] **Passo 4 — HUD de combate (`scenes/dungeon_arena.tscn`, `health_bar.gd`):**
  - Barra de HP do Charmander + barra de Stagger do Gengar. `Health` do Player ainda **não foi testado**.

- [ ] **Passo 4.1 — Limpezas pequenas da Fase 1:**
  - Proteção quando a forma da caixa de ataque deixar de ser `BoxShape3D` (cast em `player_controller.gd:101`); remover os `[TESTE]` do `boss_dummy.gd`; investigar os 4 itens do Depurador; teste de vários cliques/mirar para o lado errado.

### Fases 2 a 8 — conforme o GDD (seção 10)

- [ ] **Passo 5 — Fase 2: mecânicas de boss estilo FFXIV** (barra de cast, telegráficos círculo/cone/donut, kit completo 1–5, vitória/wipe).
- [ ] **Passo 6 — Fase 3: arquitetura data-driven (`Resource`) e múltiplos Pokémon.** Ver ADR 4 (papel/espécie/encontro).
- [ ] **Passo 7 — Fase 4: party de bots e mobs comuns.**
- [ ] **Passo 8 — Fase 5: dungeon procedural modular e loop de run.**
- [ ] **Passo 9 — Fase 6: hideout, roster e progressão.**
- [ ] **Passo 10 — Fase 7: loot, equipamentos, gemas, profissões e missões.**
- [ ] **Passo 11 — Fase 8: bots vivos, housing e endgame/co-op.**

---

## 🚀 Melhorias Futuras (Industrialização & Escala)

- [ ] **Passo 12 — Anel no chão sob o boss mostrando o raio do corpo (estilo FFXIV):**
  - Raio lido da `CollisionShape3D` do boss (nunca número solto); disco achatado ou `Decal`. Pode servir também de marcador de alvo selecionado (clique/Tab do GDD). Depois do Passo 1.

- [ ] **Passo 13 — Compensar o achatamento dos sprites com câmera inclinada:**
  - `PMDSprite3D` usa `BILLBOARD_FIXED_Y`; a altura aparente cai por `cos(pitch)`. Opções: `Scale.y = 1/cos(pitch)` (não verificado se o Scale é respeitado com billboard; ajustar `ground_offset_y`) ou `BILLBOARD_ENABLED`.

- [ ] **Passo 14 — Decidir a câmera de vez ao desenhar os ambientes:**
  - Hoje é provisória (ADR 5). Gatilhos: oclusão por pilares/paredes, moodboard (o usuário já enviou 3 imagens), giros scriptados por zona `Area3D` (porta, escada em espiral).

- [ ] **Passo 15 — Docs de apoio:** `docs/padroes_3d.md` (direção × distância, `clamp` na caixa, `atan2`), e preencher os campos "(preencher)" dos sprites PMDCollab em `docs/creditos.md`.

---

## ⏸️ Passos Paralisados / Fora de Escopo

- **⏸️ Experimento de loop autônomo com Qwen3 4B (adiado em 23/12/2026):** ideia paralela, fora do jogo (servidor caseiro, 6 GB de VRAM, runtime ainda não definido). Retomar depois da Fase 1. Anotação na memória de projeto do Claude.
- **⏸️ Ver o vídeo de teste (`D:\Downloads\20261223-2008-49.8788537.mp4`):** o Claude não lê vídeo e não há ffmpeg/libs na máquina; o usuário adiou a instalação de uma lib de extração de quadros.
- **🚫 Migrar para 2D:** descartado em 23/12/2026; custo de reescrever o mundo e perder luz/câmera/pacotes 3D, e a dificuldade de raciocínio espacial seria a mesma.
- **🚫 Câmera rotativa livre:** descartada **provisoriamente** (ADR 5); a rotação continua implementada atrás de `rotation_enabled`.

---

## ⚙️ Realidade Técnica, Hardware & Notas

- **Engine:** Godot 4.8 (Forward+), GDScript. Windows 11. Arquivos do projeto podem ter fim de linha CRLF.
- **Modo de trabalho:** o usuário está aprendendo Godot na prática; o Claude explica e o usuário escreve trechos pequenos (prever → rodar → mexer → quebrar). Não há suíte de testes automatizados; a verificação é manual no editor.
- **Colisão:** *Layer = o que eu sou; Mask = o que eu enxergo/esbarro.* `body_entered` dispara de novo para quem já está dentro quando `monitoring` religa.
- **Licenças:** BinbunVFX (CC0), `pyrolux_fx` (MIT, manter `LICENSE.txt` e `CREDITS.txt`), sprites PMDCollab (termos a preencher). Fangame de estudo, sem fins comerciais.
- **Não testado até agora:** barra do boss a 0, `Health` do Player, `pyrolux_fx` na 4.8, os 4 itens do Depurador.
