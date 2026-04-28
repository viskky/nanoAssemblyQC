process ABRICATE_AMR {
    tag "$sample"
    conda "bioconda::abricate=1.0.1"
    publishDir "${params.outdir}/abricate/amr", mode: params.publish_mode

    input:
    tuple val(sample), path(contigs)

    output:
    tuple val(sample), path("${sample}.amr.tsv"), emit: tsv

    script:
    """
    abricate --db ncbi --threads ${task.cpus} ${contigs} > ${sample}.amr.tsv
    """
}
