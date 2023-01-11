/*
 * pacbio - Repeat Analysis Tools
 * extractRegion
 */

process extractRegion {
  label 'pbrat'
  label 'lowCpu'
  label 'medMem'

  input:
  tuple val(meta), path(bam), path(bai)
  path(bed)
  path(fasta)

  output:
  tuple val(meta), path("*.fastq"), emit: fastq

  when:
  task.ext.when == null || task.ext.when

  script:
  def args = task.ext.args ?: ''
  def prefix = task.ext.prefix ?: "${bam.baseName}"
  """
  region=\$(awk '{print \$1":"\$2"-"\$3}' ${bed})
  extractRegion.py ${args} ${bam} ${fasta} \${region} -r -o ${prefix}.extractRegion.fastq
  """
}
