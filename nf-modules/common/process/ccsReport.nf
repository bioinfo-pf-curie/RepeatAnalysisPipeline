/*
 * STEP 1.b - CCS Report : ccs_npasses_hist.png, ccs_readlength_hist.png, ccs.report.csv, ccs.report.json, By Movie
*/

process ccsReport {
//  label 'ccsReport'
  conda '/data/kdi_prod/.kdi/project_workspace_0/1420/acl/02.00/test_nf_pipeline/env_conda/ccsReport'
  label 'lowCpu'
  label 'medMem'

  input:
  tuple val(meta), path(ccs)

  output:
  path("*.{csv,png}"), emit: report_after_ccsReport

  script:
  """
  ccsReport.py --ccs ${meta.prefix}_merged.ccs.bam --n ${meta.prefix}
  """
}
