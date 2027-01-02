#!/usr/bin/env python3
"""Summarize an FCEUX USA P2 candidate-RAM write-watch CSV."""

import argparse
import csv
import sys
from collections import Counter
from pathlib import Path

FIELDS = ("frame", "pc", "prg_bank_8k", "coop_mode", "address", "value")
FIRST = 0x05E3
LAST = 0x05EF


def number(value, field, line):
    try:
        return int(value[1:], 16) if value.startswith("$") else int(value, 10)
    except (AttributeError, ValueError) as exc:
        raise ValueError(f"line {line}: invalid {field} value {value!r}") from exc


def analyze(path):
    with Path(path).open("r", newline="", encoding="utf-8-sig") as stream:
        reader = csv.DictReader(stream)
        if reader.fieldnames != list(FIELDS):
            raise ValueError("unexpected CSV header; expected " + ",".join(FIELDS))
        rows = []
        for line, row in enumerate(reader, start=2):
            if None in row:
                raise ValueError(f"line {line}: unexpected extra CSV columns")
            frame = number(row["frame"], "frame", line)
            pc = number(row["pc"], "pc", line)
            address = number(row["address"], "address", line)
            value = number(row["value"], "value", line)
            mode = number(row["coop_mode"], "coop_mode", line)
            bank_text = row["prg_bank_8k"]
            if bank_text is None:
                raise ValueError(f"line {line}: missing prg_bank_8k field")
            bank = number(bank_text, "prg_bank_8k", line) if bank_text else None
            if frame < 0:
                raise ValueError(f"line {line}: frame must be non-negative")
            if not 0 <= pc <= 0xFFFF:
                raise ValueError(f"line {line}: PC outside 16-bit address range")
            if bank is not None and not 0 <= bank <= 15:
                raise ValueError(f"line {line}: PRG bank outside 0..15")
            if not FIRST <= address <= LAST:
                raise ValueError(f"line {line}: address ${address:04X} outside watched range")
            if not 0 <= mode <= 255 or not 0 <= value <= 255:
                raise ValueError(f"line {line}: byte field out of range")
            rows.append((frame, pc, bank, mode, address, value))
    return rows


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("csv_file", help="usa-p2-ram-watch.csv produced by FCEUX")
    args = parser.parse_args(argv)
    try:
        rows = analyze(args.csv_file)
    except (OSError, ValueError) as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        return 2

    print(f"Captured writes: {len(rows)}")
    if not rows:
        print("No writes observed in the watched range.")
        print("This is evidence only for the modes and paths exercised during capture.")
        return 0

    addresses = Counter(row[4] for row in rows)
    pcs = Counter((row[1], row[2]) for row in rows)
    modes = Counter(row[3] for row in rows)
    print(f"Frame span: {min(r[0] for r in rows)}..{max(r[0] for r in rows)}")
    print("Writes by address:")
    for address, count in sorted(addresses.items()):
        print(f"  ${address:04X}: {count}")
    print("Writes by co-op mode:")
    for mode, count in sorted(modes.items()):
        print(f"  ${mode:02X}: {count}")
    print("Most common writer PC / inferred 8 KiB bank:")
    for (pc, bank), count in pcs.most_common(10):
        bank_text = "unknown" if bank is None else str(bank)
        print(f"  ${pc:04X} / bank {bank_text}: {count}")
    print("CONFLICT: runtime writes were recorded; trace every row before allocating RAM.")
    return 1


if __name__ == "__main__":
    raise SystemExit(main())
