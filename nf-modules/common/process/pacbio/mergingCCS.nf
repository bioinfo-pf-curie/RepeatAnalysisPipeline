/*
 * pacbio - merging CCS files
 */

process mergingCCS {
  label 'ccs'
  label 'medCpu'
  label 'medMem'

  input:
  tuple val(meta),path(bams)
  tuple val(meta),path(xml)

  output:
  tuple val(meta),path("*.ccs.{bam,bam.pbi}"), emit : bam
  path ("versions.txt"), emit: versions

  when:
  task.ext.when == null || task.ext.when

  script:
  """
  pbmerge -o ${meta.prefix}_merged.ccs.bam *.bam
  echo \$(pbmerge --version | head -1 | sed -e 's/ (.*\$//') > versions.txt
  """
}
