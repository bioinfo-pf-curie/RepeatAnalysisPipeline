/*
 * pacbio - CCS report
 */

process ccsReport {
  label 'ccsReport'
  label 'lowCpu'
  label 'medMem'

  input:
  tuple val(meta), path(bam)

  output:
  path("*.{csv,png}"), emit: report

  script:
  """
  ccsReport.py --ccs ${bam} --n ${meta.prefix}
  """
}
