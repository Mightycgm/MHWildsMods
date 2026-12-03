# Xeroc's Monster Hunter Wilds Mods

A collection of lightweight **REFramework** Lua mods and quality-of-life tweaks for **Monster Hunter Wilds**.

---

## 1. Equal Defense (`equal-defense`)

### What is it?
**Equal Defense** is a lightweight REFramework Lua mod that equalizes weapon-type damage mitigation between **Melee** and **Ranged** weapons. Normally in *Monster Hunter Wilds*, Melee weapons receive `Less Phys. Damage Taken` (~30% physical damage reduction) while Ranged weapons (Bow, Light Bowgun, Heavy Bowgun) receive `Less Elem. Damage Taken` instead—causing Ranged users to take noticeably heavier physical hits. Equal Defense grants **both** physical and elemental mitigation to **both** weapon categories.

### Key Features
- **Ranged Physical Mitigation** — Grants Ranged weapons (Bow, LBG, HBG) the Melee `Less Phys. Damage Taken` reduction during physical damage calculation.
- **Melee Elemental Mitigation** — Grants Melee weapons the Ranged `Less Elem. Damage Taken` reduction during elemental damage calculation.
- **Scoped Native Hook + Fallback** — Hooks `app.cHunterStockDamage` (`calcDamageValue` / `calcAttrDamageValue`) and scopes `app.WeaponUtil` checks so the game's own native formulas are used, with configurable fallback multipliers (`0.70` default) if needed.
- **In-Game REFramework UI** — Toggle each mitigation independently, switch Player-Only mode, and view live hit counters (`Native` vs `Fallback`) directly in REFramework's Script Generated UI.
- **Persistent Configuration** — Automatically saves settings to `reframework/data/EqualDefense.json`.

### Requirements
- **Game:** Monster Hunter Wilds (PC / Steam)
- **Mod Loader:** [REFramework](https://github.com/praydog/REFramework-nightly/releases) (Nightly / MHWilds build)
- **Dependencies:** None

### Quick Installation
1. Download [`EqualDefense.lua`](./equal-defense/reframework/autorun/EqualDefense.lua).
2. Place it into `<GameFolder>/reframework/autorun/EqualDefense.lua`.
3. Launch the game and press `Insert` -> **Script Generated UI** -> **Equal Defense (Less Phys + Less Elem for All)** to configure.

📁 Source & Details: [`equal-defense/`](./equal-defense)

---

## General Installation

All REFramework Lua mods in this repository follow the standard `reframework/autorun/` layout:
- Copy the `reframework/` folder from any mod directory directly into your `MonsterHunterWilds/` game folder (or install via **Fluffy Mod Manager**).
