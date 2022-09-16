/*
 * pacbio - mapping with pbmm2/minimap2
 */

process pbmm2Align {
  label 'mapping'
  label 'lowCpu'
  label 'extraMem'

  input:
  tuple val(meta), path(bam)
  path (fasta)

  output:
  tuple val(meta), path("*.{bam,bai}"), emit: bam

  when:
  task.ext.when == null || task.ext.when

  script:
  def prefix = task.ext.prefix ?: bam.baseName
  def args = task.ext.args ?: ''
  """
  pbmm2 align --sort \
            -j ${task.cpus} \
            ${args} \
            ${fasta} \
            ${bam} \
            ${prefix}_mapped.bam

  """
}
