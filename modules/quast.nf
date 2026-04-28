process QUAST {
    tag "$sample"
    conda "bioconda::quast=5.2.0"
    publishDir "${params.outdir}/quast/${sample}", mode: params.publish_mode

    input:
    tuple val(sample), path(contigs)

    output:
    tuple val(sample), path("quast_${sample}"), emit: report

    script:
    """
    quast.py -o quast_${sample} --threads ${task.cpus} -m 200 --labels ${sample} ${contigs}
    """
}
