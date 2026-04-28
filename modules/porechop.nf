process PORECHOP {
    tag "$sample"
    conda "bioconda::porechop=0.2.4"
    publishDir "${params.outdir}/trimmed", mode: params.publish_mode

    input:
    tuple val(sample), path(reads)

    output:
    tuple val(sample), path("${sample}.trimmed.fastq.gz"), emit: reads
    path "${sample}.porechop.log",                          emit: log

    script:
    """
    porechop -i ${reads} -o ${sample}.trimmed.fastq.gz \\
             --threads ${task.cpus} \\
             > ${sample}.porechop.log 2>&1
    """
}
