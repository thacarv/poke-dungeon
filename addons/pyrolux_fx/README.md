# Free Fireball VFX for Godot 4 (from PYROLUX)

Full version: https://gennai.itch.io/pyrolux-fire-explosion-vfx

A flying ball of fire for Godot 4.4+, in three sizes, with its own impact burst (flash, fireball,
sparks, a scorch mark) built into the node - nothing else from the pack is needed.
One node, `PyroluxFireball3D`. No textures and no particle files; the ball and its burst are
drawn by shaders already in the pack.

## Install

1. Unzip, then copy `project/addons/pyrolux_fx` into your project (or open the `project` folder in Godot).
2. Drag a scene from `addons/pyrolux_fx/presets/3d` into your 3D scene, or from code:
   `Pyrolux.spawn(self, "fireball", muzzle_position)`
3. Open `demo/lite_demo.tscn` to see all three sizes. 1 / 2 / 3: pick a size, Space: throw, H: help.

## Tested on

Godot 4.4.1 and 4.7.2: project import and loading every preset, no errors or warnings.

## What's inside

- `fireball_small`, `fireball`, `fireball_big`: the same `PyroluxFireball3D` node at three sizes.
- Each ball carries a flame-tongue and a smoke-and-spark trail while it flies, and plays its own
  impact burst (flash, fireball, sparks, a scorch mark) where it lands.
- Editable on the node: `ball_radius`, `speed`, `direction`, `travel_range`, `hit_mode` (TARGET /
  GROUND / RAYCAST / NONE), `impact_radius`, `impact_flames`, `impact_sparks`, `impact_scorch`,
  `scorch_time`, `tongues`, `tongue_length`, `trail_smoke`, `trail_sparks`, `trail_length`,
  `light_energy`, `light_range`.
- A small demo scene and an orange palette.

## What the Full version adds

PYROLUX adds a black oil-fire column, more fire shapes, explosions, smoke, lava, embers, jets,
meteors, a node that sets any mesh on fire, coloured and lobbed / rapid-fire fireball presets,
and 2D effects: 49 presets and a browser demo you can try first.
https://gennai.itch.io/pyrolux-fire-explosion-vfx

## Rating

If this is useful to you, a rating on its itch page helps other Godot users find it:
https://gennai.itch.io/free-fireball-vfx-godot-4

## License

See `LICENSE.txt`.
