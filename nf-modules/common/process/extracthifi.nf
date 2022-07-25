/*
 * extract HIFI
*/

process extracthifi {
  //tag "${meta.id}"
  label 'extracthifi'
  label 'medCpu'
  label 'medMem'
//  publishDir "${params.outDir}/CCS", mode: 'copy'

  input:
//  tuple val(name), file(consensusreadset), file(reads), file(reads_pbi) from extracthifiCh
  tuple val(name), path(inputDir), val(prefix)

  output:
//  tuple val(name),file("*.ccs.{bam,bai}") into input_hifiReportCh, input_LimaCh
  tuple val(name),path("*.ccs.{bam,bai}"), emit : bam_after_extracthifi

  //condition d'exécution si !params.skip_OICCS
//  when:
//  params.do_Hifi == true

  script:

  """
  echo "ExtractHifi for $name"
  reads=`find -L ./ -name "*reads.bam"`
  extracthifi ${reads} ${name}.hifi.bam -j ${task.cpus}
  samtools sort ${name}.hifi.bam --threads 4 > ${name}.ccs.bam
  samtools index ${name}.ccs.bam
  """
}
