# RepeatAnalysisPipeline

Pipeline for Repeat Analyis from PacBio long read data.

[![Nextflow](https://img.shields.io/badge/nextflow-%E2%89%A519.10.0-brightgreen.svg)](https://www.nextflow.io/)
[![Install with conda](https://img.shields.io/badge/install%20with-conda-brightgreen.svg)](https://conda.anaconda.org/anaconda)
[![Singularity Container available](https://img.shields.io/badge/singularity-available-7E4C74.svg)](https://singularity.lbl.gov/)
[![Docker Container available](https://img.shields.io/badge/docker-available-003399.svg)](https://www.docker.com/)

## Introduction

The Pacbio repeat analysis pipeline has been  developped to assess the expansions of repeated CTG triplets in Pacbio data.
It is based on the [Pacbio repeat analysis tools](https://github.com/PacificBiosciences/apps-scripts/tree/master/RepeatAnalysisTools).

## Pipeline summary

1. CCS / HiFi : Generate CCS or extractHiFi if they are generated on the instrument Sequel IIe  ([`CCS`](https://github.com/PacificBiosciences/ccs)) / ([`extracthifi`](https://github.com/PacificBiosciences/extracthifi))
2. Demultiplexing ([`lima`](https://lima.how/))
3. Primers cleaning ([`lima`](https://lima.how/))
3. Alignment ([`Minimap2`](https://github.com/lh3/minimap2)) / ([`pbmm2`](https://github.com/PacificBiosciences/pbmm2))
4. Repeat analysis tools ([`pacbioRAT`](https://github.com/PacificBiosciences/apps-scripts/tree/master/RepeatAnalysisTools))

### Quick help

```bash
N E X T F L O W  ~  version 21.10.6
Launching `main.nf` [spontaneous_ramanujan] - revision: 8744e8c756
------------------------------------------------------------------------

______          _     _        ______                      _       
| ___ \        | |   (_)       | ___ \                    | |      
| |_/ /_ _  ___| |__  _  ___   | |_/ /___ _ __   ___  __ _| |_ ___ 
|  __/ _` |/ __| '_ \| |/ _ \  |    // _ \ '_ \ / _ \/ _` | __/ __|
| | | (_| | (__| |_) | | (_) | | |\ \  __/ |_) |  __/ (_| | |_\__ \
\_|  \__,_|\___|_.__/|_|\___/  \_| \_\___| .__/ \___|\__,_|\__|___/
                                         | |                       
                                         |_|                       
                           v1.0.0
-------------------------------------------------------------------------
-------------------------------------------------------------------------

Usage:
	
The typical command for running the pipeline is as follows:
		
nextflow run main.nf --samplePlan PATH --genome STRING --genomeAnnotationPath PATH --profile STRING
			
MANDATORY ARGUMENTS:
  --genome               STRING                                                                            Name of the reference genome.
  --genomeAnnotationPath PATH                                                                              Path to genome annotations folder
  --profile              STRING [conda, cluster, docker, multiconda, conda, path, multipath, singularity]  Configuration profile to use. Can use  multiple (comma separated).
  --samplePlan           PATH                                                                              Path to sample plan (csv format) with raw reads

INPUTS:
  --barcodes PATH      Path to fasta or barcodeset file for demultiplexing
  --bed      PATH      Path to BED file with genomic coordinates
  --hifi               Specify that reads were generated with Sequel IIe
  --nbChunks INTEGER   Parallelize CCS via chunk.
  --primers  PATH      Path to fasta file with the list of primers to remove
  --subset   INTEGER   Number of reads to subset before running pacbioRAT

OTHER OPTIONS:
  --outDir PATH   The output directory where the results will be saved

=======================================================
Available Profiles
  -profile test                        Run the test dataset
  -profile conda                       Build a new conda environment before running the pipeline. Use `--condaCacheDir` to define the conda cache path
  -profile multiconda                  Build a new conda environment per process before running the pipeline. Use `--condaCacheDir` to define the conda cache path
  -profile path                        Use the installation path defined for all tools. Use `--globalPath` to define the insallation path
  -profile multipath                   Use the installation paths defined for each tool. Use `--globalPath` to define the insallation path
  -profile docker                      Use the Docker images for each process
  -profile singularity                 Use the Singularity images for each process. Use `--singularityPath` to define the insallation path
  -profile cluster                     Run the workflow on the cluster, instead of locally
  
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

This pipeline has been set up and written by the sequencing facility and the bioinformatics platform of the Institut Curie (Tina Alaeitabar, Elodie Chapeaublanc, Sonia Lameiras, Ismail Jamail, Sylvain Baulande, Nicolas.Servant)

## Contacts

For any question, bug or suggestion, please use the issue system or contact the bioinformatics core facility.
