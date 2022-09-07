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





/*
========================================================================================
                         DSL2 Template
========================================================================================
Analysis Pipeline DSL2 template.
https://patorjk.com/software/taag/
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
mqcReport = []
include {checkAlignmentPercent} from './lib/functions'

/*
===================================
  SET UP CONFIGURATION VARIABLES
===================================
*/

// Genome-based variables
if (!params.genome){
  exit 1, "No genome provided. The --genome option is mandatory"
}
if (params.genomes && params.genome && !params.genomes.containsKey(params.genome)) {
  exit 1, "The provided genome '${params.genome}' is not available in the genomes file. Currently the available genomes are ${params.genomes.keySet().join(", ")}"
}

params.fasta = NFTools.getGenomeAttribute(params, 'fasta')


if ( params.fasta ){
  Channel
  .fromPath ( params.fasta )
  .ifEmpty { exit 1, "Genome fasta file not found : ${params.fasta}"}.collect()
  .set { ChFasta }
}else {
  ChFasta = Channel.empty()
}




// Initialize variable from the genome.conf file
//params.bowtie2Index = NFTools.getGenomeAttribute(params, 'bowtie2')

// Stage config files
multiqcConfigCh = Channel.fromPath(params.multiqcConfig)
outputDocsCh = Channel.fromPath("$projectDir/docs/output.md")
outputDocsImagesCh = file("$projectDir/docs/images/", checkIfExists: true)

/*
==========================
 VALIDATE INPUTS
==========================
*/

if ((params.reads && params.samplePlan) || (params.readPaths && params.samplePlan)){
  exit 1, "Input reads must be defined using either '--reads' or '--samplePlan' parameter. Please choose one way"
}

/*
==========================
 BUILD CHANNELS
==========================
*/

if ( params.metadata ){
  Channel
    .fromPath( params.metadata )
    .ifEmpty { exit 1, "Metadata file not found: ${params.metadata}" }
    .set { metadataCh }
}


// CCS options:
if (params.nbChunks >= 1 && !params.do_extractHifi) {
  nbChunksCh = Channel.of(1..params.nbChunks)
  chunksCh = Channel.of(params.nbChunks)

} else if (params.nbChunks > 50) {
  exit 1, "params.nbChunks is maximum 50. Please choose smaller chunk."
} else if (params.nbChunks < 0) {
  exit 1, "params.nbChunks is negative: Please choose between 1 to 50."
}

// Barcodeset - First lima - removePrimers process
if (params.barcodeFirstLima){
  Channel
    .fromPath(params.barcodeFirstLima, checkIfExists: true)
    .set{ barcodeFirstLimaCh }
} else {
  exit 1, "Please set path to fasta or barcodeset file for first Lima step"
}

// Barcodeset - Second lima - secondLima process
if (params.barcodeSecondLima){
  Channel
    .fromPath(params.barcodeSecondLima, checkIfExists: true)
    .set{ barcodeSecondLimaCh }
} else {
  exit 1, "Please set path to fasta or barcodeset file for second Lima step"
}

//Input files
/*
 * A VALIDER - Modification de Nicolas S du 11/07 suite au test de PacBioIsoSeq3
 */

Channel
  .from(file("${params.samplePlan}"))
  .splitCsv(header: false)
  .map{row ->
      meta = [id:row[0], prefix:row[2]]
      return [meta, file(row[1])]
  }
  .set { inputCh }
inputCh.view()
//   .into{callingCCSXMLCh; extracthifiCh}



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

// Load subReads data
//subReadsCh = NFTools.getInputData(params.samplePlan, params.reads, params.readPaths, params.singleEnd, params)

// Make samplePlan if not available
//sPlanCh = NFTools.getSamplePlan(params.samplePlan, params.reads, params.readPaths, params.singleEnd)

/*
==================================
           INCLUDE
==================================
*/

// Workflows

// Processes
include { getSoftwareVersions } from './nf-modules/common/process/getSoftwareVersions'
include { outputDocumentation } from './nf-modules/common/process/outputDocumentation' // failed
include { extracthifi } from './nf-modules/common/process/extracthifi' // no tested
include { callingCCS } from './nf-modules/common/process/callingCCS'  // success 01/08
include { mergingCCS } from './nf-modules/common/process/mergingCCS' // success 01/08
include { ccsReport } from './nf-modules/common/process/ccsReport' // failed  01/08
include { removePrimers } from './nf-modules/common/process/lima' // success 02/08
include { secondLima } from './nf-modules/common/process/secondLima' // success 03/08
include { mapping } from './nf-modules/common/process/mapping' // success 03/08
include { selectionSeq } from './nf-modules/common/process/selectionSeq' // Test 05/08

