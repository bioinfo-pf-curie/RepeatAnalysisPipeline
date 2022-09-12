/*
 * pacbio - Generate CCS file
 */

process callingCCS {
  label 'ccs'
  label 'medCpu'
  label 'highMem'

  input:
  tuple val(meta), path(inputDir), val(nbChunks)
  val(chunks)

  output:
  tuple val(meta), path("*.ccs.bam") , emit: bam
  tuple val(meta), path("*consensusreadset.xml"), emit: xml
  tuple val(meta), path("*ccs.report.txt"), emit: logs

  when:
  task.ext.when == null || task.ext.when

  script:
  if (params.nbChunks > 1) {
  """
    subreadsbamFile=`find -L ./ -name "*.subreads.bam"`
    ccs \$subreadsbamFile ${meta.prefix}.${nbChunks}.ccs.consensusreadset.xml \
      --disable-heuristics \
      --draft-mode full \
      --chunk ${nbChunks}/${chunks[0]} \
      --log-level INFO \
      -j ${task.cpus} \
      --report-file ${meta.prefix}.ccs.report.txt
   """
   } else {
   """
    subreadsbamFile=`find -L ./ -name "*.subreads.bam"`
    ccs \$subreadsbamFile ${meta.prefix}.ccs.consensusreadset.xml \
      --disable-heuristics \
      --draft-mode full \
      --log-level INFO \
      -j ${task.cpus} \
      --report-file ${meta.prefix}.ccs.report.txt
   """
  }
}
