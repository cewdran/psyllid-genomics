# Psyllid genomics and small-RNA workflows

GitHub-ready workflows reconstructed from the psyllid project notebook. The
repository covers genome completeness, missing-ortholog comparison, genome and
transcriptome annotation, phylogenetic alignment, and small-RNA trimming,
mapping, length profiling, and heatmaps. It is not tied here to a publication.

## Scripts

- `01_run_busco_qc.sbatch` — BUSCO per genome or transcriptome.
- `02_compare_missing_buscos.py` — presence/absence matrix for missing BUSCO IDs.
- `03_annotate_transcripts.sbatch` — taxonomically constrained BLASTX annotation.
- `04_align_and_infer_tree.sbatch` — MAFFT and RAxML-NG tree inference.
- `05_trim_and_map_small_rna.sbatch` — adapter trimming and mapping to a
  reference panel.
- `06_plot_small_rna_profiles.R` — length-distribution and heatmap plots.

The original notebook expanded the 15–32 nt calculations into many repeated
blocks. The cleaned workflow performs the same range as a loop and records the
counts in tidy TSV format.

