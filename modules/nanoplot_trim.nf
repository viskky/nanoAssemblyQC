process NANOPLOT_TRIM {
    tag "$sample"
    conda "${projectDir}/environment.yml"
    publishDir "${params.outdir}/qc/trimmed/${sample}", mode: params.publish_mode

    input:
    tuple val(sample), path(reads)

    output:
    tuple val(sample), path("nanoplot_trim_${sample}"), emit: stats

    script:
    """
    NanoPlot --threads ${task.cpus} --fastq ${reads} \\
             --outdir nanoplot_trim_${sample} --N50 --prefix trim_${sample}_ \\
             --title "Trimmed reads: ${sample}" --plots dot
    """
}
