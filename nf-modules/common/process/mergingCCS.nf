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

/*
readlink -f ${params.outDir}CCS/${prefix}.*.ccs.bam > list_bamfile.fofn
echo "mergeCCS for $name with pbmerge"
pbmerge -o ${prefix}_merged.ccs.bam list_bamfile.fofn
echo "create index with pbindex"
pbindex ${prefix}_merged.ccs.bam
echo "done"

*/

// Remarks : pbindex build automatically with pbmerge

process mergingCCS {
  //tag "${meta.id}"
  //label 'ccs'
  conda '/data/kdi_prod/.kdi/project_workspace_0/1420/acl/02.00/test_nf_pipeline/env_conda/ccs'
  label 'medCpu'
  label 'medMem'

  input:
    tuple val(meta),path(bams)
    tuple val(meta),path(xml)

  output:
    tuple val(meta),path("*.ccs.{bam,bam.pbi}"), emit : bam_after_mergeCCS

  when:
    !params.do_extractHifi

  script:

  """
  echo "mergeCCS for ${meta.id} with pbmerge"
  pbmerge -o ${meta.prefix}_merged.ccs.bam ${params.outDir}CCS/${meta.prefix}.*.ccs.bam
  echo "create index with pbindex"
  echo "done"
  """
}
