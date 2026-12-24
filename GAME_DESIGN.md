# Poke-Dungeon — Game Design Document (GDD)

> **Status:** v2.1 — Todos os 9 blocos definidos + **Seção 10 (Checklist Progressivo de Desenvolvimento)** adicionada. **Fase 0 concluída!** Próximo passo: **Fase 1 (Combate Básico & Alvo)**.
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
- **Câmera:** Fixa inclinada (2.5D, ângulo diagonal), apenas com **zoom**. *(Decisão provisória, a confirmar no desenho dos ambientes: a rotação horizontal com `RMB` continua implementada, desligada por `rotation_enabled`. Ver `docs/decisoes.md`, item 5.)*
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
  - **Câmera:** Fixa; apenas Zoom na roda do mouse. *(Rotação com `RMB` existe, mas está desligada por padrão; ver item 5 de `docs/decisoes.md`.)*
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
  - **População Estratificada (300–400 perfis persistentes):**
    - Banco de **300 a 400 bots** divididos em **faixas de nível** (iniciais, intermediários, avançados, endgame), garantindo que o jogador encontre "pessoas novas" e conteúdo ativo em qualquer estágio da jornada.
    - Cerca de **~100 bots "online" por ciclo** espalhados pelas diferentes faixas (com uma parcela visível andando pelo Hideout atual).
    - Cada bot possui nome, espécie, nível, papel (Tank/Healer/DPS), **2 profissões**, **inventário próprio**, **personalidade** (competitivo, tranquilo, reservado/sem papo, vendedor etc.) e **ritmo de jogo** (*casual*, *regular*, *tryhard*).
  - **Simulação em Ciclos & Economia Fechada:**
    - Ao concluir uma dungeon, cada bot ativo rola **atividades conforme seu ritmo** (tryhards fazem mais ações; casuais fazem menos): coletar materiais, completar dungeon e dropar loot, craftar, anunciar item no **Marketplace** ou comprar item de outro bot para craftar — evitando acúmulo infinito no mercado.
  - **Chat & IA Opcional (Futuro):**
    - Camada base offline via templates de personalidade + atividade recente, com opção futura de conectar **API de IA (LLM)** para conversas dinâmicas e únicas respeitando o perfil gamer de cada bot.
  - **Matchmaking / Duty Finder:** forma grupos automaticamente com bots compatíveis para qualquer dungeon ou raid.
- **Curva de Habilidade & Desafio nas Dungeons:**
  - Bots de nível de conta mais baixo (início do jogo) se comportam como jogadores novatos; bots de nível mais alto/endgame jogam de forma experiente.
  - **Regra de balanceamento:** os bots **não carregam o jogador sozinhos** — você precisa executar bem o seu papel (Tank/Healer/DPS) e as mecânicas da luta; o desafio continua exigente mesmo acompanhado de bots.
- **Co-op Híbrido (Futuro):**
  - Amigos reais podem entrar no seu Hideout e ocupar vagas na party junto com os bots (ex.: 2 amigos + 2 bots em uma dungeon de 4, ou party completa de amigos).

---

## 6. Direção de Arte 2.5D & Arquitetura no Godot 4 *(Definido)*

- **Pipeline Visual Híbrido (2.5D / HD-2D):**
  - **Sprites de Personagens/Pokémon:** sprites de **8 direções** (`PMDCollab/SpriteCollab`) renderizados em `Sprite3D` no Godot 4, trocando de direção dinamicamente conforme o ângulo relativo entre o Pokémon e a câmera (hoje fixa; a lógica de ângulo relativo continua valendo caso a câmera volte a girar ou gire em momentos scriptados).
  - **Cenários 3D Estilizados + Iluminação:** assets 3D gratuitos estilizados (ex.: *KayKit / Kenney / Quaternius*) combinados com `WorldEnvironment` (luz direcional, tochas `OmniLight3D`, sombras suaves, *Glow/Bloom*, névoa volumétrica/exponencial e *Depth of Field* sutil) + VFX 2D/3D híbridos para habilidades e telegráficos.
- **Arquitetura *Data-Driven* no Godot 4:**
  - Uso de **`Resource` customizados (`.tres`)** para separar completamente os dados da lógica de gameplay:
    - `data/species/` — espécies base + variantes **Shiny** (herdando e sobrescrevendo status, skills e Ultimate) e **Alpha**;
    - `data/skills/` — habilidades construídas sobre arquétipos reutilizáveis (Projétil, Cone, AoE, Cura, Buff, Dash, Ultimate);
    - `data/items/`, `data/dungeons/`, `data/quests/`, `data/bots/`.
  - Facilita aprendizado, escalabilidade, criação de conteúdo sem mexer no código e eventual migração para IP original.
