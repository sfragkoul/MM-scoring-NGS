# Smoldering Multiple Myeloma Risk Score Analysis



## Overview

This repository aims to reproduce the computational workflow described in the publication [10.1200/JCO-25-00289](https://doi.org/10.1200/JCO-25-00289), focusing on genomic characterization, clonal evolution, mutational signature analysis and genomic risk stratification of patients with Smoldering Multiple Myeloma (SMM).

## Environment setup

The pipeline uses three separate Conda environments to avoid
software dependency conflicts.

| Environment | Main tools |
|---|---|
| mm-scoring | BWA-MEM2, SAMtools, BCFtools, GATK4, vcf2maf |
| mm-vep | Ensembl VEP |
| mm-facets | snp-pileup, R, FACETS |

Create the environments using the provided YAML files:

```bash
conda env create -f environments/mm-scoring.yml
conda env create -f environments/mm-vep.yml
conda env create -f environments/mm-facets.yml
```


## Pipeline Implementation Status

| Status | Description |
|---|---|
| ⬜ Pending | Implementation has not started |
| 🟡 In progress | Implementation or testing is ongoing |
| 🟢 Completed | Successfully implemented and tested |
| 🔴 Blocked | Technical issues or missing dependencies |
| ⚪ Skipped | Intentionally excluded from the current implementation |

## 1. Original Study Data Specifications

| Parameter | Specification |
|---|---|
| Sequencing type | Whole-Genome Sequencing (WGS) |
| Sequencing strategy | Paired-end |
| Sample type | Matched Tumor–Normal (T–N) |
| Read length | 150 bp |
| Sequencing coverage | ≥60× |

## 2. Alignment

| Tool / Method | Purpose | Status | Notes |
|---|---|---|---|
| BWA-MEM2 | Alignment of sequencing reads to the reference genome | 🟢 Completed | |

## 3. WGS Processing

| Tool / Method | Purpose | Status | Notes |
|---|---|---|---|
| GATK4 MarkDuplicates | Identification and marking of duplicate reads | 🟢 Completed  | |
| GATK4 ApplyBQSR | Base quality score recalibration | 🟢 Completed | recalibraties BQ based on table from *BaseRecalibrator* which generates a recalibration table based on various covariates. The default covariates are read group, reported quality score, machine cycle, and nucleotide context. |
| Mutect2 | Somatic SNV and small indel detection | 🟢 Completed  | Somatic SNV and small indel calling using Mutect2 in matched tumor–normal mode. |
| GATK HaplotypeCaller | Germline variant calling | ❓ To be confirmed | Main manuscript cites Poplin et al. (reference 37), which describes HaplotypeCaller. Its specific use is not explicitly established in the supplementary methodology. |
| GATK4 CreateSomaticPanelOfNormals | Generation of Panel of Normals (PoN) | ⚪ Skipped | Panel of Normals and gnomAD germline resources were omitted in the initial technical implementation due to limitations of the test dataset. needs more than one Normal sample.|
| GATK4 FilterMutectCalls | Filtering of somatic variant calls | 🟢 Completed  |The authors report a TLOD threshold of 5.3. In modern GATK4, FilterMutectCalls uses an adaptive filtering strategy, and the Mutect2 emission LOD threshold is distinct from the final filtering decision. |
| bcftools | Extraction of PASS variants with at least 10× coverage in both tumor and normal samples | 🟢 Completed | |
| VEP | Variant annotation | 🟢 Completed | used bed for targets, but can be modified in the final pipeline. |
| FACETS | Allele-specific copy number analysis | 🟢 Completed | |
| GISTIC | Identification of recurrent copy number alterations | ⬜ Pending | |
| Manta | Structural variant (SV) detection | ⬜ Pending | |
| maftools | Mutation analysis, visualization, and comparisons | ⬜ Pending | |

## 4. Genomic Scar Scoring and Phylogenetic Tree Reconstruction

| Tool / Method | Purpose | Status | Notes |
|---|---|---|---|
| scarHRD | Genomic scar scoring and homologous recombination deficiency (HRD) assessment | ⬜ Pending | |
| SNV-based phylogenetic trees | Reconstruction of tumor evolutionary relationships, accounting for tumor purity and mutation clonality | ⬜ Pending | |
| Expectation-maximization (EM) algorithm | Estimation of mutation clonality based on variant allele frequencies (VAFs) | ⬜ Pending | |
| QuantumClone | Analysis of clustered mutations across different disease stages | ⬜ Pending | |
| ClonEvol | Reconstruction and visualization of clonal evolution | ⬜ Pending | |

## 5. SNV, SV, and CNA Signature Analysis

| Tool / Method | Purpose | Status | Notes |
|---|---|---|---|
| sigminer | Extraction and analysis of SNV and SV signatures | ⬜ Pending | |
| SigProfilerExtractor | Extraction of copy number alteration (CNA) signatures | ⬜ Pending | |

## 6. Classification Model

A genomic risk score was developed in the reference publication to distinguish between two groups of patients with Smoldering Multiple Myeloma (SMM):

- **Progressors**: Patients who progress to Multiple Myeloma (MM).
- **Non-progressors**: Patients without observed progression during follow-up.

The risk score comprises five genomic features:

| No. | Genomic feature |
|---|---|
| 1 | Gain of chromosome arm 1q (gain1q) |
| 2 | *NRAS* mutation |
| 3 | Chromosome 8 copy number alterations |
| 4 | Genomic Scar Score (GSS) > 5.5 |
| 5 | Focal deletion (>9.3 Mb) |

| Tool / Method | Purpose | Status | Notes |
|---|---|---|---|
| Genomic risk score | Classification of SMM progressors and non-progressors | ⬜ Pending | |

## 7. Comparison of Cancer Cell Fraction (CCF) Distributions

| Tool / Method | Purpose | Status | Notes |
|---|---|---|---|
| Custom R scripts | Comparison of cancer cell fraction (CCF) distributions | ⬜ Pending | |

## 8. Statistical Analysis and Visualization

| Tool / Method | Purpose | Status | Notes |
|---|---|---|---|
| Custom R scripts | Statistical analysis, comparative analyses, and visualization of results | ⬜ Pending | |

---

## Reference Publication

The analysis pipeline described in this repository is based on the methodology presented in the following publication:

> Samur, A. A., Corre, J., Talluri, S., et al. (2026).
> **Genomically Smoldering Multiple Myeloma Is Not a Distinct Entity But a Collection of Monoclonal Gammopathy of Undetermined Significance or Multiple Myeloma.**
> *Journal of Clinical Oncology*, 44(4), 321–334.

- **DOI:** [10.1200/JCO-25-00289](https://doi.org/10.1200/JCO-25-00289)
- **PubMed:** [PMID: 41380103](https://pubmed.ncbi.nlm.nih.gov/41380103/)
- **Full text:** [PubMed Central](https://pmc.ncbi.nlm.nih.gov/articles/PMC13267264/)

This repository aims to reproduce the computational workflow described in the publication, focusing on genomic characterization, clonal evolution, mutational signature analysis, and genomic risk stratification of patients with Smoldering Multiple Myeloma (SMM).

## Dataset for Pipeline Development and Testing

For the development, implementation, and testing of the analysis pipeline, a publicly available dataset from the Galaxy Training Network is used.

> Maier, W. (2019). **Training data for 'Somatic variant calling' tutorial (Galaxy Training Material)** (Version v2). Zenodo.

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.2582555.svg)](https://doi.org/10.5281/zenodo.2582555)

- **Data source:** [Zenodo](https://zenodo.org/records/2582555)
- **DOI:** [10.5281/zenodo.2582555](https://doi.org/10.5281/zenodo.2582555)

## Scope and Limitations

The primary objective of this repository is to reproduce and implement the computational workflow described in the reference publication using publicly available sequencing data.

The dataset used for pipeline development and testing differs from the original study dataset. Therefore, the focus is on the technical implementation, execution, and interoperability of the individual analysis tools rather than the reproduction of the original biological findings or clinical conclusions.

The implementation status of each tool or method is documented in the corresponding section and will be updated as development progresses.
