/* 
 * Pacbio Repeat Analysis Tools
 */

include { clusterByRegion } from '../../common/process/pacbioRAT/clusterByRegion'
include { countMotifs } from '../../common/process/pacbioRAT/countMotifs'
include { countOnTarget } from '../../common/process/pacbioRAT/countOnTarget'
include { coveragePlot } from '../../common/process/pacbioRAT/coveragePlot'
include { extractRegion } from '../../common/process/pacbioRAT/extractRegion'
include { plotCounts } from '../../common/process/pacbioRAT/plotCounts'
include { waterfallPlot } from '../../common/process/pacbioRAT/waterfall'

workflow repeatsAnalysisTools {

  take:
  bam // [meta, bam, bai]
  bed
  fasta

  main:
  chVersions = Channel.empty()

  countOnTarget(
    bam,
    bed
  )

//  coveragePlot(
//    bam,
//    bed
//  )

  extractRegion(
    bam,
    bed,
    fasta
  )

  waterfallPlot(
    extractRegion.out.fastq
  )

  plotCounts(
    extractRegion.out.fastq
  )

  countMotifs(
    extractRegion.out.fastq
  )

  clusterByRegion(
    bam,
    bed,
    fasta
  )

  emit:
  versions = chVersions
}
