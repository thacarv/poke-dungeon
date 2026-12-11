# Poke-Dungeon — Game Design Document (GDD)

> **Status:** v2.0 — Todos os 9 blocos definidos (Sistemas, Arquitetura, Lore, Quests & Campanhas)! Pronto para estudos no Godot 4 e início do **Protótipo 0**.
> **Proposta central:** Um **Action RPG / Dungeon Crawler Procedural 2.5D (HD-2D)** onde **você É o Pokémon** (controlando 1 Pokémon por vez), unindo **dungeons e raids táticas estilo FFXIV**, **grind de loot/drops/profissões estilo Tree of Savior & PXG**, **direção de arte híbrida 2.5D estilo Octopath Traveler**, e um **Hideout vivo povoado por Pokémon aventureiros (bots simulando jogadores reais)** — inicialmente Single-player com bots, projetado para Co-op futuro.
> **IP & Destino:** Fangame de Pokémon para estudo e aprendizado agora, com arquitetura *data-driven* para possibilitar conversão futura em IP original.

---

## 0. Inspirações & Pilares Definidos

| Referência | O que trazemos para o jogo |
| :--- | :--- |
| **FFXIV** | Dungeons, Raids e Alliance Raids com mecânicas telegráficas profundas, fases de Boss e cooperação em grupo. |
| **PXG (PokéXGames)** | Grind viciante, captura/recrutamento de Pokémon, **Shinies mais fortes e com habilidades diferentes**, e muitas missões para horas de conteúdo. |
| **Tree of Savior** | Estética charmosa, sensação de *grind* satisfatório e sistema rico de drops de monstros (equipamentos, materiais, gemas). |
| **Octopath Traveler** | Visual **2.5D (HD-2D)** com iluminação dramática, profundidade e cenários vivos. |
| **Diablo 3 / Warframe** | Estrutura de **Hideout/Hub central** (compra, venda, craft, gerenciamento) com entrada direta para dungeons procedurais modulares (com porta aberta para áreas abertas no futuro). |
| **Genshin Impact** | Sistema de **Ascensão por cópias repetidas** (evoluindo o potencial e desbloqueando melhorias do Pokémon). |
| **Pokémon Unite** | Skills compartilhadas entre espécies com variações visuais/parâmetros + **Ultimate única** por Pokémon + Dash de esquiva. |

### Decisões Base Já Fechadas
- **Engine:** **Godot 4** (GDScript).
- **Protagonista:** Você controla **apenas 1 Pokémon** por vez (sem treinador).
- **Câmera:** Fixa inclinada (2.5D), com **rotação livre apenas no eixo horizontal** (sem inclinação vertical) e **zoom**.
- **Direção de Arte:** **Estilo híbrido** — sprites 2D (pixel art ou outros estilos 2D) integrados a cenários 3D estilizados com iluminação rica e VFX 2D/3D para habilidades e efeitos.
- **Mundo Vivo (Bots):** Outros **Pokémon aventureiros** (bots) povoam o Hideout, possuem profissões, objetivos próprios, movimentam o Marketplace e podem formar party com o jogador.
- **Aquisição & Progressão Inicial:**
  - **Ovos Elementais (Gacha 100% gratuito):** drop bem raro em dungeons por elemento; chocam a **1ª evolução** com taxas variadas por raridade.
  - **Ascensão:** cópias repetidas do mesmo Pokémon fortalecem/ascendem o Pokémon (estilo Genshin).
  - **Shinies:** mais fortes e com kit/habilidades diferentes da versão normal (estilo PXG).

---

## 1. Combate & Mecânicas FFXIV *(Definido)*

- **Papéis de Grupo (Trindade MMO estilo FFXIV):**
  - **Todos causam dano**, mas cada papel tem sua agenda tática clara:
    - **Tank:** controla *Aggro/Threat*, posiciona o Boss (virando *cleaves* para longe do grupo), mitiga *Tankbusters* e usa *Crowd Control*.
    - **Healer:** gerencia HP do grupo, aplica escudos preventivos antes de ataques em área, faz *cleanse* de debuffs e contribui com DPS nas janelas livres.
    - **DPS (Melee / Ranged):** maximiza dano, executa mecânicas/adds, explora fraquezas elementais e gerencia cooldowns/burst.
