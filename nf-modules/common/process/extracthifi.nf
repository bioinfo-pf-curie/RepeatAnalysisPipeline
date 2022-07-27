/*
 * extract HIFI
*/

process extracthifi {
//  label 'extracthifi'
  conda '/data/kdi_prod/.kdi/project_workspace_0/1420/acl/02.00/test_nf_pipeline/env_conda/extracthifi'
  label 'medCpu'
  label 'medMem'


  input:
//  tuple val(name), file(consensusreadset), file(reads), file(reads_pbi) from extracthifiCh
  tuple val(meta),path(inputDir)

  output:
//  tuple val(name),file("*.ccs.{bam,bai}") into input_hifiReportCh, input_LimaCh
    tuple val(meta),path("*.ccs.{bam,bai}"), emit : bam_after_extracthifi

  when:
  params.do_extractHifi

  script:
/*
  """
  echo "ExtractHifi for $name"
  reads=`find -L ./ -name "*reads.bam"`
  extracthifi ${reads} ${name}.hifi.bam -j ${task.cpus}
  samtools sort ${name}.hifi.bam --threads 4 > ${name}.ccs.bam
  samtools index ${name}.ccs.bam
  """

  */

  """
  echo "ExtractHifi for ${meta.id} ${meta.prefix}"

  """
}
