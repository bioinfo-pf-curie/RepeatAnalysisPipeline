
process bamsieve {
  label 'pbcoretools'
  label 'lowCpu'
  label 'medMem'

  input:
  tuple val(meta), path(bam)

  output:
  tuple val(meta), path("*_subset.bam"), emit: bam

  script:
  def prefix = task.ext.prefix ?: "${bam[0]}.baseName"
  def args = task.ext.args ?: ''
  """
  bamsieve ${args} ${bam[0]} ${prefix}_subset.bam
  """
}
