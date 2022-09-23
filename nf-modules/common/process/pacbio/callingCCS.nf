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
  path("versions.txt") , emit: versions

  when:
  task.ext.when == null || task.ext.when

  script:
  opts = params.nbChunks > 1 ? "--chunk ${nbChunks}/${chunks[0]}" : ""
  prefix = params.nbChunks > 1 ? "${meta.prefix}.${nbChunks}" : "${meta.prefix}"
  """
  subreadsbamFile=`find -L ./ -name "*.subreads.bam"`
  ccs \$subreadsbamFile ${prefix}.ccs.consensusreadset.xml \
    --disable-heuristics \
    --draft-mode full \
    --log-level INFO \
    -j ${task.cpus} \
    --report-file ${meta.prefix}.ccs.report.txt \
    ${opts}
  echo \$(ccs --version | head -1 | sed -e 's/ (.*\$//') > versions.txt
  """
}
