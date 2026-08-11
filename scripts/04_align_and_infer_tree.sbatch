#!/usr/bin/env bash
#SBATCH --job-name=psyllid_tree
#SBATCH --cpus-per-task=16
#SBATCH --mem=48G
#SBATCH --time=2-00:00:00
#SBATCH --output=%x.%j.out

set -euo pipefail
config=${1:-config/config.env}
input_fasta=${2:?Usage: $0 config/config.env ortholog_sequences.fasta}
source "$config"

out_dir="$RESULTS_DIR/phylogeny"
threads=${THREADS:-16}
mkdir -p "$out_dir" logs
mafft --thread "$threads" --auto "$input_fasta" > "$out_dir/aligned.fasta"
raxml-ng --all --msa "$out_dir/aligned.fasta" \
  --model "${RAXML_MODEL:-GTR+G}" --bs-trees 1000 \
  --seed "${RANDOM_SEED:-43910386}" --threads "$threads" \
  --prefix "$out_dir/psyllid"

