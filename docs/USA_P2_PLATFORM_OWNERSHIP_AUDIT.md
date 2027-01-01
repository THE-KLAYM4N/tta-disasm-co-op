# USA co-op moving-platform ownership audit

Status: source audit only; no platform or player gameplay code changed.

## Platform attachment in PRG0

`HandlePlatformCollision` scans enemy slots `$0C` down to `$00` and tests platform IDs (negative enemy IDs). It uses P1 world coordinates and P1 vertical velocity, then writes shared scratch and P1-owned attachment state.

On a normal platform hit it:
- checks P1 X overlap against platform-specific horizontal extents;
- stores the player's horizontal offset in `PlatformXVel` (despite the symbol name, this is used as an offset, not the platform's physical velocity);
- checks the vertical landing window;
- snaps P1 Y to platform top (`Enemy_Y - $2F`);
- calls `SetPlayerGrounded`;
- optionally switches an activated platform into its stomp mode;
- stores the attached enemy slot in `PlayerPlatformIndex`.

The level 6 boss area takes a separate path for the two background boxing-glove platforms and does not use the ordinary enemy-platform attachment record in the same way.

## Platform carry in PRG7

After each enemy's world X/Y position is advanced, `MoveEnemy` checks whether the current enemy slot matches `PlayerPlatformIndex` (enemy slot ORed with `$80`).

For the attached platform:
- in most areas, P1 X is reconstructed as the platform's updated X plus the saved horizontal offset;
- in level 6 area E (`LevelAreaID=$2E`), horizontal carry is skipped;
- P1 Y is set to the updated platform Y minus `$2F`;
- `PlayerPlatformFlag` is set so the fixed-bank main loop performs its post-enemy wall-collision/scroll/projection pass.

This is not a simple delta-velocity carry. The saved `PlatformXVel` is a relative horizontal offset established by collision, and P1 is re-positioned relative to the platform's new world coordinates.

## State ownership and co-op consequences

P1-owned attachment state:
- `PlayerPlatformIndex`: selected enemy platform slot plus high-bit marker;
- `PlayerPlatformFlag`: requests the post-enemy correction pass;
- `PlayerX/PlayerXHi/PlayerY/PlayerYHi`: P1 world position.

Shared platform/world state:
- enemy slot identity and mode;
- enemy world coordinates and velocities;
- platform behavior and collision extents;
- `PlatformXVel` offset scratch/storage;
- level-area and boss-scene state.

A second player cannot share `PlayerPlatformIndex`, `PlayerPlatformFlag`, or `PlatformXVel`. P2 needs an independent attachment slot and relative X offset. The platform itself must still update only once per frame. During `MoveEnemy`, after the platform's new position is known, carry must be applied to each player independently if that player's attachment slot matches the moving enemy.

The existing code has one implicit rider. Simply calling `HandlePlatformCollision` twice is unsafe: it uses P1 coordinates, P1 vertical velocity, P1 grounded state, shared scratch, and can activate platform enemy modes. A P2 collision query needs explicit P2 coordinates and must arbitrate shared platform activation so the same platform is not activated twice.

## Required P2 platform behavior

Before implementation:
1. Allocate verified P2 attachment state only after the RAM runtime watch gate is passed.
2. Extract a geometry-only platform overlap/landing query taking explicit player coordinates and vertical velocity.
3. Keep platform activation as a shared-world action with one arbitration point.
4. Save P2's platform slot and relative horizontal offset independently.
5. Apply carry to both attached players during the single enemy update, preserving the level 6 area E horizontal-carry exception.
6. Run independent post-platform wall/bounds correction for each attached player.
7. Update camera once after all carry/correction is complete.

## Runtime test matrix

Test static platforms, horizontal and vertical moving platforms, diagonal/circular platform paths, stomp-activated platforms, platform departure, death while attached, level 6 area E, and the level 6 boss boxing-glove platforms. Confirm P1-only mode remains byte-for-byte behaviorally unchanged.

No claim is made that P2 platform riding is implemented.
