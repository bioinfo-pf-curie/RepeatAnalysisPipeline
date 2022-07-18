/*
 * Output documentation in HTML format
 */

process outputDocumentation {
  //  label 'python'
//  label 'my_pipeline_env'
  	conda '/data/kdi_prod/.kdi/project_workspace_0/1420/acl/02.00/test_nf_pipeline/env_conda/python'
    label 'minCpu'
    label 'minMem'

    input:
    path outputDocs
    path images

    output:
    path "results_description.html"

    when:
    task.ext.when == null || task.ext.when

    script:
    """
    markdown_to_html.py $outputDocs -o results_description.html
    """
}
