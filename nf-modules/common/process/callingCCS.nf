/**************************************
 * Generate CCS
*/


/*

qsub_ccs.sh


cd /data/kdi_prod/project_result/1420/01.00/NGS21-3896
path="/data/kdi_prod/project_result/1420/01.00/NGS21-3896"
subreads="/data/kdi_prod/dataset_all/2014745/export/user/D01/m64155e_211218_054309.subreads.bam"
prefix="m64155e_211218_054309"

mkdir ${prefix}
mkdir CCS
for i in `seq 1 10`;
do
 echo "#PBS -l nodes=1:ppn=8,mem=20gb,walltime=140:00:00" > ${prefix}/${prefix}.chunk_$i.ccs.qsub
 echo "#PBS -m ae"  >> ${prefix}/${prefix}.chunk_$i.ccs.qsub
 echo "#PBS -j eo" >> ${prefix}/${prefix}.chunk_$i.ccs.qsub
 echo "#PBS -N chunkccs_NGS21-3896" >> ${prefix}/${prefix}.chunk_$i.ccs.qsub
# echo "#PBS -q batch" >> ${prefix}/${prefix}.chunk_$i.ccs.qsub
 echo "#PBS -q dev" >> ${prefix}/${prefix}.chunk_$i.ccs.qsub
 echo "#PBS -V" >> ${prefix}/${prefix}.chunk_$i.ccs.qsub
 echo "#PBS -t 1" >> ${prefix}/${prefix}.chunk_$i.ccs.qsub
 echo "export PATH=/bioinfo/local/build/Centos/miniconda/miniconda3-4.7.10/bin:$PATH" >> ${prefix}/${prefix}.chunk_$i.ccs.qsub
 echo "source activate ~/work/envs_conda/test26_isoseq3" >> ${prefix}/${prefix}.chunk_$i.ccs.qsub
 echo "cd ${path}/CCS" >> ${prefix}/${prefix}.chunk_$i.ccs.qsub
 echo "ccs ${subreads} ${prefix}.${i}.ccs.consensusreadset.xml --disable-heuristics --draft-mode full --chunk $i/10 --log-level INFO -j 8 --report-file ${prefix}.ccs.report.txt" >> ${prefix}/${prefix}.chunk_$i.ccs.qsub

 qsub ${prefix}/${prefix}.chunk_$i.ccs.qsub
done


*/



process callingCCS {
      //  tag "${meta.id}"
        //label 'ccs'
        conda '/data/kdi_prod/.kdi/project_workspace_0/1420/acl/02.00/test_nf_pipeline/env_conda/ccs'
        label 'medCpu'
        label 'highMem'

        input:
      //    tuple val(name), val(subreadsbamFile), val(prefix), val(nbChunks)
    //    tuple val(name), path(subreadsbamFile), val(prefix)
      //  tuple val(name), path(inputDir), val(prefix)
      //  val(nbChunks)
        tuple val(name), path(inputDir), val(prefix), val(nbChunks)
        val(chunks)

        output:
        tuple val(name), path("*.ccs.bam") , emit: bam_after_callingCCS
        tuple val(name), path("*consensusreadset.xml"), emit: xml_after_callingCCS
        tuple val(name), path("*ccs.report.txt"), emit: report_after_callingCCS

        //when:
        //params.do_Hifi


    script:
    ///def prefix = subreadset.toString() - ~/(\.subreads.bam)/

    //ligne 33/34 LocalBam=`find -L ./ -name "*subreads.bam"`


    if (params.nbChunks > 1) {
    """
        echo "Because $params.nbChunks > 1, launch command ccs for sample '$name' with '${nbChunks}'"

        subreadsbamFile=`find -L ./ -name "*.subreads.bam"`
        echo " bam file: \$subreadsbamFile"
        ccs \$subreadsbamFile ${prefix}.${nbChunks}.ccs.consensusreadset.xml \
        --disable-heuristics \
        --draft-mode full \
        --chunk ${nbChunks}/${chunks} \
        --log-level INFO \
        -j ${task.cpus} \
        --report-file ${prefix}.ccs.report.txt
     """
     } else {
     """
        echo "Other option, launch command ccs without chunks"
        subreadsbamFile=`find -L ./ -name "*.subreads.bam"`
        echo " bam file: \$subreadsbamFile"
        ccs \$subreadsbamFile ${prefix}.ccs.consensusreadset.xml \
        --disable-heuristics \
        --draft-mode full \
        --log-level INFO \
        -j ${task.cpus} \
        --report-file ${prefix}.ccs.report.txt
     """
     }
}
