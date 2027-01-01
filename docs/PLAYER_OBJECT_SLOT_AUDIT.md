# Player Object Slot Audit (USA Co-op)

## Scope

This audit records the current enemy-object allocation relevant to adding a second player attack/effect object. It is an architectural constraint, not a claim that P2 combat has been implemented. New co-op gameplay work remains USA-only; other regional builds must continue to assemble after shared-source changes.

## Confirmed runtime slot roles

The enemy object arrays are parallel 32-entry arrays beginning at:

- `Enemy_Sprite = $0400`
- `Enemy_ScreenX = $0420`
- `Enemy_ID = $0440`
- `Enemy_Temp0 = $0460`

The main gameplay enemy update loop starts at X = `$0C` and processes down through slot `$00` (`prg7.asm:3881-3892`). Therefore slot `$0C` is part of the live enemy pool; it is not a spare player-object slot.

| Slot | Current role | Evidence |
|---|---|---|
| `$00-$0C` | Enemy/boss object pool | `UpdateEnemies` iterates `$0C..$00`; `RunEnemy` dispatches each active ID. |
| `$0D` | Player splash/death-particle effect | `HandlePlayerEffect` hardcodes X=`$0D`; death-particle setup also uses `$0D` (`prg0.asm:1089-1167`). |
| `$0E` | Player attack projectile / attack occupancy marker | `HandlePlayerAttack` hardcodes X=`$0E`; player attack spawn and water-attack checks test `Enemy_ID+$0E` (`prg0.asm:951-1087, 4572-4621`). |
| `$0F` | Main player render record | Main-player sprite/screen-position code writes `Enemy_Sprite+$0F` and `Enemy_ScreenX+$0F`. |

Additional constraints:

- `FindFreeEnemySlot` searches only slots `$0A..$00`; its special entry starts at `$08` (`prg7.asm:4406-4426`). This does not make `$0C` free: the update loop explicitly processes it.
- `ClearEnemies` clears `$0B..$00` (`prg7.asm:4353-4367`), while normal enemy updates include `$0C`. This asymmetry is another reason not to infer ownership from a clear loop alone.
- `ScrollEnemy_Clear` contains a special check for `$0E`, but both branches currently reach the same `ClearEnemy` call in USA/JPN (`prg7.asm:4339-4351`).
- Several player actions use `Enemy_ID+$0E` as a busy flag, so simply duplicating the projectile into another slot would not make attack eligibility or animation state player-local.
- Slot `$0D` is also a singleton. Reusing it for P2 would overwrite P1's splash/death effect.

## Decision

Do **not** allocate slot `$0C`, `$0D`, or `$0E` to P2. The current 16-slot object table has no verified spare slot for a second player object.

The next implementation design must choose and validate one of these approaches before code changes:

1. Add dedicated P2 object records in separately allocated RAM, then explicitly integrate their update, collision, screen projection, and OAM emission paths; or
2. Refactor player attack/effect state into player-context data and write a dedicated two-player renderer/update path that does not consume enemy slots.

Any proposed RAM allocation must be audited against reset/clear routines, banked call sites, and the full RAM reference inventory. Do not treat unused-looking enemy slots or isolated RAM gaps as safe capacity.

## Current implementation boundary

No P2 attack, splash, or death-particle object exists yet. The USA shared-frame-effect extraction is only groundwork; it does not provide a second object or second player simulation. Runtime behavior remains unverified in an emulator.