- **Controles & Mira (Híbrido Action + Tab-Target):**
  - **Movimento:** `WASD`.
  - **Dash / Esquiva:** `Espaço` por padrão (todas as teclas remapeáveis).
  - **Habilidades:** `1–5` (Ataque Básico / Skills compartilhadas com variações visuais + **Ultimate única**; remapeável).
  - **Câmera:** Rotação horizontal com `RMB` segurado + Zoom na roda do mouse (sem inclinação vertical).
  - **Mira Híbrida:**
    - *Skillshots* e áreas no chão (AoE) seguem o **cursor do mouse**;
    - Habilidades de alvo único travam no **target selecionado** (clique no inimigo ou `Tab`);
    - Curas/escudos de alvo único (Healer) miram clicando no retrato na **Party List (`F1–F4`)**, estilo FFXIV.
- **Fraquezas Elementais & Barra de Stagger/Break (estilo Octopath):**
  - Presente tanto em **inimigos normais** quanto em **Bosses**.
  - Acertar fraquezas elementais causa dano aumentado e enche a **barra de Stagger**; ao quebrar, o inimigo sofre **Break** (interrupção de cast/atordoamento breve + janela de dano amplificado).
- **Mecânicas de Boss (estilo FFXIV — Complexas e Dinâmicas):**
  - **Vocabulário visual padronizado** de telegráficos para leitura imediata:
    - **AoEs geométricos** (círculos, cones, linhas, *donuts* com centro seguro);
    - **Stack Marker** (juntar o grupo no alvo para dividir dano);
    - **Spread Marker** (separar para não sobrepor explosões);
    - **Gaze / Olhar** (virar o Pokémon de costas para o Boss);
    - **Tankbuster & Cleaves** (dano pesado direcionado ao Tank, exigindo mitigação);
    - **Towers / Soaks** (pilares que alguém precisa pisar antes de explodir);
    - **Knockback** (empurrão com posicionamento seguro ou skill anti-knockback);
    - **Fases com Adds / DPS Check** (invocações/cristais e transições de fase).

---

## 2. Progressão de Pokémon *(Definido)*

- **Aquisição Dupla (Captura Direta + Ovos Elementais):**
  - **Captura Direta na Dungeon:** durante a run, você pode tentar capturar Pokémon derrotados (cada espécie com sua própria dificuldade/taxa, estilo PXG sem treinador).
  - **Ovos Elementais (Gacha 100% gratuito):** drop bem raro **ao final da dungeon** (recompensa de conclusão/Boss), dividido por elemento. Choca a **1ª evolução** com taxas variadas por raridade e pode gerar **qualquer Pokémon daquele elemento — incluindo Shinies e Alphas**.
- **Variantes Raras (Shinies & Alphas):**
  - **Shinies (estilo PXG + "5 estrelas" do Genshin):** podem aparecer tanto em encontros raros na dungeon quanto nos Ovos Elementais. São **mais fortes** e possuem **habilidades/kit próprios** diferentes da contraparte normal.
  - **Alphas:** variante rara com destaque visual/atributos diferenciados (disponível também nos Ovos).
- **Ascensão (estilo Genshin Impact):**
  - Cópias repetidas do mesmo Pokémon aumentam seu nível de Ascensão (fortalecendo status e desbloqueando melhorias/passivas).
  - **Ascensão de Shiny:** exige **outro Shiny da mesma espécie**, mantendo o status de conquista rara de endgame ("5 estrelas").
- **Nível Individual & Evolução:**
  - Cada Pokémon possui **seu próprio nível** (jornada completa de evolução desde a 1ª forma).
  - Múltiplas formas de evolução: **nível**, **pedras evolutivas** e **itens especiais** (conectados a drops de dungeon e profissões).
- **Troca de Pokémon no Hideout (Sistema de Roster / "Jobs"):**
  - No Hideout você escolhe livremente qual Pokémon da sua coleção vai controlar na próxima run; dentro da dungeon fica travado naquele Pokémon para respeitar a composição da party (Tank/Healer/DPS).

---

## 3. Loot, Equipamentos, Gemas & Profissões *(Definido)*

