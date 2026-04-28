process MULTIQC {
    conda "bioconda::multiqc=1.21"
    publishDir "${params.outdir}/multiqc", mode: params.publish_mode

    input:
    path('*')

    output:
    path "multiqc_report.html", emit: html
    path "multiqc_report_data",        emit: data

    script:
    """
    multiqc . -n multiqc_report.html
    """
}
