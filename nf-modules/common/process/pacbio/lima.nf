/*
 * pacbio - lima
 * demultiplexing and primer removal
 */

process lima {
  label 'lima'
  label 'medCpu'
  label 'minMem'

  input:
  tuple val(meta), path(ccs) // [meta, [css.bam, css.bam.pbi]]
  path (fasta)

  output:
  tuple val(meta), path("*.bam"), emit: bam
  tuple val(meta), path("*.pbi"), emit: pbi
  tuple val(meta), path("*.consensusreadset.xml"), emit: xml
  tuple val(meta), path ("*.json"), emit : json
  tuple val(meta), path ("*.lima.counts"), emit : counts
  tuple val(meta), path ("*.lima.{guess,report,summary}"), emit : logs
  path("versions.txt") , emit: versions

  when:
  task.ext.when == null || task.ext.when

  script:
  def args = task.ext.args ?: ''
  def prefix = task.ext.prefix ?: "${meta.id}"
  """
  lima ${args} \
       ${ccs[0]} \
       ${fasta} \
       ${prefix}.CCS.bam
  echo \$(lima --version | head -1) > versions.txt
  """
}
