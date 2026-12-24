# Decisões de arquitetura

Formato: `Decisão | Motivo | Alternativa descartada | Gatilho para revisitar`.

---

## 1. Dano negativo (Fase 1, implementado)

- **Decisão:** `take_damage` rejeita valor negativo com `push_warning` + `return` (não usa `abs()`).
- **Motivo:** `abs()` mascararia bug na fórmula de defesa; dano 0 continua válido (`< 0`, não `<= 0`).
- **Alternativa descartada:** `abs()`, ou aceitar negativo como cura.
- **Gatilho para revisitar:** quando existir sistema de cura (criar `heal()` separado, não reutilizar `take_damage`).

## 2. Onde mora a barra do boss (Fase 1, implementado)

- **Decisão:** barra de HP do boss é HUD de tela (topo central); barra sobre a cabeça fica para mobs (Fase 4). `Health` não conhece a barra, a barra ouve `changed`.
- **Motivo:** boss precisa ficar evidente (estilo Target Info do FFXIV); quem reage guarda a reação.
- **Alternativa descartada:** `Health` atualizando a UI diretamente.
- **Gatilho para revisitar:** ao existir mais de um boss ao mesmo tempo na tela.

## 3. Como a barra encontra o Health (Fase 1, implementado e testado)

- **Decisão:** `HealthBar` recebe o `Health` por referência exportada (`@export var health: Health`), não por `NodePath` em texto.
- **Motivo:** o editor mantém a ligação ao renomear/mover nós (testado); caminho em texto quebrava em silêncio.
- **Alternativa descartada:** `NodePath` com `"../../../GengarBoss/Health"` e Autoload de eventos.
- **Gatilho para revisitar:** boss que nasce depois do HUD (a referência na cena ainda não existe).

## 4. Papel, espécie e encontro (intenção para a Fase 3, ainda sem código)

- **Decisão:** cenas de papel (Player, Boss, Mob, Ally) recebem a espécie como `Resource`; o fator de vida do boss (×20, ×40) mora num dado de encontro.
- **Motivo:** capturar cria instância nova de `Ally` sem herdar nada do boss; o mesmo Pokémon tem vida diferente conforme a situação.
- **Alternativa descartada:** herança (`Boss extends Gengar`) e cena por espécie × papel.
- **Gatilho para revisitar:** ao criar `PokemonSpeciesData` e as definições de dungeon (Fase 3).

## 5. Câmera fixa, só com zoom (Fase 1, provisória, implementada)

- **Decisão:** manter 3D com câmera fixa (yaw 45°, pitch -35°, zoom inicial 16, máx. 20) e rotação do jogador desligada (`rotation_enabled = false` no `CameraRig`). Provisória: fecha de verdade ao desenhar os ambientes.
- **Motivo:** luz volumétrica e ataques 2D+3D pedem motor 3D; câmera fixa permite compor a atmosfera e tira a briga do mouse entre mirar e girar. Pitch -45° achatava os sprites (billboard em pé perde altura aparente por `cos(pitch)`).
- **Alternativa descartada:** 2D isométrico (migrar custa reescrever o mundo e perder luz/câmera/pacotes 3D) e câmera rotativa livre.
- **Gatilho para revisitar:** oclusão (pilar/parede escondendo boss ou telegraph), o moodboard apontar para câmera livre, ou surgir a ideia de giros scriptados por zona (`Area3D`, ex.: porta, escada em espiral).

## 6. Atraso do acerto do ataque básico (Fase 1, implementado e testado)

- **Decisão:** a hitbox liga `attack_hit_delay` (0,24 s, perto do HitFrame da animação) depois do aperto, via `await get_tree().create_timer(...)` em `_attack_1`; o cooldown é armado **antes** do `await`. Direção da mira fixada no aperto; a caixa é filha do Player e acompanha o corpo, então sair do alcance da caixa durante o atraso faz o golpe errar.
- **Motivo:** uma linha, sem estado extra; dano sincronizado com o golpe visual; dá risco e compromisso ao golpe sem sistema de cancelamento (a regra "alvo dentro da caixa" já vem da física do `Area3D`). Armar o cooldown depois do `await` deixava vários apertos passarem e reiniciava a animação.
- **Alternativa descartada:** relógio manual no `_physics_process`; ler o `HitFrame` do `AnimData.xml`; cancelar o golpe ao andar; travar a caixa no mundo (fica para AoE de chão do boss).
- **Gatilho para revisitar:** golpe interrompível (stagger, morte do Player), ou skill cujo atraso deva vir do dado da habilidade (Fase 3).
