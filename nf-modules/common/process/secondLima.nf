/**************************************
 *  Second Lima
 * Code from qsub_lima in gitlab dm1_repeat BBA
 * Second question : why two lima step ? see folder /data/kdi_prod/project_result/1420/01.00/ and qsub_lima_sec.sh --> because two barcode file ?
*/

/*

Tina file :
qsub_lima_sec.sh

#!/bin/bash
#PBS -l nodes=1:ppn=8,mem=20gb,walltime=1000:00:00
#PBS -M tina.alaeitabar@gmail.com
#PBS -m ae
#PBS -j eo
#PBS -N lima_sec
#PBS -q dev
#PBS -V
#PBS -t 1

prefix="<name>"

mkdir sec-lima

array=($(ls lima/demux.${prefix}.CCS.*.bam))

echo ${array[@]}
for x in "${array[@]}";do
echo "$x"
Sample_Name=`basename ${x}| sed -e 's/.bam//'|sed -e 's/demux.//'|sed -e 's/.CCS//'`
echo "${Sample_Name}"
cmd="/bioinfo/local/build/pacbio-smrtlink/app_v4.0/current/smrtcmds/bin/lima --ccs --split-bam-named --peek-guess "$x" second_barcodes_lima.fasta sec-lima/sec.demux.${Sample_Name}.CCS.bam"
echo $cmd
eval $cmd
done



*/

process secondLima {
    label 'lima'
//    conda '/data/kdi_prod/.kdi/project_workspace_0/1420/acl/02.00/test_nf_pipeline/env_conda/lima'
    label 'medCpu'
    label 'minMem'


    input:
    tuple val(meta), path(ccs)
    file(barcode)

    output:
    tuple val(meta), path("*.{bam,pbi}"), emit: bam_pbi_after_second_lima
    tuple val(meta), path("*.consensusreadset.xml"), emit: xml_after_second_lima
    tuple val(meta),path ("*.{json,lima.*}"), emit : files_after_second_lima

  //  script:
    shell :
    '''
    array=($(ls !{params.outDir}lima/demux.!{meta.prefix}.CCS.*.bam))
    echo ${array[@]}
    for x in "${array[@]}";do
      echo "$x"
      Sample_Name=`basename ${x}| sed -e 's/.bam//'|sed -e 's/demux.//'|sed -e 's/.CCS//'`
      echo "${Sample_Name}"
      cmd="lima --ccs \
      --split-bam-named \
      --peek-guess \
      '$x' \
      !{barcode} \
      sec.demux.${Sample_Name}.CCS.bam"
      echo $cmd
      eval $cmd
    done
    '''
  }
