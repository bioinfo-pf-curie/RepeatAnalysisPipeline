/**************************************
 *  Mapping
 * Code from qsub_mapping_after_sec_lima in gitlab dm1_repeat BBA
*/

/*

Tina file :
qsub_mapping_after_sec_lima.sh

#!/bin/bash
#PBS -l nodes=1:ppn=4,mem=50gb,walltime=1000:00:00
#PBS -M tina.alaeitabar@gmail.com
#PBS -m ae
#PBS -j eo
#PBS -N mapping
#PBS -q batch
#PBS -V
#PBS -t 1



mkdir mapping_after_sec_lima
tools_Path="apps-scripts"
ref_fasta="<ref>"
array=($(ls sec-lima/sec.demux.*.CCS.*--*.bam))
#echo ${array[@]}
for x in "${array[@]}";do
echo "$x"
Sample_Name=`basename ${x}| sed -e 's/.bam//'|sed -e 's/demux.//'|sed -e 's/.CCS//'`
#cmd="${tools_Path}/RepeatAnalysisTools/pbmm2_extension.sh ${ref_fasta} "$x" mapping_hg38/${Sample_Name}.mapped.ccs.bam"
cmd="${tools_Path}/RepeatAnalysisTools/pbmm2_extension.sh ${ref_fasta} "$x" mapping_after_sec_lima/${Sample_Name}.mapped.ccs.bam"


echo $cmd
eval "$cmd"
done


*/

process mapping {
//    label 'mapping' car error 137 - conda env create --prefix /data/users/echapeau/conda-cache-nextflow/mapping-7dc5f69b19c6c2ce22f821b956d80fe5
    conda '/data/kdi_prod/.kdi/project_workspace_0/1420/acl/02.00/test_nf_pipeline/env_conda/mapping'
    label 'lowCpu'
    label 'extraMem'


    input:
    tuple val(meta), path(bam)
    file(ref_fasta)

    output:
    tuple val(meta), path("*.{bam,bai}"), emit: bam_bai_after_mapping


  //  script:
  //

  /*

      reference="/data/annotations/pipelines/Human/hg38/genome/hg38.fa"
      cmd="pbmm2_extension.sh ${reference} '$x' ${Sample_Name}.mapped.ccs.bam"
      */

    shell :
    '''
    array=($(ls !{params.outDir}second_lima/sec.demux.*.CCS.*--*.bam))
    #echo ${array[@]}
    for x in "${array[@]}";do
      echo "$x"
      Sample_Name=`basename ${x}| sed -e 's/.bam//'|sed -e 's/demux.//'|sed -e 's/.CCS//'`
      cmd="pbmm2_extension.sh !{ref_fasta} '$x' ${Sample_Name}.mapped.ccs.bam"
      echo $cmd
      eval $cmd
    done
    '''
  }
