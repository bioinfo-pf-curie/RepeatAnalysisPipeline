/*
 * pacbio - Repeat Analysis Tools
 * countMotif
 */

process countMotifs {
  label 'pbrat'
  label 'lowCpu'
  label 'medMem'

  input:
  tuple val(meta), path(fastq)

  output:
  path("*.csv"), emit: csv

  when:
  task.ext.when == null || task.ext.when

  script:
  def args = task.ext.args ?: ''
  def prefix = task.ext.prefix ?: "${fastq.baseName}"
  """
  countMotifs.py -i ${fastq} ${args} -o ${prefix}.counts.csv
  """
}
