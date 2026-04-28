#!/usr/bin/env nextflow
/*
 * nanoAssemblyQC
 * Nanopore long-read bacterial genome assembly & characterization pipeline
 */

nextflow.enable.dsl = 2

include { NANOPLOT_RAW    } from './modules/nanoplot_raw.nf'
include { PORECHOP        } from './modules/porechop.nf'
include { NANOPLOT_TRIM   } from './modules/nanoplot_trim.nf'
include { FLYE            } from './modules/flye.nf'
include { QUAST           } from './modules/quast.nf'
include { PROKKA          } from './modules/prokka.nf'
include { ABRICATE_AMR    } from './modules/abricate_amr.nf'
include { ABRICATE_PLASMID } from './modules/abricate_plasmid.nf'
include { MULTIQC         } from './modules/multiqc.nf'
include { REPORT          } from './modules/report.nf'

log.info """
=========================================
 nanoAssemblyQC  v1.0.0
=========================================
 reads        : ${params.reads}
 outdir       : ${params.outdir}
 genome_size  : ${params.genome_size}
 threads      : ${params.threads}
=========================================
""".stripIndent()

workflow {

    // Input: directory of fastq(.gz) OR a single file via --reads
    reads_ch = Channel
        .fromPath(params.reads, checkIfExists: true)
        .map { f -> tuple(f.simpleName, f) }

    // 1. Raw QC
    raw_qc = NANOPLOT_RAW(reads_ch)

    // 2. Adapter trimming
    trimmed = PORECHOP(reads_ch)

    // 3. QC of trimmed reads
    trim_qc = NANOPLOT_TRIM(trimmed.reads)

    // 4. Assembly
    assembly = FLYE(trimmed.reads)

    // 5. Assembly QC
    quast = QUAST(assembly.contigs)

    // 6. Characterization
    prokka  = PROKKA(assembly.contigs)
    amr     = ABRICATE_AMR(assembly.contigs)
    plasmid = ABRICATE_PLASMID(assembly.contigs)

    // 7. MultiQC aggregate
    mqc_in = raw_qc.stats
        .mix(trim_qc.stats)
        .mix(quast.report)
        .mix(prokka.txt)
        .map { it[1] }
        .collect()

    multiqc = MULTIQC(mqc_in)

    // 8. Final HTML+PDF report
    report_in = raw_qc.stats
        .join(trim_qc.stats)
        .join(quast.report)
        .join(prokka.txt)
        .join(amr.tsv)
        .join(plasmid.tsv)
        .join(assembly.info)

    REPORT(report_in, multiqc.html)
}

workflow.onComplete {
    log.info "Pipeline complete. Results: ${params.outdir}"
    log.info "Final report: ${params.outdir}/report/report.html (and report.pdf)"
}
