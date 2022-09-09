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

// Set the meta.barcode value                                                                                                                                                                               def setMetaBarcode(row){
  def map = []
  row[1].eachWithIndex() { file,i ->
    s = file.toString()
    meta = row[0].clone()
    meta.barcode = s.substring(s.indexOf(".CCS.") + 5, s.indexOf(".bam"));
    map += [meta, file]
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
if (!params.genome){
  exit 1, "No genome provided. The --genome option is mandatory"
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
chBarcodes   = params.barcodeFirstLima      ? Channel.fromPath(params.barcodeFirstLima, checkIfExists: true).collect()       : Channel.empty()
chPrimers    = params.barcodeSecondLima     ? Channel.fromPath(params.barcodeSecondLima, checkIfExists: true).collect()      : Channel.empty() 

// Stage config files
multiqcConfigCh = Channel.fromPath(params.multiqcConfig)
outputDocsCh = Channel.fromPath("$projectDir/docs/output.md")
outputDocsImagesCh = file("$projectDir/docs/images/", checkIfExists: true)

// CCS options:
if (params.nbChunks >= 1 && !params.do_extractHifi) {
  nbChunksCh = Channel.of(1..params.nbChunks)
  chunksCh = Channel.of(params.nbChunks)
} else if (params.nbChunks > 50) {
  exit 1, "params.nbChunks is maximum 50. Please choose smaller chunk."
} else if (params.nbChunks < 0) {
  exit 1, "params.nbChunks is negative: Please choose between 1 to 50."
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
  'Genome' : params.genome,
  'Fasta' : params.fasta,
  'BarcodeFirstLima': params.barcodeFirstLima,
  'BarcodeSecondLima': params.barcodeSecondLima,
  'Max Resources': "${params.maxMemory} memory, ${params.maxCpus} cpus, ${params.maxTime} time per job",
  'Container': workflow.containerEngine && workflow.container ? "${workflow.containerEngine} - ${workflow.container}" : null,
  //'skip_OICCS': params.skip_OICCS, /// change into do_extractHifi more understandable
  // if skip_OICCS == true , you need to do callingCCS and deactivate extractHifi, If skip_OICCS == false, activate extractHifi and deactivate callingCCS
  'do_extractHifi' : params.do_extractHifi, // new "skip_OICCS" option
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

// Processes
include { getSoftwareVersions } from './nf-modules/common/process/getSoftwareVersions'
include { outputDocumentation } from './nf-modules/common/process/outputDocumentation'
include { extracthifi } from './nf-modules/common/process/extracthifi'
include { callingCCS } from './nf-modules/common/process/callingCCS'
include { mergingCCS } from './nf-modules/common/process/mergingCCS'
include { ccsReport } from './nf-modules/common/process/ccsReport'
include { lima as demultiplexBarcodes } from './nf-modules/common/process/lima'
include { lima as removePrimers } from './nf-modules/common/process/lima'
include { mapping } from './nf-modules/common/process/mapping'
include { selectionSeq } from './nf-modules/common/process/selectionSeq'


/*
=====================================
            WORKFLOW
=====================================
*/

workflow {
  versionsCh = Channel.empty()

  main:

  /*
  ******************************************
  *  STEP 1 : ExtractHifi or CallingCCS    *
  ******************************************
  */

  if (params.do_extractHifi) {

    /*
    ******************************************
    *  STEP 1.A : ExtractHifi                *
    ******************************************
    */
    /*
    * From PacBioIsoSeq3 extractHifi
    */

    // PROCESS: ExtractHifi
    // Process never tested because, no input file to test
    extracthifi(
      inputCh
    )
    ChinputCcsReport = extracthifi.out.bam_after_extracthifi
    ChinputRemovePrimers = extracthifi.out.bam_after_extracthifi
  } else {

  /*
  ******************************************
  *  STEP 1.B.1 : callingCCS               *
  ******************************************
  */
  /*
  * From PacBioIsoSeq3 callingCCS  and Gitlab DM1_repeat
  */

   callingCCSCh = inputCh.combine(nbChunksCh)

    // PROCESS: callingCCS
    callingCCS(
      callingCCSCh,
      chunksCh.collect()
    )
    ChchunksCCSBams = callingCCS.out.bam_after_callingCCS
    ChchunksCCSConsensusReadSet = callingCCS.out.xml_after_callingCCS
    ChReport = callingCCS.out.report_after_callingCCS

    ChInputMergingCCSBam = ChchunksCCSBams.groupTuple()
    ChInputMergingCCSXml = ChchunksCCSConsensusReadSet.groupTuple()

    mergingCCS(
      ChInputMergingCCSBam,
      ChInputMergingCCSXml
    )
    ChinputCcsReport = mergingCCS.out.bam_after_mergeCCS
    ChinputRemovePrimers = mergingCCS.out.bam_after_mergeCCS
  }


  /*
  *********************************
  *  STEP 1.C : CCS report        *
  ********************************
  */
  /*
  *  From PacBioIsoSeq3 CCS Report : ccs_npasses_hist.png, ccs_readlength_hist.png, ccs.report.csv, ccs.report.json, By Movie
  */

  // TODO - Issue #6 erreur env conda . import pandas
  //ccsReport(
  //  ChinputCcsReport,
  //)
  //ChCcsReport = ccsReport.out.report_after_ccsReport
 

  /*
  ********************************************************
  *  STEP 2.A : Primer Removal and demultiplexing        *
  *               Lima step one                          *
  ********************************************************
  */
  /*
  *  From PacBioIsoSeq3 removePrimers and Gitlab BBA/DM1_repeat
  */

  demultiplexBarcodes(
    ChinputRemovePrimers,
    chBarcodes
  )

  // Transform lima outputs
  demultiplexBarcodes.out.bam
    .flatMap { it -> setMetaBarcode(it) }
    .collate(2)
    .set{chDepxBams}

  demultiplexBarcodes.out.pbi
    .flatMap { it -> setMetaBarcode(it) }
    .collate(2)
    .set{chDepxPbi}
  
  chDepxBams
    .concat(chDepxPbi)
    .groupTuple()
    .set{chDepxInputs}

  /*
  ********************************************************
  *  STEP 2.B : Primer Removal and demultiplexing        *
  ********************************************************
  */

  removePrimers(
    chDepxInputs,
    chPrimers
  )
  //ChinputMapping = removePrimers.out.xml

  // Separate forward and reverse bam files
  ChinputMappingBam = removePrimers.out.bam.transpose()
  ChinputMappingBam.view()


  /*
  ********************************************************
  *  STEP 3 : Mapping                                    *
  ********************************************************
  */

  mapping(
    ChinputMappingBam,
    chFasta
  )
  //ChinputSelection = mapping.out.bam_bai_after_mapping

  /*
  ********************************************************
  *  STEP 4 : Selection Sequence                         *
  ********************************************************
  */

  /*
  *  From Gitlab  BBA/DM1_repeat
  */

//  selectionSeq(
//    mapping.out.bam
//  )//output mapping
//  ChinputReport = selectionSeq.out.bam_bai_after_selectionSeq


} //end Workflow

workflow.onComplete {
  NFTools.makeReports(workflow, params, summary, customRunName, mqcReport)
}
