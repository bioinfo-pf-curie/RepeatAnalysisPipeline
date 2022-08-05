/*
 * *************************************************************************
 * selectionSeq
 * Code from select_seq.sh in gitlab BBA/dm1_repeat
 * *************************************************************************
*/

/*

Tina file :
select_seq.sh

#!/bin/bash
#PBS -l nodes=1:ppn=4,mem=10gb,walltime=1000:00:00
#PBS -M tina.alaeitabar@gmail.com
#PBS -m ae
#PBS -j eo
#PBS -N bamsiene
#PBS -q dev
#PBS -V
#PBS -t 1


### for select 100000 seq randomly from pacbio bam file I can use this command:
### Normaly only 10,000 eads is enough for repeatanalysis . So I can choose them from subreads after lima/sec-lima or mapping.


Path_Tools="/bioinfo/local/build/pacbio-smrtlink/app_v4.0/smrtcmds/bin"


mkdir select_seq

array=($(ls mapping_hg38_base/*.bam))
#echo ${array[@]}
for x in "${array[@]}";do
echo "$x"
Sample_Name=`basename ${x}| sed -e 's/.bam//'|sed -e 's/sec.demux.//'|sed -e 's/.CCS//'`
cmd="${Path_Tools}/pbindex $"x""
echo $cmd
eval $cmd
cmd="${Path_Tools}/bamsieve -n 10000 "$x" select_seq/select_${Sample_Name}.mapped.ccs.bam"
echo $cmd
eval "$cmd"
done


*/

process selectionSeq {
//    label 'selectionSeq'
    conda '/data/kdi_prod/.kdi/project_workspace_0/1420/acl/02.00/test_nf_pipeline/env_conda/selectionSeq'
    label 'lowCpu'
    label 'medMem'


    input:
    tuple val(meta), path(bam)

    output:
    tuple val(meta), path("*.{bam,bam.pbi}"), emit: bam_bai_after_selectionSeq


  //  script:

    shell :
    '''
    array=($(ls !{params.outDir}mapping/*.bam))
    for x in "${array[@]}";do
      Sample_Name=`basename ${x}| sed -e 's/.bam//'|sed -e 's/sec.//'`
      cmd="pbindex $x"
      echo $cmd
      eval $cmd
      cmd="bamsieve -n 10000 "$x" ${Sample_Name}.selected.bam"
      echo $cmd
      eval "$cmd"
    done
    '''
  }
