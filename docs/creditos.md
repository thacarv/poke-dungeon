# Créditos e licenças

Registro dos recursos de terceiros usados no projeto. Atualizar sempre que entrar algo novo
(pacote de efeito, sprite, som, fonte, plugin). Campos marcados com **(preencher)** ainda não foram
conferidos.

---

## Pacotes de efeitos visuais

### BinbunVFX (muzzle flashes)

- **Pasta no projeto:** `assets/BinbunVFX/`
- **Origem:** itch.io
- **Autor:** binbun3d (nome da conta no itch.io, conforme a URL; nome real não informado)
- **URL da página:** https://binbun3d.itch.io/muzzle-flash-vfx
- **Licença:** CC0. A página diz: "You're free to use this pack for personal, educational and commercial projects with no attribution required (CC0)."
- **Conferido em:** 23/12/2026, por captura da página enviada pelo usuário. O pacote **não traz** arquivo de licença junto, então este registro é a única prova local.
- **Obrigações:** nenhuma (crédito é opcional).
- **Uso previsto:** efeito de impacto do ataque básico (`short_flash_06`, variante branca).

### PYROLUX, Free Fireball VFX (pyrolux_fx)

- **Pasta no projeto:** `addons/pyrolux_fx/`
- **Origem:** itch.io, https://gennai.itch.io/free-fireball-vfx-godot-4 (versão completa: https://gennai.itch.io/pyrolux-fire-explosion-vfx)
- **Autor:** gennai (https://gennai.itch.io)
- **Licença:** MIT, texto em `addons/pyrolux_fx/LICENSE.txt` (Copyright (c) 2026 gennai).
- **Obrigações:** manter o aviso de copyright e o texto da licença junto de qualquer cópia do código. **Não apagar o `LICENSE.txt` nem o `CREDITS.txt` da pasta.**
- **Observação do autor:** testado em Godot 4.4.1 e 4.7.2 (este projeto usa 4.8, ainda não verificado pelo autor).
- **Uso previsto:** visual do projétil do Ember (tecla 2).

---

## Sprites de Pokémon

- **Pasta no projeto:** `assets/sprites/charmander/`, `assets/sprites/gengar/`
- **Origem:** formato PMDCollab / SpriteCollab (o script `scripts/pmd_sprite_3d.gd` lê o `AnimData.xml` desse padrão).
- **Autores dos sprites individuais:** (preencher, o SpriteCollab mantém a lista de créditos por Pokémon)
- **Termos de uso:** (preencher, conferir no repositório do SpriteCollab antes de qualquer distribuição)

---

## Engine e ferramentas

- **Godot Engine 4.8**, licença MIT: https://godotengine.org/license

---

## Aviso sobre o projeto

Fangame de estudo e aprendizado, sem distribuição (ver `GAME_DESIGN.md`). Pokémon e seus nomes,
personagens e marcas pertencem aos seus respectivos detentores. A arquitetura é *data-driven*
justamente para permitir uma futura conversão em IP original. Antes de qualquer publicação, revisar
este arquivo inteiro.
