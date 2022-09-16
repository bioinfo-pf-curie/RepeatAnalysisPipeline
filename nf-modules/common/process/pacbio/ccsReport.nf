/*
 * pacbio - CCS report
 */

process ccsReport {
  label 'ccsReport'
  label 'lowCpu'
  label 'medMem'

  input:
  tuple val(meta), path(ccs)

  output:
  path("*.{csv,png}"), emit: report

  script:
  """
  ccsReport.py --ccs ${meta.prefix}_merged.ccs.bam --n ${meta.prefix}
  """
}
