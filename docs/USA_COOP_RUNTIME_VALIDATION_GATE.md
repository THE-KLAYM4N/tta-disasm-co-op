# USA co-op runtime validation gate

Status: required before allocating the compact P2 RAM candidate or enabling a second gameplay pass.

## Current automated coverage

The repository workflow `.github/workflows/build-roms.yml` performs only:

1. Checkout.
2. Build ASM6F.
3. Assemble USA, EUR, and JPN ROMs.
4. Check iNES signature, PRG/CHR bank counts, and total image size.
5. Upload the three ROM artifacts.

It does not launch an emulator, run a test ROM, inspect CPU RAM writes, or validate PPU/OAM output. A green Actions run therefore proves assembly and image layout only.

## Required USA runtime checks

Use a debugger-capable NES emulator (Mesen 2 or an equivalent 6502/PPU debugger) and keep the original USA ROM as the 1P regression baseline.

### Memory candidate watch

Before assigning any symbol to `$05E3-$05EF`:

- Set write watchpoints over the entire inclusive range.
- Boot from power-on and soft reset.
- Exercise title, gameplay, pause/resume, death/continue, level transitions, map, demo playback, and game-over/return-to-title.
- Record every write's PC, active PRG bank, frame, and current game mode.
- Distinguish the known startup clear of `$0400-$05FF` from later writes.
- Repeat with normal gameplay and all reachable character/level variants.
- Reject the candidate if any non-initialization writer is found or if any test path remains unexercised.

Static source scans and the startup clear are not substitutes for this watchpoint evidence.

### Existing USA input/mode behavior

- Start a 1P session using controller 1 and verify controller 2 does not move the player.
- Start a co-op-selected session using controller 2 and verify both physical pad states remain independent in `JoypadDown/Cur` and `JoypadDown+1/Cur+1`.
- Check simultaneous and conflicting directions, START/SELECT, and input mismatch/DMC workaround behavior.
- Confirm 1P selected-controller behavior is unchanged.

### P2 implementation acceptance

Once storage and a player-local update path exist:

- P2 moves/jumps independently without a second call to the current global `ControlPlayer`.
- P1 and P2 can move in opposite directions and collide with the same static geometry.
- Shared pickups, breakable tiles, platforms, hazards, sounds, and effects are resolved once or explicitly arbitrated.
- Camera scroll/projection runs once from the agreed two-player camera policy.
- Both players render without exceeding 64 OAM sprites or 8 sprites per scanline.
- Death, respawn, pause, transitions, and level-specific exceptions are tested.

## Current implementation boundary

No P2 entity or second simulation pass is enabled. The existing player routine mutates singleton state including global player coordinates, velocity, character, HP, platform attachment, camera, attack/effect slots, and death flags. Calling it twice is not a valid shortcut. The candidate range remains unallocated until the memory watch is recorded and reviewed.

EUR/JPN remain compatibility builds only; this gate and any future co-op runtime behavior are USA-specific.


## FCEUX write-watch helper

A first-pass watch script is available at `tools/usa-p2-ram-watch.lua`. It uses FCEUX's `memory.registerwrite` hook over exactly 13 bytes ($05E3-$05EF), and records frame, CPU PC, address, written value, the `$26` co-op mode flag, and an inferred active 8 KB PRG bank to `usa-p2-ram-watch.csv`. It does not write to emulated memory.

1. Assemble and open the USA ROM in a current FCEUX Qt/SDL build.
2. Load `tools/usa-p2-ram-watch.lua` using **File → Load Lua Script** (or launch FCEUX with `--loadlua`).
3. During the 36,000-frame capture, exercise the lifecycle paths listed above with the normal controller inputs. The script advances frames at normal speed.
4. When the capture completes, inspect `usa-p2-ram-watch.csv`. If you stop the script/emulator early, the exit callback attempts to flush the captured events.
5. For each recorded PC, resolve the instruction and confirm the inferred bank in the debugger before classifying it. The `coop_mode` column snapshots `$26` at each write (0 = 1P, nonzero = co-op), helping distinguish startup and mode-specific activity. The helper tracks mirrored MMC3 PRG register writes throughout `$8000-$9FFF`, applies the 16-bank (128 KB) ROM mask, and accounts for the fixed final banks; a switchable bank remains blank until its register is observed. Treat the inferred bank as a convenience, not authoritative debugger evidence. CSV output is written as events arrive and flushed at startup, every 256 RAM writes, and on normal/exit cleanup; an abrupt process or emulator crash can still lose the current unflushed batch.

The script is a capture aid, not an automatic proof of safety: it cannot ensure that every mode/transition was visited, and the PC alone does not uniquely identify a banked instruction. Keep the emulator version, ROM hash, exercised paths, and bank mapping with the reviewed log. Do not allocate the candidate range based only on an empty or incomplete capture.
