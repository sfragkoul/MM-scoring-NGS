#!/bin/bash

set -euo pipefail

DATA="data/galaxy_training"
OUT="results/galaxy_training"

DBSNP="${DATA}/dbsnp.b147.chr5_12_17.vcf.gz"
REF="${DATA}/hg19.chr5_12_17.fa"

THREADS=8

mkdir -p "$OUT"

#Decompress reference genome if not already decompressed
# if [ ! -f "$REF" ]; then
    # gunzip -k "${REF}.gz"
# fi

#Build BWA-MEM2 reference index
# bwa-mem2 index "$REF"

#Align normal sample
# bwa-mem2 mem \
    # -t "$THREADS" \
    # -R '@RG\tID:231335\tSM:Normal\tPL:ILLUMINA' \
    # "$REF" \
    # "${DATA}/SLGFSK-N_231335_r1_chr5_12_17.fastq.gz" \
    # "${DATA}/SLGFSK-N_231335_r2_chr5_12_17.fastq.gz" \
    # | samtools view -b -o "${OUT}/Normal.bam" -

#Align tumor sample
# bwa-mem2 mem \
    # -t "$THREADS" \
    # -R '@RG\tID:231336\tSM:Tumor\tPL:ILLUMINA' \
    # "$REF" \
    # "${DATA}/SLGFSK-T_231336_r1_chr5_12_17.fastq.gz" \
    # "${DATA}/SLGFSK-T_231336_r2_chr5_12_17.fastq.gz" \
    # | samtools view -b -o "${OUT}/Tumor.bam" -
	


# Create reference FASTA index
# samtools faidx "$REF"

# Create reference sequence dictionary
# gatk CreateSequenceDictionary \
    # -R "$REF" \
    # -O "${REF%.fa}.dict"

# Index dbSNP
# gatk IndexFeatureFile \
    # -I "$DBSNP"	

	
## sort and mark duplicates
for SAMPLE in Normal Tumor; do

    # Coordinate sorting
    samtools sort \
        -@ "$THREADS" \
        -o "${OUT}/${SAMPLE}.sorted.bam" \
        "${OUT}/${SAMPLE}.bam"

    # Mark duplicate reads
    gatk MarkDuplicates \
        -I "${OUT}/${SAMPLE}.sorted.bam" \
        -O "${OUT}/${SAMPLE}.sorted.markdup.bam" \
        -M "${OUT}/${SAMPLE}.sorted.markdup.metrics.txt" \
        --REMOVE_DUPLICATES false \
        --CREATE_INDEX true

done
	
	