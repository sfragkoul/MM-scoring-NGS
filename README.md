# Whole-Genome Sequencing Analysis Pipeline

## Overview

This repository describes a whole-genome sequencing (WGS) analysis pipeline for investigating the genomic characteristics of Smoldering Multiple Myeloma (SMM) and distinguishing progressors from non-progressors.

The workflow includes sequence alignment, variant calling, copy number analysis, genomic scar scoring, clonal evolution, mutational signature analysis, and risk classification.

## 1. Input Data

| Parameter | Specification |
|---|---|
| Sequencing type | Whole-Genome Sequencing (WGS) |
| Sequencing strategy | Paired-end |
| Sample type | Matched Tumor–Normal (T–N) |
| Read length | 150 bp |
| Sequencing coverage | ≥60× |

## 2. Alignment

- **BWA-MEM**: Alignment of sequencing reads to the reference genome.

## 3. WGS Processing


- **GATK**: Sequencing data preprocessing
- **Mutect2**: Somatic SNV and small indel detection
- **VEP**: Variant annotation
- **FACETS**: Allele-specific copy number analysis
- **GISTIC**: Identification of recurrent copy number alterations
- **Manta**: Structural variant (SV) detection
- **maftools**: Mutation analysis, visualization, and comparisons

## 4. Genomic Scar Scoring and Phylogenetic Tree Reconstruction

- **scarHRD**: Genomic scar scoring and homologous recombination deficiency (HRD) assessment.
- **SNV-based phylogenetic trees**: Reconstruction of tumor evolutionary relationships, accounting for tumor purity and mutation clonality.
- **Mutation clonality**: Estimation using an expectation-maximization (EM) algorithm based on variant allele frequencies (VAFs).
- **QuantulClone**: Analysis of clustered mutations across different disease stages.
- **ClonEvol**: Reconstruction and visualization of clonal evolution.

## 5. SNV, SV, and CNA Signature Analysis

- **sigminer**: Extraction and analysis of SNV and SV signatures
- **SigProfilerExtractor**: Extraction of copy number alteration (CNA) signatures

## 6. Classification Model

A genomic risk score was developed to distinguish between two groups of patients with Smoldering Multiple Myeloma (SMM):

- **Progressors**: Patients who progress to Multiple Myeloma (MM).
- **Non-progressors**: Patients without observed progression during follow-up.

The risk score comprises five genomic features:


| No. | Genomic feature |
|---|---|
| 1 | Gain of chromosome arm 1q (gain1q) |
| 2 | NRAS mutation |
| 3 | Chromosome 8 copy number alterations |
| 4 | Genomic Scar Score (GSS) > 5.5 |
| 5 | Focal deletion (>9.3 Mb) |

## 7. Comparison of Cancer Cell Fraction (CCF) Distributions

Custom R scripts are used for the comparison of cancer cell fraction (CCF) distributions.

## 8. Statistical Analysis and Visualization

Custom R scripts are used for statistical analysis, comparative analyses, and visualization of the results.




### Reference Publication

The analysis pipeline described in this repository is based on the methodology presented in the following publication:

> Samur, A. A., Corre, J., Talluri, S., et al. (2026).
> **Genomically Smoldering Multiple Myeloma Is Not a Distinct Entity But a Collection of Monoclonal Gammopathy of Undetermined Significance or Multiple Myeloma.**
> *Journal of Clinical Oncology*, 44(4), 321–334.

- **DOI:** [10.1200/JCO-25-00289](https://doi.org/10.1200/JCO-25-00289)
- **PubMed:** [PMID: 41380103](https://pubmed.ncbi.nlm.nih.gov/41380103/)
- **Full text:** [PubMed Central](https://pmc.ncbi.nlm.nih.gov/articles/PMC13267264/)

This repository aims to reproduce the computational workflow described in the publication, focusing on genomic characterization, clonal evolution, mutational signature analysis, and genomic risk stratification of patients with Smoldering Multiple Myeloma (SMM).


### Dataset for Pipeline Development and Testing

For the development, implementation, and testing of the analysis
pipeline, a publicly available dataset from the Galaxy Training
Network is used.

> Maier, W. (2019). **Training data for 'Somatic variant calling'
> tutorial (Galaxy Training Material)** (Version v2). Zenodo.

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.2582555.svg)](https://doi.org/10.5281/zenodo.2582555)

- **Data source:** [Zenodo](https://zenodo.org/records/2582555)
- **DOI:** [10.5281/zenodo.2582555](https://doi.org/10.5281/zenodo.2582555)