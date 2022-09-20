/*
 * pacbio - Repeat Analysis Tools
 * countOnTarget
 */

process countOnTarget {
  label 'pbrat'
  label 'lowCpu'
  label 'medMem'

  input:
  tuple val(meta), path(bam), path(bai)
  path(bed)

  output:
  path("*.csv"), emit: csv

  when:
  task.ext.when == null || task.ext.when

  script:
  def args = task.ext.args ?: ''
  def prefix = task.ext.prefix ?: "${meta.id}"
  """
  countOnTarget.py ${bam} ${bed} -s ${prefix} ${args}
  """
}
