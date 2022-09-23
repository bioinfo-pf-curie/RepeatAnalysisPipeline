/*
 * pacbio - mapping with pbmm2/minimap2
 */

process pbmm2Align {
  label 'pbmm2'
  label 'lowCpu'
  label 'extraMem'

  input:
  tuple val(meta), path(bam)
  path (fasta)

  output:
  tuple val(meta), path("*.{bam,bai}"), emit: bam
  path ("versions.txt"), emit: versions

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
  echo \$(pbmm2 --version | head -1) > versions.txt
  """
}
