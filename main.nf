#!/usr/bin/env nextflow

/*
Copyright Institut Curie 2019-2022
This software is a computer program whose purpose is to analyze high-throughput sequencing data.
You can use, modify and/ or redistribute the software under the terms of license (see the LICENSE file for more details).
The software is distributed in the hope that it will be useful, but "AS IS" WITHOUT ANY WARRANTY OF ANY KIND.
Users are therefore encouraged to test the software's suitability as regards their requirements in conditions enabling the security of their systems and/or data.
The fact that you are presently reading this means that you have had knowledge of the license and that you accept its terms.
*/

/*
========================================================================================
                         RepeatAnalysisPipeline
========================================================================================
 RepeatAnalysisPipeline.
 https://gitlab.curie.fr/echapeau/repeatanalysispipeline.git
----------------------------------------------------------------------------------------
*/

nextflow.enable.dsl=2

// Initialize lintedParams and paramsWithUsage
NFTools.welcome(workflow, params)

// Use lintedParams as default params object
paramsWithUsage = NFTools.readParamsFromJsonSettings("${projectDir}/parameters.settings.json")
params.putAll(NFTools.lint(params, paramsWithUsage))

// Run name
customRunName = NFTools.checkRunName(workflow.runName, params.name)

// Custom functions/variables

// Set the meta.barcode value
def setMetaBarcode(row){
  def map = []
  row[1].each() { it ->
    def s = it.toString()
    def meta = row[0].clone()
    meta.barcode = s.substring(s.indexOf(".CCS.") + 5, s.indexOf(".bam"));
    map += [meta, it]
  }
  return map
}

def setBamType(row){
  def map = []
  row[1].each() { it ->
    def s = it.toString()
    def meta = row[0].clone()
    if (s =~ /forward.*forward.bam/){
      meta.strandness = 'forward-forward'
    }else if( s =~ /forward.*reverse.bam/ ){
      meta.strandness = 'forward-reverse'
    }else if ( s =~ /reverse.*reverse.bam/ ){
      meta.strandness = 'reverse-reverse'
    }
    map += [meta, it]
  }
  return map
}
                                                                                                                                                                                                            


/*
===================================
  SET UP CONFIGURATION VARIABLES
===================================
*/

params.fasta = NFTools.getGenomeAttribute(params, 'fasta')

/*
==========================
 VALIDATE INPUTS
==========================
*/

// Genome-based variables
if (!params.genome && !params.fasta){
  exit 1, "No genome provided. See the --genome option or specify the --fasta sequence directly"
}

if (params.genomes && params.genome && !params.genomes.containsKey(params.genome)) {
  exit 1, "The provided genome '${params.genome}' is not available in the genomes file. Currently the available genomes are ${params.genomes.keySet().join(", ")}"
}

if ((params.reads && params.samplePlan) || (params.readPaths && params.samplePlan)){
  exit 1, "Input reads must be defined using either '--reads' or '--samplePlan' parameter. Please choose one way"
}

/*
==========================
 BUILD CHANNELS
==========================
*/

chFasta      = params.fasta                 ? Channel.fromPath(params.fasta, checkIfExists: true).collect()                  : Channel.empty()
chMetadata   = params.metadata              ? Channel.fromPath(params.metadata, checkIfExists: true).collect()               : Channel.empty()
chBarcodes   = params.barcodes              ? Channel.fromPath(params.barcodes, checkIfExists: true).collect()               : Channel.empty()
chPrimers    = params.primers               ? Channel.fromPath(params.primers, checkIfExists: true).collect()                : Channel.empty() 
chBed        = params.bed                   ? Channel.fromPath(params.bed, checkIfExists: true).collect()                    : Channel.empty()

// Stage config files
multiqcConfigCh = Channel.fromPath(params.multiqcConfig)
outputDocsCh = Channel.fromPath("$projectDir/docs/output.md")
outputDocsImagesCh = file("$projectDir/docs/images/", checkIfExists: true)

// CCS options:
if (params.hifi){
  nbChunksCh = Channel.empty()
  chunksCh = Channel.empty()
} else if (params.nbChunks >= 1 && params.nbChunks <= 50 && !params.hifi) {
  nbChunksCh = Channel.of(1..params.nbChunks)
  chunksCh = Channel.of(params.nbChunks)
} else {
  exit 1, "Error - nbChunks must be set between 0 and 50."
}

/*
===========================
   SUMMARY
===========================
*/

