# Equal Defense (`EqualDefense.lua`)

Grants both **Melee** and **Ranged** weapons both `Less Phys. Damage Taken` and `Less Elem. Damage Taken` mitigation in *Monster Hunter Wilds*.

## How It Works
- Hooks `app.cHunterStockDamage:calcDamageValue(System.Single)` and `app.cHunterStockDamage:calcAttrDamageValue(System.Single, app.HitDef.ATTR, app.cHunterDamageInfo)`.
- Temporarily overrides `app.WeaponUtil.isGunnerWeapon` / `app.WeaponUtil.isBladeWeapon` **only** during those damage calculations:
  - When a **Ranged** weapon takes physical damage, it uses the **Melee** physical mitigation formula.
  - When a **Melee** weapon takes elemental damage, it uses the **Ranged** elemental mitigation formula.
- Includes configurable fallback multipliers (`0.70` by default) in case a damage calculation bypasses `WeaponUtil`.

> **Note:** The in-game Defense Status UI label on the bottom-right still displays the weapon's default text (`Less Phys. Damage Taken` or `Less Elem. Damage Taken`), while actual combat damage calculations apply both mitigations.

## Installation
Copy `reframework/autorun/EqualDefense.lua` into your `MonsterHunterWilds/reframework/autorun/` directory.

## Configuration
Open the REFramework overlay (`Insert`) -> **Script Generated UI** -> **Equal Defense (Less Phys + Less Elem for All)**:
- **Enabled** — Master toggle
- **Ranged gets Less Phys. Damage Taken** — Enable Melee physical mitigation for Bow / LBG / HBG
- **Melee gets Less Elem. Damage Taken** — Enable Ranged elemental mitigation for Melee weapons
- **Player Only (ignore NPCs)** — Restricts the effect to the local player
- **Fallback Multipliers** — Adjustable `0.50`–`1.00` multipliers if native weapon checks are not invoked

Settings are saved automatically to `reframework/data/EqualDefense.json`.
