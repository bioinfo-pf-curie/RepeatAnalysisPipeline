/*
 * pacbio - Repeat Analysis Tools
 * clusterByRegion
 */

process clusterByRegion {
  label 'pbrat'
  label 'lowCpu'
  label 'medMem'

  input:
  tuple val(meta), path(bam), path(bai)
  path(bed)
  path(fasta)

  output:
  path("*.{bam,bai,txt,csv}"), emit: results

  when:
  task.ext.when == null || task.ext.when

  script:
  def args = task.ext.args ?: ''
  def prefix = task.ext.prefix ?: "${bam.baseName}"
  """
  region=\$(awk '{print \$1":"\$2"-"\$3}' ${bed})
  clusterByRegion.py ${bam} ${args} -p ${prefix} ${fasta} \${region}
  """
}
