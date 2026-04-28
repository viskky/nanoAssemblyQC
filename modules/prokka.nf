process PROKKA {
    tag "$sample"
    conda "bioconda::prokka=1.14.6"
    publishDir "${params.outdir}/prokka/${sample}", mode: params.publish_mode

    input:
    tuple val(sample), path(contigs)

    output:
    tuple val(sample), path("prokka_${sample}"),                emit: dir
    tuple val(sample), path("prokka_${sample}/${sample}.txt"),  emit: txt
    tuple val(sample), path("prokka_${sample}/${sample}.gff"),  emit: gff

    script:
    """
    prokka --force --outdir prokka_${sample} --prefix ${sample} \\
           --cpus ${task.cpus} ${contigs}
    """
}