- **Slots de Equipamento no Pokémon (6 slots temáticos):**
  - **Bandana / Lenço** (HP / Defesa);
  - **Relíquia / Orbe** (equivalente à "arma": Ataque / Poder de Cura / Dano Elemental);
  - **Amuleto / Colar** (Cooldown / Crítico / Velocidade);
  - **2 Talismãs / Anéis** (afixos variados e resistências);
  - **1 Held Item Especial** (ex.: *Leftovers*, *Life Orb*, *Focus Sash* — passiva que molda a build).
- **Raridades, Conjuntos & Relíquias Especiais:**
  - **Raridades:** Comum (Branco) → Incomum (Verde) → Raro (Azul) → Épico (Roxo) → Lendário (Dourado), com mais sub-atributos aleatórios em raridades maiores.
  - **Itens de Conjunto (Tier Sets):** bônus progressivos (ex.: 2/4 peças), sem engessar todas as builds.
  - **Lendários / Únicos (estilo Path of Exile):** peças independentes com efeitos transformadores de build.
  - **Relíquias de Ascensão (estilo *Relic Weapons* do FFXIV):** armas/orbes especiais evoluídos através de longas jornadas de missões, materiais de dungeons e raids, ganhando poder e destaque visual a cada estágio.
- **Gemas, Reroll (Diablo 4) & Refino:**
  - **Gemas & Sockets:** equipamentos podem ter encaixes para Gemas (Ataque, Defesa, Crítico, Cooldown, Elemental), com fusão para subir o tier da gema.
  - **Troca de Atributos (estilo Diablo 4):** possibilidade de rolar/substituir um sub-atributo específico de um equipamento para otimizar a build.
  - **Melhoria / Refino (`+1` em diante):** **nunca quebra o item**, porém exige **itens e materiais raros** conforme o nível de melhoria sobe.
- **Profissões (Máximo 2 por conta — foco em economia real):**
  - Profissões planejadas: **Artesão/Ferreiro** (equipamentos/relíquias), **Joalheiro** (gemas e sockets), **Alquimista** (poções, itens de captura, catalisadores/pedras de evolução), **Cozinheiro** (comidas de buff pré-dungeon/raid) e **Encantador** (encantamentos e reroll de atributos).
  - O limite de **2 profissões por conta** cria interdependência real com o **Marketplace dos bots** (e com amigos no Co-op futuro).

---

## 4. Dungeons, Raids & Sistema de Missões *(Definido)*

- **Geração Procedural Modular, Temática e Legível:**
  - Cada dungeon possui **identidade temática forte** (ex.: uma *Torre* em escadaria circular onde cada andar muda de ambiente; uma *Biblioteca Gigante* onde estantes rearranjam o trajeto a cada run).
  - **Navegação limpa (estilo FFXIV):** salas, corredores e inimigos variam proceduralmente, mas com **fluxo objetivo** — caminho principal claro para quem quer *rushar* + **2 a 3 ramificações opcionais curtas** (salas de tesouro, eventos, encontros raros de Shiny/Alpha), evitando labirintos confusos.
  - **Arenas de Boss desenhadas à mão** para garantir leitura espacial perfeita das mecânicas.
- **Formatos, Dificuldades & Endgame (estilo FFXIV):**
  - **Dungeons Padrão (4 Pokémon):** 1 Tank, 1 Healer, 2 DPS (~10–15 min, Mini-Boss + Boss Final com chance de **Ovo Elemental**).
  - **Trials / Raids (8 Pokémon):** 2 Tanks, 2 Healers, 4 DPS — foco em lutas épicas de Boss.
  - **Alliance Raids (futuro):** múltiplos times cooperando em escala maior (estilo FFXIV).
  - **Tiers de Dificuldade (Normal → Difícil → Savage/Mítico):** tiers mais altos adicionam **mecânicas novas e mais rigorosas**, exigindo execução precisa, timing e equipamentos bem otimizados, em troca de melhores taxas de Ovos, Tier Sets e materiais raros.
