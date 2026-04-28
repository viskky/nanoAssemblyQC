process REPORT {
    tag "$sample"
    conda "conda-forge::weasyprint=60.2 conda-forge::jinja2=3.1 conda-forge::pandas=2.2"
    publishDir "${params.outdir}/report", mode: params.publish_mode

    input:
    tuple val(sample),
          path(raw_qc_dir),
          path(trim_qc_dir),
          path(quast_dir),
          path(prokka_txt),
          path(amr_tsv),
          path(plasmid_tsv),
          path(assembly_info)
    path multiqc_html

    output:
    path "${sample}_report.html"
    path "${sample}_report.pdf"

    script:
    """
    python ${projectDir}/bin/build_report.py \\
        --sample ${sample} \\
        --raw-qc ${raw_qc_dir} \\
        --trim-qc ${trim_qc_dir} \\
        --quast ${quast_dir} \\
        --prokka ${prokka_txt} \\
        --amr ${amr_tsv} \\
        --plasmid ${plasmid_tsv} \\
        --assembly-info ${assembly_info} \\
        --multiqc ${multiqc_html} \\
        --template ${projectDir}/assets/report_template.html.j2 \\
        --out-html ${sample}_report.html \\
        --out-pdf  ${sample}_report.pdf
    """
}
