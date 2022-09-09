/*
 * *************************************************************************
 * Mapping
 * Code from qsub_mapping_after_sec_lima in gitlab BBA/dm1_repeat
 * *************************************************************************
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
  label 'mapping'
  //conda '/data/kdi_prod/.kdi/project_workspace_0/1420/acl/02.00/test_nf_pipeline/env_conda/mapping'
  label 'lowCpu'
  label 'extraMem'

  input:
  tuple val(meta), path(bam)
  file(fasta)

  output:
  tuple val(meta), path("*.{bam,bai}"), emit: bam

  script:
  prefix = task.ext.prefix ?: meta.prefix
  """
  pbmm2_extension.sh ${fasta} ${bam} ${prefix}.mapped.ccs.bam
  """
}