/*
=====================================
            WORKFLOW
=====================================
*/

workflow {
  versionsCh = Channel.empty()

  main:
   // Init Channels

    // subroutines
  /* due to error import markdown in conda env
    outputDocumentation(
      outputDocsCh,
      outputDocsImagesCh
    )
  */

  /*
  ******************************************
  *  STEP 1 : ExtractHifi or CallingCCS    *
  ******************************************
  */

//if(!params.skip_OICCS) {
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
   callingCCSCh.view()

    // PROCESS: callingCCS
    callingCCS(
      //input callingCCS
      callingCCSCh,
      chunksCh.collect()
   )//output callingCCS
    ChchunksCCSBams = callingCCS.out.bam_after_callingCCS
    ChchunksCCSConsensusReadSet = callingCCS.out.xml_after_callingCCS
    ChReport = callingCCS.out.report_after_callingCCS

  /*
  *********************************************************
  *  STEP 1.B.2 : mergingCCS if chunk in callingCCS       *
  *********************************************************
  */
  /*
  * From PacBioIsoSeq3 mergingCCS  and Gitlab BBA/DM1_repeat
  */

    ChInputMergingCCSBam = ChchunksCCSBams.groupTuple()
    ChInputMergingCCSXml = ChchunksCCSConsensusReadSet.groupTuple()

    mergingCCS(
      //input mergingCCS
      ChInputMergingCCSBam,
      ChInputMergingCCSXml
    )//output mergingCCS
    ChinputCcsReport = mergingCCS.out.bam_after_mergeCCS
    ChinputRemovePrimers = mergingCCS.out.bam_after_mergeCCS


  } // end if (params.do_extractHifi) else ...


  /*
  *********************************
  *  STEP 1.C : CCS report        *
  ********************************
  */
  /*
  *  From PacBioIsoSeq3 CCS Report : ccs_npasses_hist.png, ccs_readlength_hist.png, ccs.report.csv, ccs.report.json, By Movie
  */

  /* Issue #6 erreur env conda . import pandas
  ccsReport(
    //input ccsReport
    ChinputCcsReport,
  )//output ccsReport
  ChCcsReport = ccsReport.out.report_after_ccsReport
   */


  /*
  ********************************************************
  *  STEP 2.A : Primer Removal and demultiplexing        *
  *               Lima step one                          *
  ********************************************************
  */
  /*
  *  From PacBioIsoSeq3 removePrimers and Gitlab BBA/DM1_repeat
  */

  removePrimers(
    //input removePrimers
    ChinputRemovePrimers,
    ChBarcode = barcodeFirstLimaCh.collect()
  )//output removePrimers
  ChinputSecondLima = removePrimers.out.bam_pbi_after_lima


  /*
  ********************************************************
  *  STEP 2.B : Primer Removal and demultiplexing        *
  ********************************************************
  */

  /*
  *  From Gitlab BBA/DM1_repeat
  */

  secondLima(
    //input secondLima
    ChinputSecondLima,
    ChBarcodeSecLima = barcodeSecondLimaCh.collect()
  )//output secondLima
  ChinputMapping = secondLima.out.xml_after_second_lima
  ChinputMappingBam = secondLima.out.bam_pbi_after_second_lima


  /*
  ********************************************************
  *  STEP 3 : Mapping                                    *
  ********************************************************
  */

  /*
  *  From Gitlab BBA/DM1_repeat
  */

  mapping(
    //input mapping
    ChinputMappingBam,
    ChFasta
  )//output mapping
  ChinputSelection = mapping.out.bam_bai_after_mapping

  /*
  ********************************************************
  *  STEP 4 : Selection Sequence                         *
  ********************************************************
  */

  /*
  *  From Gitlab  BBA/DM1_repeat
  */

  selectionSeq(
    //input selectionSeq
    ChinputSelection
  )//output mapping
  ChinputReport = selectionSeq.out.bam_bai_after_selectionSeq


} //end Workflow

workflow.onComplete {
  NFTools.makeReports(workflow, params, summary, customRunName, mqcReport)
}
