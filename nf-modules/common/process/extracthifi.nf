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
    tuple val(meta),path("*.ccs.{bam,bam.bai}"), emit : bam_after_extracthifi

  when:
  params.do_extractHifi

  script:

//  extracthifi \$readsbamFile ${meta.prefix}.hifi.bam -j ${task.cpus} --> extracthifi ERROR: [pbcopper] command line parser ERROR: unknown option 'j'

  """
  echo "ExtractHifi for ${meta.id} ${meta.prefix}"
  readsbamFile=`find -L ./ -name "*.reads.bam"`
  echo " reads bam file: \$readsbamFile"
  extracthifi \$readsbamFile ${meta.prefix}.hifi.bam
  samtools sort ${meta.prefix}.hifi.bam --threads 4 > ${meta.prefix}.ccs.bam
  samtools index ${meta.prefix}.ccs.bam
  """

}
