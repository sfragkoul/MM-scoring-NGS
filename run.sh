#!/bin/bash

set -euo pipefail

## Initialize Conda
source "$(conda info --base)/etc/profile.d/conda.sh"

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

	
# sort and mark duplicates
# for SAMPLE in Normal Tumor; do

    #Coordinate sorting
    # samtools sort \
        # -@ "$THREADS" \
        # -o "${OUT}/${SAMPLE}.sorted.bam" \
        # "${OUT}/${SAMPLE}.bam"

    #Mark duplicate reads
    # gatk MarkDuplicates \
        # -I "${OUT}/${SAMPLE}.sorted.bam" \
        # -O "${OUT}/${SAMPLE}.sorted.markdup.bam" \
        # -M "${OUT}/${SAMPLE}.sorted.markdup.metrics.txt" \
        # --REMOVE_DUPLICATES false \
        # --CREATE_INDEX true

# done


# Harmonize dbSNP chromosome names with the reference
# printf "5\tchr5\n12\tchr12\n17\tchr17\n" \
    # > "${DATA}/chr_mapping.txt"

# bcftools annotate \
    # --rename-chrs "${DATA}/chr_mapping.txt" \
    # -Oz \
    # -o "${DATA}/dbsnp.b147.chr5_12_17.renamed.vcf.gz" \
    # "${DATA}/dbsnp.b147.chr5_12_17.vcf.gz"

# gatk IndexFeatureFile \
    # -I "${DATA}/dbsnp.b147.chr5_12_17.renamed.vcf.gz"

DBSNP="${DATA}/dbsnp.b147.chr5_12_17.renamed.vcf.gz"

# Verify chromosome names
# tabix -l "$DBSNP"

# cut -f1,2 "${REF}.fai"
	
#Generate base quality score recalibration tables
# for SAMPLE in Normal Tumor; do

    # gatk BaseRecalibrator \
        # -R "$REF" \
        # -I "${OUT}/${SAMPLE}.sorted.markdup.bam" \
        # --known-sites "$DBSNP" \
        # -O "${OUT}/${SAMPLE}.sorted.markdup.recal.table"

# done	


# Apply base quality score recalibration
# for SAMPLE in Normal Tumor; do

    # gatk ApplyBQSR \
        # -R "$REF" \
        # -I "${OUT}/${SAMPLE}.sorted.markdup.bam" \
        # --bqsr-recal-file "${OUT}/${SAMPLE}.sorted.markdup.recal.table" \
        # -O "${OUT}/${SAMPLE}.sorted.markdup.recal.bam" \
        # --create-output-bam-index true

# done

# optional to viz BQSR
# gatk AnalyzeCovariates \
    # -before "${OUT}/Tumor.sorted.markdup.recal.table" \
    # -plots "${OUT}/Tumor.BQSR.pdf"
	
	
# Somatic variant calling using Mutect2
# gatk Mutect2 \
    # -R "$REF" \
    # -I "${OUT}/Tumor.sorted.markdup.recal.bam" \
    # -I "${OUT}/Normal.sorted.markdup.recal.bam" \
    # -normal Normal \
    # --native-pair-hmm-threads "$THREADS" \
    # -O "${OUT}/somatic.unfiltered.vcf.gz"	
	
	
# Filter raw somatic variant calls
# gatk FilterMutectCalls \
    # -R "$REF" \
    # -V "${OUT}/somatic.unfiltered.vcf.gz" \
    # -O "${OUT}/somatic.filtered.vcf.gz"	
	
# Retain PASS variants with at least 10X coverage in both samples
# bcftools view \
    # -f PASS \
    # -i 'MIN(FMT/DP)>=10' \
    # -Oz \
    # -o "${OUT}/somatic.filtered.PASS.DP10.vcf.gz" \
    # "${OUT}/somatic.filtered.vcf.gz"

# Index final filtered VCF
# bcftools index -t "${OUT}/somatic.filtered.PASS.DP10.vcf.gz"




# Summarize variant counts across filtering stages
# {
    # echo "Somatic variant filtering summary"
    # echo "================================"
    # echo ""

    # echo -n "Raw Mutect2 calls: "
    # bcftools view -H "${OUT}/somatic.unfiltered.vcf.gz" | wc -l

    # echo -n "PASS variants after FilterMutectCalls: "
    # bcftools view -H -f PASS "${OUT}/somatic.filtered.vcf.gz" | wc -l

    # echo -n "PASS variants with minimum 10X coverage: "
    # bcftools view -H "${OUT}/somatic.filtered.PASS.DP10.vcf.gz" | wc -l

# } > "${OUT}/somatic.filtering.summary.txt"

# conda deactivate 
# conda activate mm-vep

#run ONCE to download reference
# vep_install \
    # -a c \
    # -s homo_sapiens \
    # -y GRCh37 \
    # -c "$HOME/.vep" \
    # --CACHE_VERSION 116

# Define capture target regions
# BED="${DATA}/capture_targets_chr5_12_17.bed"

# Keep variants overlapping capture target regions
# bcftools view \
    # -R "$BED" \
    # -Oz \
    # -o "${OUT}/somatic.filtered.PASS.DP10.targets.vcf.gz" \
    # "${OUT}/somatic.filtered.PASS.DP10.vcf.gz"

# Index target-specific VCF
# bcftools index -f -t "${OUT}/somatic.filtered.PASS.DP10.targets.vcf.gz"

# Functional variant annotation using Ensembl VEP
# conda run --no-capture-output -n mm-vep vep \
    # --input_file "${OUT}/somatic.filtered.PASS.DP10.targets.vcf.gz" \
    # --output_file "${OUT}/somatic.filtered.PASS.DP10.targets.annotated.vcf.gz" \
    # --species homo_sapiens \
    # --assembly GRCh37 \
    # --cache \
    # --cache_version 116 \
    # --offline \
    # --dir_cache "$HOME/.vep" \
    # --fasta "$REF" \
    # --vcf \
    # --everything \
    # --fork "$THREADS" \
    # --compress_output bgzip \
    # --force_overwrite

# Index annotated VCF
# bcftools index -f -t "${OUT}/somatic.filtered.PASS.DP10.targets.annotated.vcf.gz"

# Update filtering summary
# {
    # echo -n "PASS DP10 variants within capture targets: "
    # bcftools view -H "${OUT}/somatic.filtered.PASS.DP10.targets.vcf.gz" | wc -l
# } >> "${OUT}/somatic.filtering.summary.txt"
	
	
## Convert annotated VCF to MAF

# Decompress annotated VCF while preserving the original
# gunzip -kf "${OUT}/somatic.filtered.PASS.DP10.targets.annotated.vcf.gz"

# VCF-to-MAF conversion
# vcf2maf.pl \
    # --input-vcf "${OUT}/somatic.filtered.PASS.DP10.targets.annotated.vcf" \
    # --output-maf "${OUT}/somatic.filtered.PASS.DP10.targets.annotated.maf" \
    # --tumor-id Tumor \
    # --normal-id Normal \
    # --ref-fasta "$REF" \
    # --ncbi-build GRCh37 \
    # --species homo_sapiens \
    # --inhibit-vep	
	
	
## FACETS - SNP pileup
conda run --no-capture-output -n mm-facets snp-pileup \
    -g \
    -q15 \
    -Q20 \
    -P500 \
    -r10,0 \
    "$DBSNP" \
    "${OUT}/facets.snp_pileup.csv.gz" \
    "${OUT}/Normal.sorted.markdup.recal.bam" \
    "${OUT}/Tumor.sorted.markdup.recal.bam"	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	