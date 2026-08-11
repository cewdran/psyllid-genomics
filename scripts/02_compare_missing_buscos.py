#!/usr/bin/env python3
"""Create a cross-sample matrix from BUSCO missing-ID tables.

Input is a two-column TSV with `sample_id` and `missing_busco_file`. Values of 1
indicate that an ortholog was reported missing from the corresponding sample.
"""

from __future__ import annotations

import argparse
import csv
from pathlib import Path


def load_ids(path: Path) -> set[str]:
    ids: set[str] = set()
    with path.open(encoding="utf-8") as handle:
        for raw in handle:
            line = raw.strip()
            if line and not line.startswith("#"):
                ids.add(line.split("\t", 1)[0])
    return ids


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("manifest", type=Path)
    parser.add_argument("output_tsv", type=Path)
    args = parser.parse_args()

    with args.manifest.open(encoding="utf-8") as handle:
        rows = list(csv.DictReader(handle, delimiter="\t"))
    sample_sets = {row["sample_id"]: load_ids(Path(row["missing_busco_file"])) for row in rows}
    all_ids = sorted(set().union(*sample_sets.values())) if sample_sets else []

    args.output_tsv.parent.mkdir(parents=True, exist_ok=True)
    with args.output_tsv.open("w", encoding="utf-8", newline="") as handle:
        writer = csv.writer(handle, delimiter="\t")
        writer.writerow(["busco_id", *sample_sets])
        for busco_id in all_ids:
            writer.writerow([busco_id, *[int(busco_id in ids) for ids in sample_sets.values()]])


if __name__ == "__main__":
    main()

