/*
 * merging CCS if callingCCS with chunks
*/


/*
  qsub_mergeccs.sh

  cd /data/kdi_prod/project_result/1420/01.00/NGS21-3896
  prefix="m64155e_211218_054309"
  export PATH=/bioinfo/local/build/Centos/miniconda/miniconda3-4.7.10/bin:$PATH
  source activate ~/work/envs_conda/test26_isoseq3
  pbmerge -o CCS/${prefix}.ccs.bam CCS/${prefix}.*.ccs.bam
  pbindex CCS/${prefix}.ccs.bam
*/


process mergingCCS {
  //tag "${meta.id}"
  //label 'ccs'
  conda '/data/kdi_prod/.kdi/project_workspace_0/1420/acl/02.00/test_nf_pipeline/env_conda/ccs'
  label 'medCpu'
  label 'medMem'

  input:

  tuple val(name), path(inputDir), val(prefix)
  tuple val(name), path(bams)

  output:

  tuple val(name),path("*.ccs.{bam,pbi}"), emit : bam_after_mergeCCS

  script:

  """
  echo "mergeCCS for $name with pbmerge"
  pbmerge -o CCS/${prefix}.ccs.bam CCS/${prefix}.*.ccs.bam
  echo "build new index for $name with pbindex"
  pbindex CCS/${prefix}.ccs.bam
  """
}
