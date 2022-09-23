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
  tuple val(meta), path("*.bam.pbi"), emit: bam
  path("versions.txt"), emit: versions

  when:
  task.ext.when == null || task.ext.when

  script:
  """
  pbindex ${bam[0]}
  echo \$(pbindex --version | head -1 | sed -e 's/ (.*\$//') > versions.txt
  """
}
