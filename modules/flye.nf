process FLYE {
    tag "$sample"
    conda "bioconda::flye=2.9.3"
    publishDir "${params.outdir}/assembly/${sample}", mode: params.publish_mode

    input:
    tuple val(sample), path(reads)

    output:
    tuple val(sample), path("${sample}_assembly/assembly.fasta"), emit: contigs
    tuple val(sample), path("${sample}_assembly/assembly_info.txt"), emit: info
    path "${sample}_assembly", emit: dir

    script:
    """
    flye ${params.flye_mode} ${reads} \\
         --out-dir ${sample}_assembly \\
         --genome-size ${params.genome_size} \\
         --threads ${task.cpus}
    """
}