- **Roadmap de Execução:** detalhado passo a passo na **[Seção 10 — Etapas do Desenvolvimento](#10-etapas-do-desenvolvimento-checklist-progressivo)** ao final deste documento (para avançar uma peça por vez, aprendendo Godot 4 sem pular etapas).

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

---

## 10. Etapas do Desenvolvimento (Checklist Progressivo)

> **Regra de Ouro:** Só avance para a próxima etapa quando a etapa atual estiver **rodando e gostosa de jogar** no Godot 4. Cada fase introduz poucos conceitos novos de cada vez para você dominar a engine sem ansiedade.

### Fase 0 — Fundação 2.5D (Protótipo 0: Parte 1) ✅ *Concluída*
- **Objetivo:** validar visual HD-2D, câmera giratória e movimentação básica.
- **O que você pratica no Godot:** Cenas (`.tscn`), Árvore de Nós, `CharacterBody3D`, `Sprite3D`, `Camera3D`, `WorldEnvironment`, Luzes (`OmniLight3D`) e `Signals`.
- [x] Criar estrutura do projeto Godot 4 (`project.godot`, inputs `WASD`, `Espaço`, `1–5`).
- [x] Baixar sprites do Charmander (`0004`) e Gengar (`0094`) do `PMDCollab/SpriteCollab`.
- [x] Implementar `PMDSprite3D` (loader de `AnimData.xml` + rotação automática em 8 direções).
- [x] Montar arena 2.5D com iluminação estilo *Octopath* (tochas, sombras, SSAO, bloom, névoa).
- [x] Implementar movimento `WASD` relativo à câmera, câmera giratória (`RMB` + zoom), Dash (`Espaço`) e Gengar estático de referência.

---

> **Estado real e passos numerados:** ver [`ROADMAP.md`](./ROADMAP.md). Os checkboxes abaixo são a visão de alto nível e podem ficar atrás do roadmap vivo.

### Fase 1 — Combate Básico & Alvo (Protótipo 0: Parte 2) 🎯 *Em andamento*
- **Objetivo:** fazer o Charmander bater, o Gengar tomar dano/Stagger e responder com golpes simples.
- **O que você pratica no Godot:** `Area3D` (hitboxes/hurtboxes), `Timer`, `ProgressBar` no HUD e `Signals` de vida/dano.
- [ ] **Sistema de HP e Dano:** componente reutilizável de `Health` (HP atual/máximo, dano, morte/reset).
- [ ] **Ataque Básico + 1ª Skill do Charmander (`1` e `2`):** hitbox corpo a corpo + projétil de fogo (Ember) mirando no cursor.
- [ ] **Barra de Stagger / Break:** acertar fraqueza elemental (Fogo/Fantasma ou regra de teste) enche a barra de Stagger do Gengar e ativa o estado de **Break** (atordoado + dano extra).
- [ ] **HUD de Combate:** barra de HP do Charmander + barra de HP e Stagger do Gengar no topo da tela.

---

### Fase 2 — Mecânicas de Boss estilo FFXIV (Protótipo 0: Parte 3)
- **Objetivo:** transformar a luta contra o Gengar em um encontro tático e dinâmico.
- **O que você pratica no Godot:** Máquinas de Estado simples (Idle → Cast → Execute → Recovery), `Decal` / `MeshInstance3D` para telegráficos no chão e tempo (*Timers*).
- [ ] **Barra de Cast do Boss:** mostrar o nome e o tempo do ataque que o Gengar está preparando.
- [ ] **3 Telegráficos Clássicos no Chão:**
  - [ ] **Círculo AoE** (sair de cima antes de explodir);
  - [ ] **Cone Frontal** (desviar pros lados/costas);
  - [ ] **Donut** (anel com o centro seguro — entrar perto do Gengar!).
- [ ] **Kit Completo do Charmander (`1–5`):** Ataque básico + 3 skills com cooldowns + 1 Ultimate única com feedback visual.
- [ ] **Condição de Vitória / Wipe:** derrotar o Gengar ou reiniciar na porta da arena se o HP zerar.

---

### Fase 3 — Arquitetura *Data-Driven* (`Resources`) & Múltiplos Pokémon
- **Objetivo:** parar de colocar números fixos no código e preparar o terreno para dezenas de Pokémon e skills.
- **O que você pratica no Godot:** `Resource` customizado (`.tres`), `class_name`, herança/composição de dados.
- [ ] Criar `PokemonSpeciesData` (`.tres`): nome, tipo elemental, papel (Tank/Healer/DPS), pasta de sprite, status base e referência às skills.
- [ ] Criar `SkillData` (`.tres`): arquétipo (Projétil, Cone, AoE, Cura, Buff), dano, elemento, cooldown, alcance e VFX.
- [ ] Suporte a variante **Shiny** (herdando da espécie base e sobrescrevendo status, sprites e kit de skills).
- [ ] Adicionar **2º e 3º Pokémon de teste** (ex.: 1 Tank e 1 Healer) trocáveis no projeto antes de entrar na arena.

---

### Fase 4 — Party de Bots (Trindade MMO) & Mobs Comuns
- **Objetivo:** deixar de jogar sozinho na arena e testar a Trindade **Tank / Healer / DPS**.
- **O que você pratica no Godot:** `NavigationAgent3D` (ou steering simples), IA por prioridades e Party List (`F1–F4`).
- [ ] **Inimigos Comuns:** 2–3 mobs simples com barra de HP, Stagger e tabela de *Aggro/Threat*.
- [ ] **Party List (`F1–F4`) no HUD:** visualizar HP/status dos aliados e selecionar aliado para cura/escudo.
- [ ] **IA dos Bots Aliados:**
  - [ ] Bot **Tank:** puxa aggro e vira inimigos para longe do grupo;
  - [ ] Bot **Healer:** cura o aliado com menor HP e aplica escudo;
  - [ ] Bot **DPS:** ataca o alvo e sai de telegráficos vermelhos no chão.

---

### Fase 5 — Dungeon Procedural Modular & Loop de Run
- **Objetivo:** sair da sala única e criar uma dungeon completa do início ao Boss Final.
- **O que você pratica no Godot:** Instanciação dinâmica de cenas (`PackedScene.instantiate()`), grafos simples e transições.
- [ ] Criar **peças modulares feitas à mão** (corredor, sala de combate, sala de tesouro, arena do Boss).
- [ ] Gerador modular com **caminho principal claro + 2–3 desvios curtos** (sem labirinto confuso) + minimapa simples.
- [ ] **Loop completo de Run:** entrar → limpar salas → Mini-Boss → Boss Final → tela de recompensa (XP, Ouro, Drops e chance de **Ovo Elemental**).
- [ ] **Captura Direta:** derrotar mobs comuns permite tentar capturá-los durante a run.

---

### Fase 6 — O Hideout Inicial, Roster & Progressão do Pokémon
- **Objetivo:** criar o primeiro Hub (Vila Inicial) para gerenciar seus Pokémon fora da dungeon.
- **O que você pratica no Godot:** Troca de cenas mantendo estado global (**Autoload / Singleton** `GameManager`), sistema de Save/Load (`JSON` ou `Resource`).
- [ ] **Cena do Hideout (Ato 1 — Vila Inicial):** iluminação aconchegante + Portal de Dungeon + NPCs estáticos iniciais.
- [ ] **Save / Load:** salvar coleção de Pokémon, nível, XP, inventário e progresso.
- [ ] **Incubadora de Ovos & Ascensão:** chocar Ovos Elementais (1ª evolução, chance de Alpha/Shiny) e usar cópias repetidas para subir Ascensão.
- [ ] **Evolução & Troca de Roster:** upar nível do Pokémon, evoluir (nível / pedra) e escolher qual Pokémon controlar antes da run.

---

### Fase 7 — Loot, Equipamentos, Gemas, Profissões & Missões
- **Objetivo:** dar profundidade de ARPG/MMO ao progresso entre uma dungeon e outra.
- **O que você pratica no Godot:** UI complexa (`GridContainer`, tooltips, drag/click), tabelas de loot ponderadas e estado de quests.
- [ ] **Inventário & 6 Slots de Equipamento:** Bandana, Relíquia/Orbe, Amuleto, 2 Talismãs, Held Item Especial, com raridades e sub-atributos.
- [ ] **Gemas, Reroll & Refino:** encaixar gemas, trocar 1 atributo (estilo Diablo 4) e melhorar itens sem quebrar.
- [ ] **Sistema de Profissões (máx. 2 por conta):** receitas, coleta de materiais nas dungeons e crafting.
- [ ] **Quadro de Missões:** MSQ inicial, Quests de Desbloqueio (azuis), Quests de Guilda/Caça (PXG) e Patentes.

---

### Fase 8 — Bots Vivos no Mundo, Housing & Expansão (Endgame / Co-op)
- **Objetivo:** dar vida de MMO ao Hideout e escalar conteúdo de endgame e multiplayer.
- **O que você pratica no Godot:** Simulação abstrata em ciclos, UI de Marketplace/Chat, multiplayer (`ENet` / `MultiplayerSynchronizer`).
- [ ] **Simulação de Bots no Hideout:** banco persistente de **300–400 perfis estratificados por faixa** (~100 "online" por ciclo), ritmos (*casual/regular/tryhard*), inventário próprio, **Marketplace** com compra/venda entre bots, presença visual no Hub e chat por personalidade (+ integração opcional com **API de IA** no futuro).
- [ ] **Dificuldades & Raids:** Tiers (Normal → Difícil → Savage com mecânicas extras) e Raids de 8 Pokémon.
- [ ] **Housing & Hubs Evolutivos:** casa decorável + novos Hubs dos Atos da MSQ + primeiras Campanhas Temáticas (filmes).
- [ ] **Co-op Híbrido (Futuro):** hospedar seu Hideout para amigos reais entrarem na party junto com os bots.
