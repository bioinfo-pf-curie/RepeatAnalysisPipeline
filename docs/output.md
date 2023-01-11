# Outputs

This document describes the output produced by the pipeline. Most of the plots are taken from the MultiQC report, which summarises results at the end of the pipeline.

## Pipeline overview

The pipeline is built using [Nextflow](https://www.nextflow.io/)
and processes the data using the steps presented in the main README file.  
Briefly, its goal is to process Pacbio data for repeats analysis. It is based on the Pacbio tools.

The directories listed below will be created in the output directory after the pipeline has finished. 

## Sequencing quality and demultiplexing

### hifi

For the sequel IIe users, the pipeline will extract hifi reads in `bam` unmapped format and export them in the result folder.

**Output directory: `hifi/`**

### CCS calling

For older version of the pacbio sequencers, the pipeline will extract the CCS reads from the subreads.  
Of note the CCS calling is a time and memory consuming step.  
The final CCS reads will be merged and saved in the output folder.

**Output directory: `ccs/`**

### ccsReport

The hifi or css reads will then be checked for quality using the `ccsReport.py` script.  
Graphical ouputs with read lengths and number of passes will be generated

**Output directory: `ccsReport/`**

### Demultiplexing

demultiplexing is then performed with `limma` using the list of barcodes provided in the parameters.  
For each barcodes, an individual `bam`, `bam.pbi` and `.consensusreadset.xml` file will be generated. 

**Output directory: `demultiplexing/`**

### Trimming

Reads will then be trimmed to remove the primer sequences using the `limma` tool.
The final reads will then be stored with a few statistical values. Only the `forward-reverse` reads will be considered.

**Output directory: `lima_primers/`**


## Read mapping

### Alignment on reference genome

Reads will then be aligned on the reference genome using `pbmm2Align`.  
Mapped file (`.bam`) with `.bam.bai` and `bam.pbi` index files are stored in the results folder.

**Output directory: `mapping/`**

### Subset of reads

Usually, all reads are not required for repeats analysis. By default the pipeline will thus subset the `bam` file and choose 10000 reads (use `--subset` to modifiy this value).

**Output directory: `subset/`**

## Repeats Analysis Tools

Finaly, the repeats Analysis Tools from pacbio will be run on the subset of aligned data.
All results will be available in the output folder

**Output directory: `repeatAnalysisTools/`
