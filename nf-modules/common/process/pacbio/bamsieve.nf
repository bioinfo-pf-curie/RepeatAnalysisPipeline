/*
 * pacbio - bamsieve
 * Subset bam file
 */

process bamsieve {
  label 'pbcoretools'
  label 'lowCpu'
  label 'medMem'

  input:
  tuple val(meta), path(bam), path(pbi)

  output:
  tuple val(meta), path("*_subset.bam"), emit: bam

  when:
  task.ext.when == null || task.ext.when

  script:
  def prefix = task.ext.prefix ?: "${bam.baseName}"
  def args = task.ext.args ?: ''
  """
  bamsieve ${args} ${bam} ${prefix}_subset.bam
  """
}
