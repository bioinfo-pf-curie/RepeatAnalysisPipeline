/*
 * pacbio - extract HIFI reads
 */

process extracthifi {
  label 'extracthifi'
  label 'medCpu'
  label 'medMem'

  input:
  tuple val(meta), path(inputDir)

  output:
  tuple val(meta),path("*.ccs.{bam,bai}"), emit : bam
  path("versions.txt") , emit: versions

  when:
  task.ext.when == null || task.ext.when

  script:
  """
  readsbamFile=`find -L ./ -name "*.reads.bam"`
  extracthifi \$readsbamFile ${meta.prefix}.hifi.bam
  samtools sort ${meta.prefix}.hifi.bam --threads 4 > ${meta.prefix}.ccs.bam
  samtools index ${meta.prefix}.ccs.bam
  echo \$(extracthifi --version | head -1 | sed -e 's/ (.*\$//') > versions.txt
  """
}