- **Penalidade de Morte & Wipe (estilo FFXIV):**
  - Durante a luta, Healers podem ressuscitar aliados caídos (*Revive*).
  - Em caso de *Wipe* (party inteira derrotada), o grupo **volta para a porta da arena do Boss** para aprender a mecânica e tentar novamente sem perder o progresso da dungeon.
- **Sistema de Missões & Campanhas (estilo PXG + FFXIV):**
  - **Progressão de Guilda / História:** desbloqueia novos biomas, dungeons, raids e sistemas.
  - **Quests de Caça, Captura & Bestiário (PXG):** derrotar/capturar espécies, completar Bestiário, caçar Alphas/Shinies.
  - **Jornadas de Relíquia de Ascensão:** cadeias longas de missões para evoluir as Relíquias de Ascensão.
  - **Contratos / Tarefas Repetíveis:** geram ouro, materiais de profissão e reputação.
  - **Campanhas Específicas (Arcos/Filmes de Pokémon):** linhas de história fechadas inspiradas nos filmes clássicos (ex.: *Campanha do Ataque do Mewtwo*), com objetivos exclusivos, dungeons únicas e Bosses/Raids temáticos.

---

## 5. Hideout Vivo & Bots Simulados *(Definido)*

- **Hubs / Hideouts Evolutivos por Campanha + Housing:**
  - O Hub muda e se expande conforme o estágio da campanha (ex.: vila inicial, árvore gigante, caverna, grande cidade — estilo hubs por expansão do FFXIV).
  - **Estações essenciais:** Portal / Duty Finder (Dungeons, Raids e Campanhas), Incubadora / Altar de Ovos (Ovos Elementais e Ascensão), Marketplace, Estações de Profissão (Forja, Joalheria, Alquimia, Cozinha, Encantamento/Reroll), Quadro de Missões/Campanhas e Área do Roster.
  - **Housing (Casa Decorável):** o jogador possui sua própria casa que pode ser decorada livremente (móveis, troféus de Boss, itens cosméticos — integrando-se também a profissões e recompensas).
- **Simulação de Bots (Pokémon Aventureiros como "Jogadores Reais"):**
  - **Propósito central:** garantir que a experiência de MMO (grupos, raids, economia) esteja sempre viva e jogável mesmo em um projeto pessoal solo.
  - **Simulação abstrata + presença no Hub:** cada bot tem nome, espécie, nível de conta, papel (Tank/Healer/DPS), **2 profissões** e objetivos próprios. Eles evoluem, farmam, craftam, compram/vendem no **Marketplace** e interagem num **Chat de Cidade/Guilda** dinâmico.
  - **Matchmaking / Duty Finder:** forma grupos automaticamente com bots compatíveis para qualquer dungeon ou raid.
- **Curva de Habilidade & Desafio nas Dungeons:**
  - Bots de nível de conta mais baixo (início do jogo) se comportam como jogadores novatos; bots de nível mais alto/endgame jogam de forma experiente.
  - **Regra de balanceamento:** os bots **não carregam o jogador sozinhos** — você precisa executar bem o seu papel (Tank/Healer/DPS) e as mecânicas da luta; o desafio continua exigente mesmo acompanhado de bots.
- **Co-op Híbrido (Futuro):**
  - Amigos reais podem entrar no seu Hideout e ocupar vagas na party junto com os bots (ex.: 2 amigos + 2 bots em uma dungeon de 4, ou party completa de amigos).

---

## 6. Direção de Arte 2.5D & Arquitetura no Godot 4 *(Definido)*

- **Pipeline Visual Híbrido (2.5D / HD-2D):**
  - **Sprites de Personagens/Pokémon:** sprites de **8 direções** (`PMDCollab/SpriteCollab`) renderizados em `Sprite3D` no Godot 4, trocando de direção dinamicamente conforme o ângulo relativo entre o Pokémon e a câmera giratória horizontal.
  - **Cenários 3D Estilizados + Iluminação:** assets 3D gratuitos estilizados (ex.: *KayKit / Kenney / Quaternius*) combinados com `WorldEnvironment` (luz direcional, tochas `OmniLight3D`, sombras suaves, *Glow/Bloom*, névoa volumétrica/exponencial e *Depth of Field* sutil) + VFX 2D/3D híbridos para habilidades e telegráficos.
