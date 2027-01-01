# USA co-op storage target decision

Status: architecture decision record; no ROM header, mapper register, or gameplay code changed.

## Finding

The stock USA image uses the existing iNES header and targets the original TLROM-03 cartridge. The board audit recorded in `INTERNAL_RAM_LIVENESS_AUDIT.md` identifies that retail board as having no cartridge WRAM. The 2 KiB CPU internal RAM is already owned by the original game, DMA/OAM, VRAM queue, sound, enemies, camera, HUD, and player systems. The only apparent 13-byte gap is not approved for allocation and is far too small for a faithful second player.

The current `header.bin` is a legacy iNES header (16 bytes), not a NES 2.0 header. The build includes it verbatim for USA/EUR. The Japanese build uses a separate header. This means cartridge-RAM support cannot be inferred from a source symbol or from the existence of the CPU address range $6000-$7FFF: the original physical board does not provide that RAM.

## Viable storage targets

### A. Retail-board-compatible ROM

Keep the existing USA header and TLROM-03 hardware contract.

- Do not use $6000-$7FFF as persistent storage.
- Do not claim the 13-byte $05E3-$05EF gap is free until the FCEUX write log and all remaining alias/lifetime checks prove it.
- A reduced P2 engine would have to fit in proven internal RAM through a rigorously bounded overlay, or be implemented with another compatible hardware strategy.
- This is the strictest compatibility target and currently has no proven storage allocation for a complete P2 context.

### B. Emulator / expanded-board co-op ROM

Create a separate USA co-op output that explicitly declares volatile PRG RAM in a NES 2.0 header and enables MMC3 PRG-RAM through its protection/enable register before use.

- Reserve a documented 8 KiB block at CPU $6000-$7FFF for P2 state and future co-op data.
- Keep the original USA ROM/header as the retail-compatible one-player output.
- Keep EUR and JPN builds on their existing headers and behavior.
- Do not silently change the original USA output to depend on RAM absent from TLROM-03.
- Verify the actual NES 2.0 header fields, MMC3 RAM enable/write-protect sequence, reset initialization, and behavior in at least two emulators before treating the expanded output as valid.
- This output is not suitable for an unmodified TLROM-03 physical cartridge. It would require a compatible board with PRG RAM or an emulator/flash-cart configuration that provides it.

## Recommendation

For a practical co-op implementation, the expanded-board/emulator output is the only currently straightforward route to enough independent persistent state without corrupting original RAM ownership. Preserve the retail USA build unchanged and make the hardware requirement explicit in the output filename and documentation.

This is a recommendation, not an implemented feature. No PRG-RAM has been enabled and no P2 bytes have been allocated. The next implementation gate is a separate build/header prototype that proves the declared RAM is visible and writable on MMC3, followed by a startup/teardown test. Only after that should P2 state symbols be assigned in $6000-$7FFF.

## Acceptance checks for the prototype

1. Original USA, EUR, and JPN headers remain byte-identical to their current outputs.
2. The co-op output is recognized as NES 2.0 and declares the intended volatile PRG-RAM size.
3. Startup explicitly enables PRG-RAM and leaves writes enabled; no assumption is made about power-on contents.
4. A deterministic test writes and reads several sentinel patterns across $6000-$7FFF, then verifies no collision with internal RAM, OAM DMA, or mapper registers.
5. The test restores any temporary values and runs before gameplay state is initialized.
6. Build CI validates all header bytes, image sizes, and the unchanged legacy outputs.

## First live P2 state bytes

The initial USA co-op input bridge now reserves:

| Address | Meaning | Writer |
|---|---|---|
| `$6000` | P2 buttons pressed this frame | `ReadInput` after the two-controller read |
| `$6001` | P2 buttons currently held | `ReadInput` after the two-controller read |

These bytes are populated only in the `VER_COOP` build and only after `CoopModeFlag` selects co-op. The original P1 logical input pair remains in zero page at `JoypadDown` / `JoypadCur`; this snapshot does not redirect or overwrite it.

This is an input-storage foundation, not yet P2 gameplay. No player coordinates, velocities, collision state, character identity, health, camera, or sprite state are assigned in PRG-RAM. The P2 snapshot is not yet consumed by a second player simulation.

## Dedicated P2 context map

The expanded target now names the first 32 bytes of PRG-RAM in `vars.asm`:

| Address range | State |
|---|---|
| `$6000-$6001` | Physical P2 pressed/held input |
| `$6002-$6006` | P2 world X and horizontal velocity |
| `$6007-$600B` | P2 world Y and vertical velocity |
| `$600C-$600F` | P2 mode, character identity, health, flags |
| `$6010-$6011` | Animation and invincibility timers |
| `$6012-$6014` | P2 screen projection |
| `$6015-$6017` | Platform attachment and relative offset |
| `$6018-$6019` | Acceleration |
| `$601A-$601F` | Hurt, death, attack and effect state |

These are storage reservations only. They are deliberately not aliases for P1 zero-page variables, and no existing P1 routine has been redirected to them. The source-invariant test checks the exact addresses and uniqueness. P2 now receives its initial world position after P1 initialization and has a small independent horizontal-input update path. The remaining work is to extend that path with vertical physics, collision and the rest of the player lifecycle without invoking P1-global side effects.

## PRG-RAM startup, P2 spawn and horizontal input prototype

The compact PRG-RAM reset helper resides in PRG4's USA free-space region. Reset maps helper bank `$39`, calls `InitCoopPRGRAM_PRG4` to enable MMC3 PRG-RAM and clear the 32-byte `$6000-$601F` co-op state window, then restores the previous bank. The P2 spawn helper resides in PRG5: the level-load wrapper calls it after P1's spawn; it clears `$6002-$601F`, preserves P2 input bytes, copies P1's complete world coordinates, offsets P2 sixteen pixels right, and marks P2 active.

The existing USA shared-frame hook now maps PRG5 once per frame, advances the original shared camera-shake/bubble timers there, then switches to PRG4 and calls `CoopP2UpdateX_PRG4`, which first checks both `CoopModeFlag` and `CoopP2Mode` so stale state cannot move P2 in a later one-player session. The prototype reads only P2's held-button snapshot and updates P2's own world-X bytes by one pixel per frame to the left or right; it does not write P1 input, coordinates or velocity. This is deliberately an early movement slice: no acceleration, collision, gravity, level-boundary clamp, camera tracking, rendering, health or character-specific actions are implemented yet. Static source invariants and all four ROM builds must pass before treating this as a usable build.

## P2 vertical integration slice

The USA P2 update now also consumes its own signed 4.4 vertical velocity and local acceleration byte, applies the same velocity clamps as the original player routine (upward `$DD`, downward `$23`, terminal fall `$38`), and integrates the result into P2's three-byte Y world coordinate. It uses shared arithmetic scratch only; it does not write P1's Y coordinate, velocity or acceleration. This is a movement primitive, not complete gravity/jump/collision behavior: no P2 jump input currently produces acceleration, and no ground/ceiling collision resolves the integrated position.
