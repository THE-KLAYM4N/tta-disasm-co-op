#!/usr/bin/env python3
"""Static regression checks for the USA player/platform frame handoff."""
from pathlib import Path

prg0 = Path("prg0.asm").read_text(encoding="utf-8")
prg7 = Path("prg7.asm").read_text(encoding="utf-8")


def section(source: str, start: str, end: str) -> str:
    a = source.find("\n" + start + "\n")
    if a < 0 and source.startswith(start + "\n"):
        a = 0
    if a < 0:
        raise AssertionError(f"missing label: {start}")
    b = source.find("\n" + end + "\n", a + len(start) + 2)
    if b < 0:
        raise AssertionError(f"missing end label: {end}")
    return source[a:b]


normal = section(prg0, "PlayerModeSub1:", "PlayerModeSub2:")
assert "sta PlayerPlatformIndex" in normal, "normal player pass must clear platform slot"
assert normal.index("sta PlayerPlatformIndex") < normal.index("PlayerModeSub1_NoIdleStart:")

platform = section(prg0, "HandlePlatformCollision:", "PlatformCollSizeYData:")
assert "jsr SetPlayerGrounded" in platform
assert "sta PlayerPlatformIndex" in platform
assert platform.index("jsr SetPlayerGrounded") < platform.index("sta PlayerPlatformIndex")
assert "sty PlatformXVel" in platform, "platform relative-X offset writer changed"

hurt = section(prg0, "PlayerModeSub2:", "HurtPlayer:")
assert "jsr HandlePlatformCollision" in hurt
assert "sta PlayerPlatformIndex" not in hurt, (
    "hurt-mode index lifetime changed; review and update this test intentionally"
)


init = section(prg0, "InitPlayer:", "ControlPlayerDemo:")
assert "PlayerPlatformIndex" not in init, "InitPlayer detach semantics changed; review explicitly"

grounded = section(prg0, "SetPlayerGrounded:", "HandlePlayerSolidSlopeCollision:")
assert "PlayerPlatformIndex" not in grounded, "grounding helper must not silently own platform slot"

air = section(prg0, "SetPlayerInAir:", "SetPlayerStomp:")
assert "PlayerPlatformIndex" not in air, "airborne helper must not silently own platform slot"

death = section(prg0, "PlayerModeSub3:", "PlayerDeathSub0:")
assert "PlayerPlatformIndex" not in death, "death-mode detach semantics changed; review explicitly"

kill = section(prg0, "KillPlayer:", "UpdatePlayerDeathAnim:")
assert "PlayerPlatformIndex" not in kill, "kill path detach semantics changed; review explicitly"

gameplay = section(
    prg7,
    "RunGameSubmode_MainGamePlay_NoSecretAnim:",
    "RunGameSubmode_MainGamePlay_NoPlayerPlatform:",
)
for token in ("sta PlayerPlatformFlag", "jsr ControlPlayer_L", "jsr UpdateEnemies"):
    assert token in gameplay, f"main gameplay frame missing {token}"
assert gameplay.index("sta PlayerPlatformFlag") < gameplay.index("jsr ControlPlayer_L")
assert gameplay.index("jsr ControlPlayer_L") < gameplay.index("jsr UpdateEnemies")
assert gameplay.index("jsr UpdateEnemies") < gameplay.index("lda PlayerPlatformFlag")

move_enemy = section(prg7, "MoveEnemy:", "ScrollEnemy:")
assert "cmp PlayerPlatformIndex" in move_enemy
assert "sta PlayerPlatformFlag" in move_enemy
assert move_enemy.index("cmp PlayerPlatformIndex") < move_enemy.index("sta PlayerPlatformFlag")

print("USA platform lifecycle source checks: OK")
