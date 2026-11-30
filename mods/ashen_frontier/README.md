# Ashen Frontier — Expansion 01

Original, self-contained Luanti / Minetest Game mod. Built to preserve the original game and offline single-player worlds.

## Features
- Ashen Wastes and Ashen Highlands biomes on newly generated modern-mapgen terrain
- Emberstone ore below y=-24, basalt/ash building blocks, ancient ruins
- Craftable Ember Blade, Ember Lantern, Ancient Seal, Ashen Altar, and Warden Pickaxe
- Summonable Ashen Guardian, with an HP-persistent enemy, core loot, and melee AI
- Three-stage quest journal, available with `/frontier`

## Installation and safety
This mod lives in `mods/ashen_frontier` and depends on the existing `default` mod. No original gameplay source files are overwritten. Previously explored chunks are not regenerated; new biomes and ruins require unexplored terrain. Classic v6 mapgen does not support these biomes, but manual crafting and underground ore remain available.

## Gameplay
Enter `/frontier` to inspect goals. Mine Emberstone in stone below y=-24, craft an Ancient Seal and an Ashen Altar, right-click the altar to summon a guardian, then collect cores to craft the Warden Pickaxe.

## Validation
Lua mock registration and behavior tests are supplied separately. No claim of a full Luanti/Android runtime test is made.
