# USA co-op character identity and transformation ownership audit

Status: static source audit. No co-op transformation logic is implemented by this document.

## Existing identity model

The USA game has two global character identity bytes:

- `CurCharacter` ($2B): character currently controlled by the original player.
- `OtherCharacter` ($2C): partner/alternate character used by the original game for character selection, HUD and palette data.

These are not two simultaneous player identities.

### Initialization and character selection

USA stage-select initialization sets `CurCharacter=0` (Buster) and `OtherCharacter=1` (Plucky). During character selection, the selection cursor and preview are driven by `OtherCharacter`; the main character is reset to Buster. Map initialization similarly normalizes `CurCharacter` to Buster and stores the prior value in `OtherCharacter` when needed.

### Runtime transformation

The PRG0 routine `SwapCharacters` performs a global exchange:

1. Push current `CurCharacter`.
2. Copy `OtherCharacter` into `CurCharacter`.
3. Restore the former `CurCharacter` into `OtherCharacter`.
4. Call `InitPlayerState`.
5. Reload the player palette and animation.
6. Load the new player animation CHR bank.

This is the original game's character transformation mechanism. It changes the one active player context and reinitializes that context. It is not a P2 spawn or P2 transformation routine.

Other gameplay and presentation code reads these globals directly. Examples include the player sprite table selection in `prg3.asm`, the HUD character indicators, palette loading in `prg7.asm`, and numerous movement/attack/animation branches in `prg0.asm`.

## Consequence for the requested co-op characters

The requested starting pair is Buster (P1) and Dizzy (P2), with star transformations to Plucky (P1) and Furrball (P2).

The stock two-byte model cannot represent this pair while preserving the original transformation mechanism:

- If `OtherCharacter=2` is used to represent Dizzy, the first P1 transformation swaps Dizzy into `CurCharacter` and Buster into `OtherCharacter`. P1 would become Dizzy rather than Plucky.
- If `OtherCharacter=1` remains Plucky to preserve P1 transformation, there is no independent global identity for P2's Dizzy/Furrball state.
- Rewriting `SwapCharacters` to special-case co-op would still require an independent P2 character byte and an explicit P2 transformation trigger/state-reset policy.
- Replacing `CurCharacter` temporarily around P2 update/draw calls is unsafe unless every consumer that can run during that interval is controlled. Character-dependent code also changes global palette, CHR bank, player initialization and animation state.

Therefore `OtherCharacter` must not be repurposed as a persistent P2 character field in the current implementation.

## Required ownership split

A correct USA co-op design needs at minimum:

- P1 active character identity (Buster/Plucky), independent of P2.
- P2 active character identity (Dizzy/Furrball).
- A P1-only transformation operation that toggles Buster <-> Plucky without touching P2.
- A P2-only transformation operation that toggles Dizzy <-> Furrball without touching P1.
- Independent animation/physics state and sprite descriptor selection for both players.
- A presentation policy for the original HUD's partner icon, which currently uses `OtherCharacter`, plus a second player's health and identity display.

The existing four-entry sprite pointer table already has all four character graphics families. This is data reuse only; it does not solve independent state, CHR residency, palette ownership, or animation state.

## Scope and limitations

This is a source-level ownership audit, not a runtime test. It does not allocate RAM or change assembly behavior. The current ROM still has no independent P2 character identity or transformation path and is not a playable co-op build.
