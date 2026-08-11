#!/usr/bin/env bash
#SBATCH --job-name=psyllid_small_rna
#SBATCH --cpus-per-task=16
#SBATCH --mem=48G
#SBATCH --time=2-00:00:00
#SBATCH --output=%x.%j.out

set -euo pipefail
config=${1:-config/config.env}
samples=${2:-config/small_rna_samples.tsv}
references=${3:-config/small_rna_references.tsv}
source "$config"

out_dir="$RESULTS_DIR/small_rna"
threads=${THREADS:-16}
mkdir -p "$out_dir/index" "$out_dir/mapping" logs

tail -n +2 "$references" | while IFS=$'\t' read -r ref_id fasta; do
  [[ -n "$ref_id" ]] || continue
  bowtie2-build "$fasta" "$out_dir/index/$ref_id"
done

printf 'sample_id\treference_id\tread_length\tmapped_reads\n' > "$out_dir/length_counts.tsv"
tail -n +2 "$samples" | while IFS=$'\t' read -r sample read1; do
  [[ -n "$sample" ]] || continue
  trimmed="$out_dir/${sample}.15-32nt.fastq.gz"
  cutadapt -a "$SMALL_RNA_ADAPTER" -m 15 -M 32 -o "$trimmed" "$read1" \
    > "$out_dir/${sample}.cutadapt.log"

  tail -n +2 "$references" | while IFS=$'\t' read -r ref_id fasta; do
    [[ -n "$ref_id" ]] || continue
    sam="$out_dir/mapping/${sample}.${ref_id}.sam"
    bowtie2 -p "$threads" -x "$out_dir/index/$ref_id" -U "$trimmed" -S "$sam"
    for length in $(seq 15 32); do
      count=$(samtools view -F 4 "$sam" | awk -v n="$length" 'length($10)==n {c++} END {print c+0}')
      printf '%s\t%s\t%s\t%s\n' "$sample" "$ref_id" "$length" "$count" \
        >> "$out_dir/length_counts.tsv"
    done
  done
done

