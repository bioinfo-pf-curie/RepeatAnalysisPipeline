/*
 * pacbio - Repeat Analysis Tools
 * coveragePlot
 */

process coveragePlot {
  label 'pbrat'
  label 'lowCpu'
  label 'medMem'

  input:
  tuple val(meta), path(bam), path(bai)
  path(bed)

  output:
  path("*.png"), emit: png

  when:
  task.ext.when == null || task.ext.when

  script:
  def args = task.ext.args ?: ''
  def prefix = task.ext.prefix ?: "${bam.baseName}"
  """
  coveragePlot.py ${bam} -t ${bed} -o ${prefix} ${args}
  """
}
