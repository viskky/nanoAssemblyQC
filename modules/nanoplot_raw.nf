process NANOPLOT_RAW {
    tag "$sample"
    conda "${projectDir}/environment.yml"
    publishDir "${params.outdir}/qc/raw/${sample}", mode: params.publish_mode

    input:
    tuple val(sample), path(reads)

    output:
    tuple val(sample), path("nanoplot_raw_${sample}"), emit: stats

    script:
    """
    NanoPlot --threads ${task.cpus} --fastq ${reads} \\
             --outdir nanoplot_raw_${sample} --N50 --prefix raw_${sample}_ \\
             --title "Raw reads: ${sample}" --plots dot
    """
}
