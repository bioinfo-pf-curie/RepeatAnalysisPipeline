# RepeatAnalysisPipeline

Pipeline for Repeat Analyis from PacBio long read like in DM1 Project.
Based on PacBioIsoSeq3 (https://gitlab.curie.fr/data-analysis/pacbioisoseq3) and DM1_repeat (https://gitlab.curie.fr/bba-analysis/dm1_repeat) writting by @talaeita

[![Nextflow](https://img.shields.io/badge/nextflow-%E2%89%A519.10.0-brightgreen.svg)](https://www.nextflow.io/)
[![Install with](https://anaconda.org/anaconda/conda-build/badges/installer/conda.svg)](https://conda.anaconda.org/anaconda)
[![Singularity Container available](https://img.shields.io/badge/singularity-available-7E4C74.svg)](https://singularity.lbl.gov/)
[![Docker Container available](https://img.shields.io/badge/docker-available-003399.svg)](https://www.docker.com/)

## Introduction

Aim : writting a previous analysis in DM1_repeat in pipeline format according to nextflow-template with dsl 2 and geniac

Pipeline developped to assess the expansions of repeated CTG triplets in Steinert's myotonic dystrophy (DM1: neuromuscular disease).

## Pipeline summary

According to PacBio [`RepeatAnalysisTools`](https://github.com/PacificBiosciences/apps-scripts/tree/master/RepeatAnalysisTools) and previous analysis maded by @talaeita, this pipeline contains 3 steps :
1. CCS / HiFi : Generate CCS or extractHiFi if they are generated on the instrument Sequel IIe  ([`CCS`](https://github.com/PacificBiosciences/ccs)) / ([`extracthifi`](https://github.com/PacificBiosciences/extracthifi))
2. Demultiplexing ([`lima`](https://lima.how/))
3. Alignment ([`Minimap2`](https://github.com/lh3/minimap2)) / ([`pbmm2`](https://github.com/PacificBiosciences/pbmm2))
4. Make report with results ([`MakeReport.sh`](https://github.com/PacificBiosciences/apps-scripts/tree/master/RepeatAnalysisTools))

### Quick help

```bash
nextflow run main.nf --help
N E X T F L O W  ~  version 19.10.0
Launching `main.nf` [stupefied_darwin] - revision: aa905ab621
=======================================================

Usage:

=========================================================
    Mandatory arguments:
        --samplePlan 'SAMPLEPLAN'       Path to sample plan input file (cannot be used with --reads)
        --genome [str]                  Name of genome reference. See the '--genomeAnnotationPath' to defined the annotations path
        --genomeAnnotationPath [dir]    Path to genome annotation folder
        -profile PROFILE                Configuration profile to use test/conda/singularity/cluster (see below)

====================================
    Circular Consensus Sequence (CCS):
        --nbChunks [int]                Parallelize CCS via chunk.
====================================
    Primer removal:
        --barcodeFirstLima   'BARCODESET'        Path to fasta or barcodeset file for First Lima step
        --barcodeSecondLima  'BARCODESET'        Path to fasta or barcodeset file for Second Lima step        
====================================
    Other options:
        --outDir 'PATH'                 The output directory where the results will be saved
        --metadata 'FILE'               Add metadata file for multiQC report
        -name 'NAME'                    Name for the pipeline run. If not specified, Nextflow will automatically generate a random mnemonic
====================================                                 
    Skip options:
        --do_extractHifi                Do automatic HiFi reads generation with Sequel IIe

====================================
    Available Profiles
        -profile test                   Set up the test dataset
        -profile conda                  Build a new conda environment before running the pipeline
        -profile multiconda             Build a new conda environment per process before running the pipeline.
                                        Use `--condaCacheDir` to define the conda cache path.

        -profile condaPath              Use a pre-build conda environment already installed on our cluster
        -profile docker                 Use the Docker images for each process
        -profile singularity            Use the Singularity images for each process
        -profile cluster                Run the workflow on the cluster, instead of locally
=======================================================


```
### Quick run

The pipeline can be run on any infrastructure from a list of input files or from a sample plan as follows:

#### Run the pipeline on a test dataset

See the file `conf/test.config` to set your test dataset.

```bash
nextflow run main.nf -profile test,conda

```

#### Run the pipeline from a `sample plan` and a `design` file

```bash
nextflow run main.nf --samplePlan mySamplePlan.csv --genome 'hg19' --genomeAnnotationPath /my/annotation/path --outDir /my/output/dir

```

#### Run the pipeline on a cluster

```
echo "nextflow run main.nf --samplePlan MY_SAMPLE_PLAN --genome 'hg19' --outDir MY_OUTPUT_DIR -profile singularity,cluster"  | qsub -N RepeatAnalysis
```

### Defining the '-profile'

By default (whithout any profile), Nextflow excutes the pipeline locally, expecting that all tools are available from your `PATH` environment variable.

In addition, several Nextflow profiles are available that allow:
* the use of [conda](https://docs.conda.io) or containers instead of a local installation,
* the submission of the pipeline on a cluster instead of on a local architecture.

The description of each profile is available on the help message (see above).

Here are a few examples to set the profile options:

#### Run the pipeline locally, using a global environment where all tools are installed (build by conda for instance)
```bash
-profile path --globalPath /my/path/to/bioinformatics/tools
```

#### Run the pipeline on the cluster, using the Singularity containers
```bash
-profile cluster,singularity --singularityPath /my/path/to/singularity/containers
```

#### Run the pipeline on the cluster, building a new conda environment
```bash
-profile cluster,conda --condaCacheDir /my/path/to/condaCacheDir

```

For details about the different profiles available, see [Profiles](docs/profiles.md).

### Sample plan

A sample plan is a csv file (comma separated) that lists all the samples with a biological IDs.
The sample plan is expected to contain the following fields (with no header):

```
SAMPLE_ID,SAMPLE_NAME,path/to/R1/fastq/file,path/to/R2/fastq/file (for paired-end only)
```

### Genome annotations

The pipeline does not provide any genomic annotations but expects them to be already available on your system. The path to the genomic annotations can be set with the `--genomeAnnotationPath` option as follows:

```bash
nextflow run main.nf --samplePlan mySamplePlan.csv --design myDesign.csv --genome 'hg19' --genomeAnnotationPath /my/annotation/path --outDir /my/output/dir

```

For more details see  [Reference genomes](docs/referenceGenomes.md).

## Full Documentation

1. [Installation](docs/installation.md)
2. [Geniac](docs/geniac.md)
3. [Reference genomes](docs/referenceGenomes.md)
4. [Running the pipeline](docs/usage.md)
5. [Output and how to interpret the results](docs/output.md)
6. [Troubleshooting](docs/troubleshooting.md)

## Credits

This pipeline has been set up and written by the sequencing facility and the bioinformatics platform of the Institut Curie (Tina.Alaeitabar, Sonia.Lameiras, Sylvain.Baulande, Nicolas.Servant, Elodie Chapeaublanc, Philippe Hupé)

## Contacts

For any question, bug or suggestion, please use the issue system or contact the bioinformatics core facility.
