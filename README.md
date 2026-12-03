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

## 2. Hero's Skill Tweaks (`heros-skill-tweaks`)

### What is it?
**Hero's Skill Tweaks** is a REFramework Lua mod that lets you customize **Weapon** and **Armor** skill values in real time inside *Monster Hunter Wilds*. It combines pre-mapped skills (with authentic parameter names and units) with dynamic in-memory skill discovery so every skill in the game can be inspected and tweaked from a clean, categorized UI.

### Key Features
- **All Weapon & Armor Skills** — Pre-configured authentic parameters for major skills plus automatic discovery of all remaining skills from `app.VariousDataManager`.
- **Categorized & Clean UI** — Separate tabs for **Weapon Skills**, **Armor Skills**, **Active** skills, and **Show Both** (Weapon on top, Armor on bottom), complete with live search and a 3-column compact card layout.
- **Official Descriptions & Tooltips** — Fetches in-game skill descriptions (`_Explain`) and shows vanilla per-level progression (`Lv.1 -> Lv.Max`) when hovering over any slider.
- **Readable Font Scaling** — Built-in font size controls (`-` / `+`) with automatic UI scale compensation.
- **Seamless Auto-Save** — Automatically persists enabled skills, slider values, and UI preferences to `reframework/data/HerosSkillTweaks.json` without needing a manual save button.

### Requirements
- **Game:** Monster Hunter Wilds (PC / Steam)
- **Mod Loader:** [REFramework](https://github.com/praydog/REFramework-nightly/releases) (Nightly / MHWilds build)
- **Dependencies:** None (`_CatLib` optional for CJK/Unicode font scaling)

### Quick Installation
1. Download [`HerosSkillTweaks.lua`](./heros-skill-tweaks/reframework/autorun/HerosSkillTweaks.lua).
2. Place it into `<GameFolder>/reframework/autorun/HerosSkillTweaks.lua`.
3. Launch the game, load your save, and press `Insert` -> **Script Generated UI** -> **Hero's Skill Tweaks** -> **Open Tweaks Window**.

📁 Source & Details: [`heros-skill-tweaks/`](./heros-skill-tweaks)

---

## General Installation

All REFramework Lua mods in this repository follow the standard `reframework/autorun/` layout:
- Copy the `reframework/` folder from any mod directory directly into your `MonsterHunterWilds/` game folder (or install via **Fluffy Mod Manager**).
