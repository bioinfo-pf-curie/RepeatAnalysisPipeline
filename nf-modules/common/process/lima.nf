/**************************************
 * Lima
 * Which parameters to use?????? Tina used several without explanation... see folder /data/kdi_prod/project_result/1420/01.00/ and all qsub_lima.sh ...
 * parameters used : qsub_lima in gitlab dm1_repeat BBA
 * Second question : why two lima step ? see folder /data/kdi_prod/project_result/1420/01.00/ and qsub_lima_sec.sh --> because two barcode file ?
*/

/*

Tina file :
qsub_lima.sh

#!/bin/bash
#PBS -l nodes=1:ppn=8,mem=10gb,walltime=1000:00:00
#PBS -M tina.alaeitabar@gmail.com
#PBS -m ae
#PBS -j eo
#PBS -N lima
#PBS -q dev
#PBS -V
#PBS -t 1

export PATH=/bioinfo/local/build/Centos/miniconda/miniconda3-4.7.12/bin:$PATH
source activate ~/work/envs_conda/test26_isoseq3
cd /data/kdi_prod/project_result/1420/01.00/NGS21-3896

prefix="m64155e_211218_054309"
barcode="/data/kdi_prod/project_result/1420/01.00/NGS19-2288/ref/Sequel_RSII_96_barcodes_v1.fasta"

#barcode="barcodes_Stephanie.fasta"
### send by David
##barcode="/data/kdi_prod/project_result/1420/01.00/NGS21-3621/ref/barcodes_lima.fasta"


mkdir lima_0
lima --ccs --same --split-bam-named --peek-guess CCS/${prefix}.ccs.bam ${barcode} lima_0/demux.${prefix}.CCS.bam
mkdir lima_1
lima --ccs --same --split-bam-named --peek-guess --guess 65 --min-score 80 --min-ref-span 0.5 --min-scoring-regions 2 CCS/${prefix}.ccs.bam ${barcode} lima_1/demux.${prefix}.CCS.bam
mkdir lima_2
lima --ccs --same --split-bam-named --peek-guess --guess 70 --min-score 80 --min-ref-span 0.8 --min-scoring-regions 2 CCS/${prefix}.ccs.bam ${barcode} lima_2/demux.${prefix}.CCS.bam
mkdir lima_3
lima --ccs --same --split-bam-named --peek-guess --guess 90 --min-score 90 --min-ref-span 0.8 --min-scoring-regions 2 CCS/${prefix}.ccs.bam ${barcode} lima_3/demux.${prefix}.CCS.bam
mkdir lima_4
lima --ccs --same --split-bam-named --peek-guess --guess 90 --min-score 80 --min-ref-span 0.8 --min-scoring-regions 2 CCS/${prefix}.ccs.bam ${barcode} lima_4/demux.${prefix}.CCS.bam
mkdir lima_5
lima --ccs --same --split-bam-named --peek-guess --guess 90 --min-score 70 --min-ref-span 0.8 --min-scoring-regions 2 CCS/${prefix}.ccs.bam ${barcode} lima_5/demux.${prefix}.CCS.bam
mkdir lima_6
lima --ccs --same --split-bam-named --peek-guess --guess 90 --min-score 80 --min-ref-span 0.5 --min-scoring-regions 2 CCS/${prefix}.ccs.bam ${barcode} lima_6/demux.${prefix}.CCS.bam
mkdir lima_7 ##good
lima --ccs --same --split-bam-named --peek-guess --guess 90 --min-score 50 --min-ref-span 0.5 --min-scoring-regions 2 CCS/${prefix}.ccs.bam ${barcode} lima_7/demux.${prefix}.CCS.bam
mkdir lima_8
lima --ccs --same --split-bam-named --peek-guess --guess 50 --min-score 50 --min-ref-span 0.8 --min-scoring-regions 2 CCS/${prefix}.ccs.bam ${barcode} lima_8/demux.${prefix}.CCS.bam
mkdir lima_9
lima --ccs --same --split-bam-named --peek-guess --guess 60 --min-score 50 --min-ref-span 0.8 --min-scoring-regions 2 CCS/${prefix}.ccs.bam ${barcode} lima_9/demux.${prefix}.CCS.bam
mkdir lima_10
lima --ccs --same --split-bam-named --peek-guess --guess 60 --min-score 50 --min-ref-span 0.8 --min-scoring-regions 2 CCS/${prefix}.ccs.bam ${barcode} lima_10/demux.${prefix}.CCS.bam
mkdir lima_11 #good
lima --ccs --same --split-bam-named --peek-guess --guess 60 --min-score 50 --min-ref-span 0.5 --min-scoring-regions 2 CCS/${prefix}.ccs.bam ${barcode} lima_11/demux.${prefix}.CCS.bam
mkdir lima_12
lima --ccs --same --split-bam-named --peek-guess --guess 65 --min-score 60 --min-ref-span 0.5 --min-scoring-regions 2 CCS/${prefix}.ccs.bam ${barcode} lima_12/demux.${prefix}.CCS.bam
mkdir lima_13
lima --ccs --split-bam-named --peek-guess --guess 65 --min-score 80 --min-ref-span 0.8 --min-scoring-regions 2  CCS/${prefix}.ccs.bam ${barcode} lima_13/demux.${prefix}.CCS.bam
mkdir lima_14
lima --ccs --same --split-bam-named --peek-guess --guess 60 --min-score 50 --min-ref-span 0.8 --min-scoring-regions 2 CCS/${prefix}.ccs.bam ${barcode} lima_14/demux.${prefix}.CCS.bam
mkdir lima_15
lima --ccs --same --split-bam-named --peek-guess --guess  1 CCS/${prefix}.ccs.bam ${barcode} lima_15/demux.${prefix}.CCS.bam
mkdir lima_16
lima --ccs --same --split-bam-named --peek-guess --guess 70 --min-score 90 --min-ref-span 0.8 --min-scoring-regions 2 CCS/${prefix}.ccs.bam ${barcode} lima_16/demux.${prefix}.CCS.bam

*/

process removePrimers {
    label 'lima'
//    conda '/data/kdi_prod/.kdi/project_workspace_0/1420/acl/02.00/test_nf_pipeline/env_conda/lima'
    label 'medCpu'
    label 'minMem'


    input:
    tuple val(meta), path(ccs)
    file(barcode)

    output:
    tuple val(meta), path("*.{bam,pbi}"), emit: bam_pbi_after_lima
    tuple val(meta), path("*.consensusreadset.xml"), emit: xml_after_lima
    tuple val(meta),path ("*.{json,lima.*}"), emit : files_after_lima

    script:
    /*lima --ccs --same --split-bam-named --peek-guess --guess 65 --min-score 80 --min-ref-span 0.5 --min-scoring-regions 2 CCS/${prefix}.ccs.bam ${barcode} lima_1/demux.${prefix}.CCS.bam */

    """
    lima --ccs \
         --same \
         --split-bam-named \
         --peek-guess \
         --guess 65 \
         --min-score 80 \
         --min-ref-span 0.5 \
         --min-scoring-regions 2\
         ${params.outDir}mergeCCS/${meta.prefix}_merged.ccs.bam\
         $barcode \
         demux.${meta.prefix}.CCS.bam
    """
  }