- **Arquitetura *Data-Driven* no Godot 4:**
  - Uso de **`Resource` customizados (`.tres`)** para separar completamente os dados da lógica de gameplay:
    - `data/species/` — espécies base + variantes **Shiny** (herdando e sobrescrevendo status, skills e Ultimate) e **Alpha**;
    - `data/skills/` — habilidades construídas sobre arquétipos reutilizáveis (Projétil, Cone, AoE, Cura, Buff, Dash, Ultimate);
    - `data/items/`, `data/dungeons/`, `data/quests/`, `data/bots/`.
  - Facilita aprendizado, escalabilidade, criação de conteúdo sem mexer no código e eventual migração para IP original.
- **Roadmap em Camadas (Começando pelo Protótipo 0):**
  - **Protótipo 0 (Vertical Slice inicial):**
    1. 1 sala de dungeon 2.5D com iluminação estilo *Octopath* (tochas, sombras, bloom);
    2. **Charmander** jogável com sprite 8 direções (`PMDCollab/SpriteCollab`) sincronizado à câmera giratória (`RMB` + zoom);
    3. Controles completos (`WASD`, Dash no `Espaço`, `1–5` com mira híbrida);
    4. **Gengar** como Mini-Boss de teste com barra de HP, **barra de Stagger/Break** e **2–3 mecânicas telegráficas estilo FFXIV** (círculo AoE, cone e *donut*).
  - **Camada 1:** Geração procedural modular de salas + 3 bots de party (Tank/Healer/DPS) + drops, captura e Ovo Elemental.
  - **Camada 2:** Hideout inicial + Incubadora + Equipamentos/Gemas/Reroll + Profissões + Missões iniciais.
  - **Camada 3:** Bots simulando economia/Marketplace/chat + Housing + Dificuldades (Difícil/Savage) + Raids (8 Pokémon) + Campanhas temáticas.
  - **Camada 4:** Co-op híbrido em rede (amigos + bots) e expansão de conteúdo/hubs.

---

## 7. Premissa do Mundo & História Principal (MSQ) *(Definido)*

- **Origem do Mundo:** Um mundo puramente Pokémon onde **humanos existiram há eras e foram extintos** por um mistério central da narrativa, deixando para trás **ruínas, cidades antigas e tecnologias** que os Pokémon herdaram e adaptaram.
- **Tom da Narrativa:** **Épico e dramático** (estilo *FFXIV* e *Mystery Dungeon: Explorers of Sky*), explorando o passado, presente e futuro conforme o jogador avança pelas masmorras.
- **O Conflito Central — A Caça às Placas de Arceus & A Colisão Dimensional:**
  - Há eras, o planeta estava colidindo com **outra dimensão onde os humanos são a espécie dominante** e desenvolveram máquinas para invadir outras dimensões por fome de poder.
  - Para barrar a colisão e estabilizar o mundo, **Arceus dividiu suas Placas Elementais** por várias regiões — mas o esforço o enfraqueceu e o mergulhou em **sono profundo**, deixando **Dialga, Palkia e Giratina** por conta própria.
  - Com a ausência de Arceus, **grupos/facções de Pokémon (movidos por ideologias distintas)** reivindicaram as Placas para si, enfraquecendo a barreira planetária.
  - Como consequência, as dimensões voltaram a se aproximar lentamente, gerando **fraturas no espaço-tempo**, **masmorras instáveis**, **zonas dimensionais** (trazendo ecos de outras linhas temporais) e a cristalização de energia elemental em **Ovos Elementais**.
- **Gancho do Protagonista:**
  - Você é um **Pokémon inicial** começando sua jornada na **Guilda dos Aventureiros** (cujo objetivo inicial é desbravar masmorras em busca de riquezas e poder).
  - A história abre com você acordando de um **sonho/visão apocalíptica**: tudo em chamas e **estruturas gigantes de outro mundo rasgando o céu e colidindo com a terra**.
- **Estrutura em Atos & Hubs Temáticos:**
  - A história principal (MSQ) progride em **Atos**, cada um em um ambiente e Hideout característico (não necessariamente evoluindo em tecnologia, mas refletindo o bioma/região): *Vila Inicial* → *Árvore Gigante (Floresta)* → *Caverna* → *Cidade* → *Ruínas Antigas*, etc.
  - Cada Ato gira em torno da recuperação de Placas de Arceus, do conflito com a facção local que a detém e de novas revelações sobre a extinção dos humanos e a colisão dimensional.

