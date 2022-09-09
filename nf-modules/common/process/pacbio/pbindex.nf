/*
 * pacbio - pbindex
 */

process pbindex {
  label 'ccs'
  label 'lowCpu'
  label 'medMem'

  input:
  tuple val(meta), path(bam)

  output:
  tuple val(meta), path("*.{bam,bam.pbi}"), emit: bam

  script:
  """
  pbindex ${bam}
  """
}
