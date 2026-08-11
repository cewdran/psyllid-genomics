#!/usr/bin/env bash
#SBATCH --job-name=psyllid_blastx
#SBATCH --cpus-per-task=16
#SBATCH --mem=96G
#SBATCH --time=3-00:00:00
#SBATCH --output=%x.%j.out

set -euo pipefail
config=${1:-config/config.env}
manifest=${2:-config/transcripts.tsv}
source "$config"

: "${BLAST_DATABASE:?}"
: "${TAXID_LIST:?}"
: "${RESULTS_DIR:?}"
threads=${THREADS:-16}
out_dir="$RESULTS_DIR/transcript_annotation"
mkdir -p "$out_dir" logs

tail -n +2 "$manifest" | while IFS=$'\t' read -r sample transcripts; do
  [[ -n "$sample" ]] || continue
  blastx -query "$transcripts" -db "$BLAST_DATABASE" \
    -taxidlist "$TAXID_LIST" -num_threads "$threads" \
    -max_target_seqs 1 -max_hsps 1 \
    -outfmt '6 qseqid saccver pident length mismatch gapopen qstart qend sstart send evalue bitscore stitle' \
    -out "$out_dir/${sample}.best_hits.tsv"
done