---

## 8. Estrutura de Quests, Sidequests & Narrativa *(Definido)*

- **Apresentação Narrativa Híbrida & Exploração de Segredos:**
  - **Diálogos com Retratos Expressivos** (aproveitando os retratos com emoções do `PMDCollab`, estilo *Mystery Dungeon / Octopath*);
  - **Cutscenes in-engine 2.5D** (sprites atuando no cenário 3D com câmera aproximada e iluminação dramática);
  - **Ecos do Passado & Segredos nas Dungeons:** terminais humanos antigos, murais, memórias cristalizadas e **elementos secretos escondidos** que recompensam a exploração curiosa e revelam peças da extinção humana e do universo.
- **Taxonomia de Quests (Claras por Ícone — estilo FFXIV + PXG):**
  - **MSQ (História Principal):** avança a caça às Placas de Arceus, os Atos e as revelações sobre passado/presente/futuro;
  - **Quests de Desbloqueio (estilo "Quests Azuis" do FFXIV):** liberam profissões, Housing, dungeons opcionais, Trials/Raids e Campanhas Temáticas;
  - **Quests de Guilda / PXG:** caça, captura, Bestiário, contratos repetíveis e progressão de **Patente da Guilda** (ex.: Bronze → Prata → Ouro → Platina → Mestre);
  - **Jornadas de Relíquia & Profissão:** arcos dedicados à evolução das Relíquias de Ascensão e maestria das 2 profissões;
  - **Quests Secretas / Enigmas (estilo PXG):** missões ocultas sem marcador óbvio, descobertas via exploração, pistas ou itens misteriosos.
- **Formato da História:** **História linear bem dirigida** (estilo FFXIV — mantém ritmo épico, coesão narrativa e escopo saudável).
- **Recompensas de Quests:** foco principal em **desbloqueios** (novos Hubs, Dungeons, Raids, sistemas) e **Patentes da Guilda**, além de Ovos Elementais em marcos importantes, Títulos, receitas raras e itens/troféus de Housing.

---

## 9. Campanhas dos Filmes & Elenco de NPCs *(Definido)*

- **Crônicas Dimensionais (Eventos dos Filmes de Pokémon como Conteúdos Únicos):**
  - Integradas naturalmente à lore das **fraturas no espaço-tempo**, cada filme pode virar uma campanha ou modo de jogo próprio, variando o formato de conteúdo:
    - ***O Contra-Ataque de Mewtwo*:** fortaleza/laboratório da dimensão humana atravessando a fenda → dungeon de clones → Raid do Mewtwo;
    - ***A Torre de Cristal (Entei & Unown)*:** **torre progressiva aleatória** (estilo *Embedded Tower* do PXG / *Deep Dungeon* do FFXIV), subindo andares cada vez mais difíceis em busca de itens raros;
    - ***O Mundo Distorcido (Giratina)*:** uma **região/área completamente nova** contendo múltiplas dungeons próprias;
    - ***Jirachi*:** **evento especial** temático;
    - Demais filmes seguindo a mesma filosofia de variedade de modos, raids e histórias.
- **Elenco de NPCs Marcantes (estilo *Scions* do FFXIV + *Mystery Dungeon*):**
  - Um grupo fixo e carismático de personagens recorrentes que acompanha o jogador na caça às Placas de Arceus, somado a NPCs próprios para cada estação e Hub dos diferentes Atos *(elenco específico a ser detalhado conforme cada Ato for desenvolvido)*.
- **Recompensas de Lendários & Endgame:**
  - **Equipamentos exclusivos** (Tier Sets de Raid/Lendários);
  - **TMs especiais** que permitem alterar/customizar habilidades de Pokémon específicos;
  - **Roupas e cosméticos** para os Pokémon;
  - **Móveis e troféus** para o Housing;
  - **Títulos** de prestígio;
  - **Mega Stones** (abrindo espaço para Mega Evoluções em endgame — detalhes a balancear futuramente).
