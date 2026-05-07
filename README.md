[![Nextflow](https://img.shields.io/badge/nextflow-%E2%89%A523.04-brightgreen.svg)](https://www.nextflow.io/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
![Platform](https://img.shields.io/badge/platform-linux-lightgrey)
[![install with bioconda](https://img.shields.io/badge/install%20with-bioconda-brightgreen.svg?style=flat)](http://bioconda.github.io/recipes/python-nextflow/README.html)

# nanoAssemblyQC

A **Nextflow** pipeline for Oxford Nanopore bacterial genome
assembly and characterization. Tools are installed automatically via **Conda**.

## Workflow

```
raw fastq ──► NanoPlot (raw QC)
          └─► Porechop (adapter trim) ──► NanoPlot (trimmed QC)
                                      └─► Flye (assembly)
                                              ├─► QUAST   (assembly QC)
                                              ├─► Prokka  (annotation)
                                              ├─► ABRicate (AMR — NCBI db)
                                              └─► ABRicate (plasmids — PlasmidFinder)
                              ────────────► MultiQC (aggregate)
                              ────────────► HTML + PDF report (Jinja2 + WeasyPrint)
```

## Requirements for this pipeline (should be installed on your machine) 

- [Nextflow](https://www.nextflow.io/) ≥ 23.04
- [Conda](https://docs.conda.io/)

The `-profile conda` option will create an environment for each tool
on first run (no manual installs needed).

## Quick start

```bash
git clone https://github.com/viskky/nanoAssemblyQC.git
cd nanoAssemblyQC

## Create and activate conda environment

conda env create -f environment.yml -n nanoAssemblyQC
conda init --all
conda activate nanoAssemblyQC


# Run on your reads while indicating the directory path (single fastq.gz) and other parameters (look below)
nextflow run nanoAssemblyQC.nf \
    -profile conda \
    --reads "path to/*.fastq.gz" \
	--threads 8 \
    --genome_size 5m \
    --outdir results
```

### Parameters

| Parameter        | Default                  | Description                              |
|------------------|--------------------------|------------------------------------------|
| `--reads`        | `path to/*.fastq.gz`     | Input Nanopore reads (glob or path)      |
| `--outdir`       | `results`                | Output directory                         |
| `--genome_size`  | `5m`                     | Estimated genome size for Flye           |
| `--threads`      | `8`                      | CPUs per process                         |
| `--flye_mode`    | `--nano-raw`             | `--nano-raw`/ `--nano-hq`/ `--nano-corr` |

### Process editable

default `memory - 64GB`

This can be changed in the `nextflow.config` file depending on your machine's RAM for fast computation


### Profiles

- `-profile conda` — per-process conda envs (available)


## Output layout

```
results/
├── qc/
│   ├── raw/<sample>/        # NanoPlot raw reports
│   └── trimmed/<sample>/    # NanoPlot trimmed reports
├── trimmed/                 # Porechop-trimmed fastq.gz
├── assembly/<sample>/       # Flye assembly + assembly_info.txt
├── quast/<sample>/          # QUAST assembly QC
├── prokka/<sample>/         # Annotation (gff/gbk/txt/...)
├── abricate/
│   ├── amr/<sample>.amr.tsv
│   └── plasmid/<sample>.plasmid.tsv
├── multiqc/multiqc_report.html
├── report/<sample>_report.html
├── report/<sample>_report.pdf
└── pipeline_info/           # Nextflow execution report/timeline/dag
```


## License

MIT
