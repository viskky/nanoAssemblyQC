process ABRICATE_PLASMID {
    tag "$sample"
    conda "bioconda::abricate=1.0.1"
    publishDir "${params.outdir}/abricate/plasmid", mode: params.publish_mode

    input:
    tuple val(sample), path(contigs)

    output:
    tuple val(sample), path("${sample}.plasmid.tsv"), emit: tsv

    script:
    """
    abricate --db plasmidfinder --threads ${task.cpus} ${contigs} > ${sample}.plasmid.tsv
    """
}
