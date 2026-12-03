# Element Phial Stun (`ElementPhialStun.lua`)

Enables **Element Phial** Charge Blades in *Monster Hunter Wilds* to inflict **Stun (KO)** and **Exhaust** damage like Impact Phials—while preserving **100% elemental phial damage** and **Severing (tail-cutting)** damage on weapon slashes.

## How It Works
- Hooks `app.mcShellPlWp09.onSetup` to remap element shell collider IDs (`_AttrColID`, `_OverChargedAttrColID`, `_ComboDischarge_AttrColID`, `_ComboDischarge_OC_AttrColID`) to grenade (impact) collider IDs and sets `_BinType` to `0`, enabling the engine's native KO pipeline.
- Hooks `app.mcShellColHit.evAttackPreProcess(app.HitInfo)` and `app.HunterCharacter.evHit_AttackPreProcess(app.HitInfo)` (restricted to the local master hunter when Charge Blade is equipped) to apply configurable `_StunDamage` and `_StaminaDamage` per attack type (SAED, AED, Follow-up, ED1/ED2, Sword/Shield Burst, and Power Axe ticks).
- **Preserves Elemental Damage** — Forces `_UseStatusAttrPower = true` and preserves/scales `_StatusAttrRate` on phial explosions so Element Phials deal both elemental and KO/Exhaust damage simultaneously.
- **Preserves Severing** — Never overrides `_ActionType`, keeping sword/axe slashes and Savage Axe ticks as Slash (`0`) so tail cuts continue to work normally.

## Installation
Copy `reframework/autorun/ElementPhialStun.lua` into your `MonsterHunterWilds/reframework/autorun/` directory (or install via **Fluffy Mod Manager**).

## Configuration
Open the REFramework overlay (`Insert`) -> **Script Generated UI** -> **Element Phial Stun (Charge Blade)**:
- **Enable Mod** — Master toggle (`true` by default)
- **Stun (KO) Multiplier** — Global KO multiplier (`1.20x` default)
- **Phial Element Multiplier** — Scales phial elemental damage (`1.00x` default)
- **Enable Exhaust (Stamina Damage)** & **Exhaust Multiplier** — Toggle and scale Exhaust buildup (`1.00x` default)
- **Enable Power Axe Mode Stun (Savage Axe)** — Toggle KO/Exhaust on Savage Axe ticks (`true` by default)
- **Action Base Stun Tuning (Per Phial)** — Fine-tune base Stun and Exhaust values for AED, Follow-up, ED1/ED2, Power Axe Saw Ticks, SAED, Sword & Shield Burst, and General Phials
- **Also scale Impact Phials with Multipliers** — Apply multipliers to Impact Phials too (`true` by default)

Settings are saved automatically to `reframework/data/ElementPhialStun.json`.
