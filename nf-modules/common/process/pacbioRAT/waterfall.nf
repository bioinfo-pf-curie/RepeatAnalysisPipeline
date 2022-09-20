/*
 * pacbio - Repeat Analysis Tools
 * Waterfall plots
 */

process waterfallPlot {
  label 'pbrat'
  label 'lowCpu'
  label 'medMem'

  input:
  tuple val(meta), path(fastq)

  output:
  path("*.pdf"), emit: pdf

  when:
  task.ext.when == null || task.ext.when

  script:
  def args = task.ext.args ?: ''
  def prefix = task.ext.prefix ?: "${fastq.baseName}"
  """
  waterfall.py -i ${fastq} -f pdf ${args} -o ${prefix}.waterfall.pdf
  """
}