summary = [
  'Pipeline Name': 'RepeatAnalysisPipeline',
  'Pipeline Release': workflow.revision ?: null,
  'Run Name': customRunName,
  'Metadata': params.metadata,
  'Sampleplan' : params.samplePlan ?: null,
  'Hifi reads' : params.hifi ? 'Yes' : 'No',
  'Genome' : params.genome,
  'Fasta' : params.fasta,
  'Barcodes': params.barcodes,
  'Primers': params.primers,
  'Bed': params.bed,
  'Flanking size': params.flanksize,
  'Max Resources': "${params.maxMemory} memory, ${params.maxCpus} cpus, ${params.maxTime} time per job",
  'Container': workflow.containerEngine && workflow.container ? "${workflow.containerEngine} - ${workflow.container}" : null,
  'Nb chunks' : params.nbChunks,
  'Profile' : workflow.profile,
  'OutDir' : params.outDir,
  'WorkDir': workflow.workDir
].findAll{ it.value != null }

workflowSummaryCh = NFTools.summarize(summary, workflow, params)

/*
==============================
  LOAD INPUT DATA
==============================
*/

Channel
  .from(file("${params.samplePlan}"))
  .splitCsv(header: false)
  .map{row ->
      meta = [id:row[0], prefix:row[2]]
      return [meta, file(row[1])]
  }
  .set { inputCh }

/*
==================================
           INCLUDE
==================================
*/

// Workflows
include { repeatsAnalysisTools } from './nf-modules/local/subworkflow/pacbioRAT'

// Processes
include { getSoftwareVersions } from './nf-modules/common/process/utils/getSoftwareVersions'
include { outputDocumentation } from './nf-modules/common/process/utils/outputDocumentation'
include { extracthifi } from './nf-modules/common/process/pacbio/extracthifi'
include { callingCCS } from './nf-modules/common/process/pacbio/callingCCS'
include { mergingCCS } from './nf-modules/common/process/pacbio/mergingCCS'
include { ccsReport } from './nf-modules/common/process/pacbio/ccsReport'
include { lima as demultiplexBarcodes } from './nf-modules/common/process/pacbio/lima'
include { lima as removePrimers } from './nf-modules/common/process/pacbio/lima'
include { pbmm2Align } from './nf-modules/common/process/pacbio/pbmm2Align'
include { pbindex } from './nf-modules/common/process/pacbio/pbindex'
include { bamsieve } from './nf-modules/common/process/pacbio/bamsieve'
include { samtoolsIndex } from './nf-modules/common/process/samtools/samtoolsIndex'


/*
=====================================
            WORKFLOW
=====================================
*/

workflow {
  versionsCh = Channel.empty()

  main:

  /*
   * ExtractHifi or CallingCCS
   */

  extracthifi(
    inputCh
  )

  callingCCS(
    inputCh.combine(nbChunksCh),
    chunksCh.collect()
  )

  mergingCCS(
    callingCCS.out.bam.groupTuple(),
    callingCCS.out.xml.groupTuple()
  )

  chInputReads = params.hifi ?  extracthifi.out.bam : mergingCCS.out.bam

  /*
   * CCS report 
   */

  ccsReport(
    chInputReads,
  )

  /*
   * Demultiplexing
   */

  demultiplexBarcodes(
    chInputReads,
    chBarcodes
  )

  // Transform lima outputs
  demultiplexBarcodes.out.bam
    .map { it -> setMetaBarcode(it) }
    .flatten()
    .buffer(size: 2)
    .set{chDepxBams}

  chDepxBams.count().view()

  demultiplexBarcodes.out.pbi
    .map { it -> setMetaBarcode(it) }
    .flatten()
    .buffer(size: 2)
    .set{chDepxPbi}

  chDepxPbi.count().view()

  chDepxBams
    .join(chDepxPbi)
    .map { it -> [it[0],[it[1],it[2]]]}
    .set{chDepxInputs}

  chDepxInputs.count().view()

  /*
   * Primer Removal
   */

  removePrimers(
    chDepxInputs,
    chPrimers
  )

  // Separate forward and reverse bam files
  removePrimers.out.bam
    .map { it -> setBamType(it) }
    .flatten()   
    .buffer(size: 2)
    .filter {it -> it[0].strandness == 'forward-reverse'}
    .set { chUnmappedBam }

  /*
   * Mapping
   */

  pbmm2Align(
    chUnmappedBam,
    chFasta
  )

  pbindex(
    pbmm2Align.out.bam
  )

  /*
   * Subset sequence 
   */

  pbmm2Align.out.bam
    .join(pbindex.out.bam)
    .map { it -> [it[0], it[1][0], it[2]]}
    .set{ chBamWithPbi }
  
  bamsieve(
    chBamWithPbi
  )

  samtoolsIndex(
    bamsieve.out.bam
  )

  /*
   * Repeats Analysis Tools
   */

  repeatsAnalysisTools(
    bamsieve.out.bam.join(samtoolsIndex.out.bai),
    chBed,
    chFasta
  )

}

workflow.onComplete {
  NFTools.makeReports(workflow, params, summary, customRunName, mqcReport)
}
