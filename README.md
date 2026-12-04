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
1. **[Download EqualDefense.zip](https://github.com/Mightycgm/MHWildsMods/raw/main/equal-defense/EqualDefense.zip)** *(one-click download, Fluffy Mod Manager ready)*.
2. **Fluffy Mod Manager:** Drag and drop `EqualDefense.zip` into Fluffy Mod Manager and toggle it ON — **or Manual:** extract the `reframework/` folder into `<GameFolder>/`.
3. Launch the game and press `Insert` -> **Script Generated UI** -> **Equal Defense (Less Phys + Less Elem for All)** to configure.

📁 Source & Details: [`equal-defense/`](./equal-defense)

---

## 2. Xeroc's Skill Tweak (`xerocs-skill-tweak`)

### What is it?
**Xeroc's Skill Tweak** is a REFramework Lua mod that lets you customize **Weapon** and **Armor** skill values in real time inside *Monster Hunter Wilds*. It combines pre-mapped skills (with authentic parameter names and units) with dynamic in-memory skill discovery so every skill in the game can be inspected and tweaked from a clean, categorized UI.

### Key Features
- **All Weapon & Armor Skills** — Pre-configured authentic parameters for major skills plus automatic discovery of all remaining skills from `app.VariousDataManager`.
- **Categorized & Clean UI** — Separate tabs for **Weapon Skills**, **Armor Skills**, **Active** skills, and **Show Both** (Weapon on top, Armor on bottom), complete with live search and a 3-column compact card layout.
- **Official Descriptions & Tooltips** — Fetches in-game skill descriptions (`_Explain`) and shows vanilla per-level progression (`Lv.1 -> Lv.Max`) when hovering over any slider.
- **Readable Font Scaling** — Built-in font size controls (`-` / `+`) with automatic UI scale compensation.
- **Seamless Auto-Save** — Automatically persists enabled skills, slider values, and UI preferences to `reframework/data/XerocsSkillTweak.json` without needing a manual save button.

### Requirements
- **Game:** Monster Hunter Wilds (PC / Steam)
- **Mod Loader:** [REFramework](https://github.com/praydog/REFramework-nightly/releases) (Nightly / MHWilds build)
- **Dependencies:** None (`_CatLib` optional for CJK/Unicode font scaling)

### Quick Installation
1. **[Download XerocsSkillTweak.zip](https://github.com/Mightycgm/MHWildsMods/raw/main/xerocs-skill-tweak/XerocsSkillTweak.zip)** *(one-click download, Fluffy Mod Manager ready)*.
2. **Fluffy Mod Manager:** Drag and drop `XerocsSkillTweak.zip` into Fluffy Mod Manager and toggle it ON — **or Manual:** extract the `reframework/` folder into `<GameFolder>/`.
3. Launch the game, load your save, and press `Insert` -> **Script Generated UI** -> **Xeroc's Skill Tweak** -> **Open Tweaks Window**.

📁 Source & Details: [`xerocs-skill-tweak/`](./xerocs-skill-tweak)

---

## 3. Bow Basic Coatings (`bow-basic-coatings`)

### What is it?
**Bow Basic Coatings** is a lightweight REFramework Lua mod that lets **every Bow** use all three basic coatings—**Close-range**, **Power**, and **Pierce**—while keeping **status coatings** (Sleep, Paralysis, Poison, Blast, Exhaust) exclusive to the bows that natively support them.

### Key Features
- **All Basic Coatings Unlocked** — Enables Close-range (`CLOSE`), Power (`STRONG`), and Pierce (`PENETRATE`) coatings on any bow regardless of its native coating list.
- **Preserves Status Coatings** — Does not alter Sleep, Paralysis, Poison, Blast, or Exhaust coatings, keeping weapon identity intact.
- **Player-Only & Non-Destructive** — Operates purely in runtime memory for the local player (`is_master_player`) without modifying save data or game files.
- **In-Game REFramework UI** — Individually toggle Close-range, Power, and Pierce coatings anytime from REFramework's Script Generated UI.
- **Persistent Configuration** — Automatically saves preferences to `reframework/data/BowBasicCoatings.json`.

### Requirements
- **Game:** Monster Hunter Wilds (PC / Steam)
- **Mod Loader:** [REFramework](https://github.com/praydog/REFramework-nightly/releases) (Nightly / MHWilds build)
- **Dependencies:** None

### Quick Installation
1. **[Download BowBasicCoatings.zip](https://github.com/Mightycgm/MHWildsMods/raw/main/bow-basic-coatings/BowBasicCoatings.zip)** *(one-click download, Fluffy Mod Manager ready)*.
2. **Fluffy Mod Manager:** Drag and drop `BowBasicCoatings.zip` into Fluffy Mod Manager and toggle it ON — **or Manual:** extract the `reframework/` folder into `<GameFolder>/`.
3. Launch the game and press `Insert` -> **Script Generated UI** -> **Bow Basic Coatings** to toggle each coating.

📁 Source & Details: [`bow-basic-coatings/`](./bow-basic-coatings)

---

## 4. Element Phial Stun (`element-phial-stun`)

### What is it?
**Element Phial Stun** is a REFramework Lua mod for **Charge Blade** that lets **Element Phials** inflict **Stun (KO)** and **Exhaust** damage like Impact Phials—without sacrificing elemental phial damage or tail-cutting (Severing) capability.

### Key Features
- **Dual Elemental + KO Phials** — Remaps Charge Blade shell colliders (`app.mcShellPlWp09`) to enable native KO calculation while enforcing `_UseStatusAttrPower` and `_StatusAttrRate` so full elemental damage is preserved alongside Stun and Exhaust.
- **Preserves Severing (Tail Cuts)** — Keeps weapon sword/axe slashes and Power Axe (Savage Axe) ticks as Slash (`_ActionType = 0`), allowing tail cuts while building KO on head hits.
- **Full Moveset Support & Per-Action Tuning** — Covers SAED, AED, Follow-up Discharge, ED1/ED2, Sword & Shield bursts, and Power Axe ticks with individual base Stun/Exhaust sliders and global multipliers (`1.2x` default KO multiplier).
- **In-Game REFramework UI** — Adjust Stun, Element, and Exhaust multipliers or toggle Power Axe stun in real time from REFramework's Script Generated UI.
- **Persistent Configuration** — Automatically saves settings to `reframework/data/ElementPhialStun.json`.

### Requirements
- **Game:** Monster Hunter Wilds (PC / Steam)
- **Mod Loader:** [REFramework](https://github.com/praydog/REFramework-nightly/releases) (Nightly / MHWilds build)
- **Dependencies:** None

### Quick Installation
1. **[Download ElementPhialStun.zip](https://github.com/Mightycgm/MHWildsMods/raw/main/element-phial-stun/ElementPhialStun.zip)** *(one-click download, Fluffy Mod Manager ready)*.
2. **Fluffy Mod Manager:** Drag and drop `ElementPhialStun.zip` into Fluffy Mod Manager and toggle it ON — **or Manual:** extract the `reframework/` folder into `<GameFolder>/`.
3. Launch the game and press `Insert` -> **Script Generated UI** -> **Element Phial Stun (Charge Blade)** to configure.

📁 Source & Details: [`element-phial-stun/`](./element-phial-stun)

---

## General Installation

All REFramework Lua mods in this repository support both **Fluffy Mod Manager** and manual installation:
- **Fluffy Mod Manager:** Click any mod's `.zip` download link above, then drag and drop the `.zip` directly into Fluffy Mod Manager (`modinfo.ini` + `reframework/autorun/` included).
- **Manual Installation:** Extract the `reframework/` folder from the `.zip` (or copy it from the mod directory) directly into your `MonsterHunterWilds/` game folder.
