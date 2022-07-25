/**************************************
 * Generate CCS
*/

process callingCCS {
        //tag "${meta.id}"
        //label 'ccs'
        //label 'my_pipeline_env'
        conda '/data/kdi_prod/.kdi/project_workspace_0/1420/acl/02.00/test_nf_pipeline/env_conda/ccs'
        label 'medCpu'
        label 'highMem'

        input:
      //    tuple val(name), val(subreadsbamFile), val(prefix), val(nbChunks)
    //    tuple val(name), path(subreadsbamFile), val(prefix)
        tuple val(name), path(inputDir), val(prefix)
        val(nbChunks)
        val(chunks)
      //  each nbCk from 1..nbchunks

        output:
        tuple val(name), path("*.ccs.bam") , emit: bam_after_callingCCS
        tuple val(name), path("*consensusreadset.xml"), emit: xml_after_callingCCS
        tuple val(name), path("*ccs.report.txt"), emit: report_after_callingCCS

        //when:
        //params.do_Hifi


    script:
    ///def prefix = subreadset.toString() - ~/(\.subreads.bam)/

    //ligne 33/34 LocalBam=`find -L ./ -name "*subreads.bam"`


    /*
    echo "Because $params.nbChunks > 1, launch command ccs for sample '$name' with '${nbChunks}'"
    cd $inputDir
    echo "move $inputDir"
    subreadsbamFile=`find -L ./ -name "*.subreads.bam"`
    echo " bam file: \$subreadsbamFile"
    ccs

    */
    if (params.nbChunks > 1) {
    """
        echo "Because $params.nbChunks > 1, launch command ccs for sample '$name' with '${nbChunks}'"

        subreadsbamFile=`find -L ./ -name "*.subreads.bam"`
        echo " bam file: \$subreadsbamFile"
        ccs \$subreadsbamFile ${prefix}.${nbChunks}.ccs.consensusreadset.xml \
        --disable-heuristics \
        --draft-mode full \
        --chunk ${nbChunks}/${chunks} \
        --log-level INFO \
        -j ${task.cpus} \
        --report-file ${prefix}.ccs.report.txt
     """
     } else {
     """
        echo "Other option, launch command ccs without chunks"
        subreadsbamFile=`find -L ./ -name "*.subreads.bam"`
        echo " bam file: \$subreadsbamFile"
        ccs \$subreadsbamFile ${prefix}.ccs.consensusreadset.xml \
        --disable-heuristics \
        --draft-mode full \
        --log-level INFO \
        -j ${task.cpus} \
        --report-file ${prefix}.ccs.report.txt
     """
     }
}
