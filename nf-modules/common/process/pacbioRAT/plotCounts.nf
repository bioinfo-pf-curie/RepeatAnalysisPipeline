/*
 * pacbio - Repeat Analysis Tools
 * plotCounts
 */

process plotCounts {
  label 'pbrat'
  label 'lowCpu'
  label 'medMem'

  input:
  tuple val(meta), path(fastq)

  output:
  path("*.png"), emit: png

  when:
  task.ext.when == null || task.ext.when

  script:
  def args = task.ext.args ?: ''
  def prefix = task.ext.prefix ?: "${fastq.baseName}"
  """
  plotCounts.py ${args} -i ${fastq} -m CTG -o ${prefix}
  """
}
