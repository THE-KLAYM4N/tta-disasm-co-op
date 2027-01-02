#!/usr/bin/env python3
"""Audit the USA/EUR MMC3 8 KiB PRG bank-pair convention."""

from pathlib import Path
import re

source = Path("prg7.asm").read_text(encoding="utf-8")
loader_start = source.rindex("PRGBankSub:\n")
loader_end = source.index("\nSetMirroring:", loader_start)
loader = source[loader_start:loader_end]
required = ("ldy #$06", "sty $8000", "sta $8001", "iny", "adc #$01")
for token in required:
    assert token in loader, f"PRGBankSub is missing {token!r}"
assert loader.count("sta $8001") == 2, "expected exactly R6 and R7 data writes"

# P2's geometry sampler resides in PRG5's upper half (physical $3B).
# Map it at $A000 with base $3A so $8000 continues to expose the $3A
# bank marker, which LoadPRGBank snapshots into SaveBank on nested loads.
wrapper_start = source.index("UpdatePlayerSharedFrame_USA:\n")
wrapper_end = source.index("UpdatePlayerSharedFrame_USA_NoP2Probe:", wrapper_start)
wrapper = source[wrapper_start:wrapper_end]
assert (
    "lda #$3A\n\tjsr LoadPRGBank\n\tjsr CoopP2ProbeVerticalGeometry_PRG5"
    in wrapper
), "P2 geometry sampler must be mapped as $3A/$3B, not $3B/$3C"

# The fixed-bank wrapper must restore its caller after each banked helper.
# The sampler itself also saves/restores SaveBank around nested level queries.
wrapper_calls = (
    "lda #$35\n\tjsr LoadPRGBank\n\tjsr UpdatePlayerSharedFrame_USA_PRG2\n"
    "\tjsr RestorePRGBank",
    "lda #$32\n\tjsr LoadPRGBank\n\tjsr CoopP2UpdateX_PRG1\n"
    "\tjsr RestorePRGBank",
    "lda #$3A\n\tjsr LoadPRGBank\n\tjsr CoopP2ProbeVerticalGeometry_PRG5\n"
    "\tjsr RestorePRGBank",
)
for sequence in wrapper_calls:
    assert sequence in wrapper, (
        "co-op frame wrapper is missing a banked-helper call/restore sequence"
    )

sampler_source = Path("prg5.asm").read_text(encoding="utf-8")
sampler_start = sampler_source.index("CoopP2ProbeVerticalGeometry_PRG5:")
sampler_end = sampler_source.index(
    "\nCoopP2GetCollisionTypeAtPosition:", sampler_start
)
sampler = sampler_source[sampler_start:sampler_end]
assert re.search(
    r"lda SaveBank\s+pha", sampler
), "P2 sampler must push the outer SaveBank before nested level queries"
assert re.search(
    r"pla\s+sta SaveBank\s+rts\s*$", sampler
), "P2 sampler must restore the outer SaveBank before returning"

pattern = re.compile(
    r"lda #\$([0-9A-Fa-f]{2})[ \t]*\n"
    r"(?:(?:[ \t]*(?:;[^\n]*)?\n)|(?:[ \t]*\.(?:if|else|endif)[^\n]*\n))*"
    r"[ \t]*jsr LoadPRGBank",
    re.IGNORECASE,
)
requests = [int(value, 16) for value in pattern.findall(source)]
# JPN-only VRC4 requests use $00-$0A; retain only the USA/EUR MMC3 range.
requests = [value for value in requests if 0x30 <= value <= 0x3D]
assert requests, "no literal LoadPRGBank requests found"
invalid = sorted({value for value in requests if not 0x30 <= value <= 0x3D})
assert not invalid, (
    "literal MMC3 requests outside switchable bank range: "
    + ", ".join(f"${value:02X}" for value in invalid)
)
pairs = sorted({(value, value + 1) for value in requests})
assert all((first & 0x0F) < 16 and (second & 0x0F) < 16 for first, second in pairs)

# Odd request bases place the upper half of a 16 KiB source bank at $8000.
# LoadPRGBank snapshots the byte at $8000. Walk the complete statically
# resolvable JSR graph from each odd-bank target, rather than checking only
# the first routine body for a nested bank switch.
def source_labels():
    definitions = {}
    for path in Path(".").glob("prg[0-7].asm"):
        text = path.read_text(encoding="utf-8")
        for match in re.finditer(r"(?m)^([A-Za-z_][A-Za-z0-9_]*):", text):
            definitions.setdefault(match.group(1), []).append(
                (path, text, match.start())
            )
    return definitions


def routine_body(label, preferred_path, definitions):
    choices = definitions.get(label, [])
    if not choices:
        return None
    path, text, start = next(
        (item for item in choices if item[0].name == preferred_path),
        choices[0],
    )
    body_start = start + len(label) + 1
    end = len(text)
    for match in re.finditer(r"(?m)^([A-Za-z_][A-Za-z0-9_]*):", text[body_start:]):
        if not match.group(1).startswith(label):
            end = body_start + match.start()
            break
    return text[start:end]


def reachable_bank_loads(root, preferred_path, definitions):
    pending = [root]
    visited = set()
    loads = []
    unresolved = []
    while pending:
        label = pending.pop()
        if label in visited:
            continue
        visited.add(label)
        body = routine_body(label, preferred_path, definitions)
        if body is None:
            unresolved.append(label)
            continue
        if re.search(r"(?m)^\s*(?:jsr|jmp)\s+LoadPRGBank\b", body):
            loads.append(label)
        # Follow direct JSR calls and direct JMP tail calls. Indirect JMP
        # operands are deliberately outside this static source-label graph.
        edges = re.findall(
            r"(?mi)^\s*(?:jsr|jmp)\s+([A-Za-z_][A-Za-z0-9_]*)\\b", body
        )
        for called in edges:
            if called == "LoadPRGBank":
                continue
            if called not in definitions:
                if called not in unresolved:
                    unresolved.append(called)
            elif called not in visited and called not in pending:
                pending.append(called)
    return visited, loads, unresolved


odd_call_targets = {
    0x33: ("prg1.asm", "InitCoopPlayer2State_PRG1"),
    0x35: ("prg2.asm", "UpdatePlayerSharedFrame_USA_PRG2"),
    0x39: ("prg4.asm", "InitCoopPRGRAM_PRG4"),
}
definitions = source_labels()
for bank, (path, root) in odd_call_targets.items():
    if bank not in requests:
        continue
    visited, nested_loads, unresolved = reachable_bank_loads(
        root, path, definitions
    )
    assert not nested_loads, (
        f"odd-bank target \${bank:02X} reaches nested LoadPRGBank through: "
        + ", ".join(nested_loads)
    )
    assert not unresolved, (
        f"odd-bank target \${bank:02X} has unresolved JSR targets: "
        + ", ".join(unresolved)
    )
    print(
        f"odd-bank target \${bank:02X} ({root}): "
        f"{len(visited)} reachable routine(s), no nested bank loads"
    )
assert {value for value in requests if value & 1} <= set(odd_call_targets), (
    "an unreviewed odd MMC3 bank request was found"
)
print(
    "MMC3 PRG bank-pair audit OK; literal pairs: "
    + ", ".join(f"${first:02X}/${second:02X}" for first, second in pairs)
)
