#!/usr/bin/env bash
#SBATCH --job-name=psyllid_busco
#SBATCH --cpus-per-task=16
#SBATCH --mem=64G
#SBATCH --time=2-00:00:00
#SBATCH --output=%x.%j.out

set -euo pipefail
config=${1:-config/config.env}
manifest=${2:-config/genomes.tsv}
source "$config"

: "${BUSCO_LINEAGE:?}"
: "${RESULTS_DIR:?}"
threads=${THREADS:-16}
out_dir="$RESULTS_DIR/busco"
mkdir -p "$out_dir" logs

tail -n +2 "$manifest" | while IFS=$'\t' read -r sample fasta mode; do
  [[ -n "$sample" ]] || continue
  busco -i "$fasta" -l "$BUSCO_LINEAGE" -m "$mode" \
    -c "$threads" -o "$sample" --out_path "$out_dir"
done

