/**************************************
 * Generate CCS 
*/

process p_callingCCS {
	tag "${meta.id}"
	label 'ccs'
    label 'medCpu'
    label 'highMem'
    
    input:
    tuple val(name), path(subreadset), path(subreads), path(subreads_pbi), val(nbChunks)
    val(chunks)

    output:
    tuple val(name), path("*.ccs.bam") , emit: bam_after_callingCCSS
    tuple val(name), path("*consensusreadset.xml"), emit: xml_after_callingCCS
    tuple val(name), path("*ccs.report.txt"), emit: report_after_callingCCS

    script:
    def prefix = subreadset.toString() - ~/(\.subreadset.xml)/
    if (params.nbChunks > 1) {
    """
    echo $name
     ccs ${subreadset} ${prefix}.${nbChunks}.ccs.consensusreadset.xml \
	 --disable-heuristics \
	 --draft-mode full \
     --chunk ${nbChunks}/${chunks} \
     --log-level INFO \
	 -j ${task.cpus} \
     --report-file ${prefix}.ccs.report.txt
     """
     } else {
     """
      ccs ${subreadset} ${prefix}.ccs.consensusreadset.xml \
	  --disable-heuristics \
	  --draft-mode full \
      --log-level INFO \
	  -j ${task.cpus} \
      --report-file ${prefix}.ccs.report.txt
     """
     }
}
