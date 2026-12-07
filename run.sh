#!/bin/bash

set -euo pipefail

DATA="data/galaxy_training"
REF="${DATA}/hg19.chr5_12_17.fa"
OUT="results/galaxy_training"
THREADS=8

mkdir -p "$OUT"

# Decompress reference genome if not already decompressed
if [ ! -f "$REF" ]; then
    gunzip -k "${REF}.gz"
fi

# Build BWA-MEM2 reference index
bwa-mem2 index "$REF"

# Align normal sample
bwa-mem2 mem \
    -t "$THREADS" \
    -R '@RG\tID:231335\tSM:Normal\tPL:ILLUMINA' \
    "$REF" \
    "${DATA}/SLGFSK-N_231335_r1_chr5_12_17.fastq.gz" \
    "${DATA}/SLGFSK-N_231335_r2_chr5_12_17.fastq.gz" \
    | samtools view -b -o "${OUT}/Normal.bam" -

# Align tumor sample
bwa-mem2 mem \
    -t "$THREADS" \
    -R '@RG\tID:231336\tSM:Tumor\tPL:ILLUMINA' \
    "$REF" \
    "${DATA}/SLGFSK-T_231336_r1_chr5_12_17.fastq.gz" \
    "${DATA}/SLGFSK-T_231336_r2_chr5_12_17.fastq.gz" \
    | samtools view -b -o "${OUT}/Tumor.bam" -
	
	
	