# Bow Basic Coatings (`BowBasicCoatings.lua`)

Enables all **basic coatings** (**Close-range**, **Power**, and **Pierce**) on every Bow in *Monster Hunter Wilds*, while leaving **status coatings** (Sleep, Paralysis, Poison, Blast, Exhaust) untouched on the bows that natively support them.

## How It Works
- Resolves `app.Wp11Def.BOTTLE_TYPE` dynamically (`CLOSE`, `STRONG`, `PENETRATE`).
- Hooks `app.WeaponUtil.getBowBottleInfo`, `app.cHunterWp11Handling.onSetupBottleInfo`, and `app.cHunterWp11Handling.checkEnableSetBottle` to enable `CanLoading` for the selected basic coatings.
- Restricts runtime changes to the local master player (`is_master_player`) and refreshes the active `cHunterWp11Handling` bottle pouch/order.
- Leaves status coatings (`PARALYSE`, `POISON`, `SLEEP`, `BLAST`, `STAMINA`) completely untouched.

## Installation
Copy `reframework/autorun/BowBasicCoatings.lua` into your `MonsterHunterWilds/reframework/autorun/` directory.

## Configuration
Open the REFramework overlay (`Insert`) -> **Script Generated UI** -> **Bow Basic Coatings (ธนูใช้ Coating พื้นฐานทั้งหมด)**:
- **Close-range Coating (接撃ビン - ใกล้ชิด)** — Enable Close-range Coating on all bows
- **Power Coating (強撃ビン - พลังโจมตี)** — Enable Power Coating on all bows
- **Pierce Coating (貫通ビン - ทะลวง)** — Enable Pierce Coating on all bows

Settings are saved automatically to `reframework/data/BowBasicCoatings.json`.
