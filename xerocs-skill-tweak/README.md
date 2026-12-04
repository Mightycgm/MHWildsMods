# Xeroc's Skill Tweak (`XerocsSkillTweak.lua`)

Customize **Weapon** and **Armor** skill values in real time in *Monster Hunter Wilds* through a clean, categorized REFramework UI.

## Features
- **Full Skill Coverage (Weapon & Armor)** — Includes 42 pre-configured skills with authentic parameter names/units and dynamically discovers all remaining skills from `app.VariousDataManager` (`_SkillCommonData` / `_SkillData`) in game memory.
- **Categorized Layout** — Separates **Weapon Skills** (top) and **Armor Skills** (bottom), with quick view tabs (`Weapon Skills`, `Armor Skills`, `Active`, `Show Both`) and live search.
- **Authentic Parameters & Official Descriptions** — Displays meaningful parameter labels and units (e.g., `Shelling Dmg`, `Wyvern Fire CD`, `Atk Multiplier`, `Affinity`), resolves official in-game `_Explain` text via `via.gui.message`, and shows vanilla `Lv.1 -> Lv.Max` scaling on slider hover tooltips.
- **Scaled, Readable UI** — Adjustable font size (`14`–`32` px) with automatic DPI/UI scale compensation (supports `_CatLib.font` if installed, with graceful fallback).
- **Seamless Auto-Save** — Automatically saves enabled states, slider values, and UI preferences to `reframework/data/XerocsSkillTweak.json` immediately on toggles/resets/window close and debounced (0.5s) on slider adjustments.

## Installation
1. **[Download XerocsSkillTweak.zip](https://github.com/Mightycgm/MHWildsMods/raw/main/xerocs-skill-tweak/XerocsSkillTweak.zip)** (Fluffy Mod Manager ready).
2. **Fluffy Mod Manager:** Drag and drop `XerocsSkillTweak.zip` into Fluffy Mod Manager and enable it — **or Manual:** extract `reframework/autorun/XerocsSkillTweak.lua` into your `MonsterHunterWilds/reframework/autorun/` directory.
3. *(Optional)* Install `_CatLib` for enhanced CJK/Unicode font scaling and skill name lookup.

## Usage
1. Launch *Monster Hunter Wilds* and load into a character.
2. Open REFramework (`Insert`) -> **Script Generated UI** -> **Xeroc's Skill Tweak** -> **Open Tweaks Window**.
3. Switch between **Weapon Skills**, **Armor Skills**, **Active**, or **Show Both**, enable the skills you want to tweak, and adjust the sliders.
4. Use **Reset** on any skill card to restore its vanilla defaults, or uncheck it to revert to vanilla values in-game.

Settings are saved automatically to `reframework/data/XerocsSkillTweak.json`.
