#!/usr/bin/env python3
"""Build a self-contained HTML + PDF report for one sample."""
import argparse, base64, glob, os, re
from pathlib import Path
import pandas as pd
from jinja2 import Template

def read_text(p):
    try: return Path(p).read_text(errors="ignore")
    except Exception: return ""

def parse_nanostats(qc_dir):
    f = next(iter(glob.glob(f"{qc_dir}/*NanoStats.txt")), None)
    if not f: return {}
    stats = {}
    for line in Path(f).read_text().splitlines():
        m = re.match(r"\s*([A-Za-z0-9 ()%>.\-]+?):\s+([0-9.,]+)", line)
        if m: stats[m.group(1).strip()] = m.group(2).strip()
    return stats

def parse_quast(quast_dir):
    f = Path(quast_dir) / "report.tsv"
    if not f.exists(): return {}
    df = pd.read_csv(f, sep="\t", header=0)
    return dict(zip(df.iloc[:,0], df.iloc[:,1].astype(str)))

def parse_assembly_info(p):
    if not Path(p).exists(): return []
    df = pd.read_csv(p, sep="\t")
    return df.to_dict(orient="records")

def parse_tsv(p):
    if not Path(p).exists() or Path(p).stat().st_size == 0: return []
    try:
        df = pd.read_csv(p, sep="\t")
        return df.to_dict(orient="records")
    except Exception:
        return []

def embed_pngs(qc_dir, limit=10):
    imgs = []
    for png in sorted(glob.glob(f"{qc_dir}/*.png"))[:limit]:
        b64 = base64.b64encode(Path(png).read_bytes()).decode()
        imgs.append({"name": Path(png).name, "data": b64})
    return imgs

def main():
    ap = argparse.ArgumentParser()
    for a in ["sample","raw-qc","trim-qc","quast","prokka","amr","plasmid",
              "assembly-info","multiqc","template","out-html","out-pdf"]:
        ap.add_argument(f"--{a}", required=True)
    args = ap.parse_args()

    ctx = {
        "sample":        args.sample,
        "raw_stats":     parse_nanostats(getattr(args,"raw_qc")),
        "trim_stats":    parse_nanostats(getattr(args,"trim_qc")),
        "raw_plots":     embed_pngs(getattr(args,"raw_qc")),
        "trim_plots":    embed_pngs(getattr(args,"trim_qc")),
        "quast":         parse_quast(args.quast),
        "prokka_txt":    read_text(args.prokka),
        "assembly_info": parse_assembly_info(getattr(args,"assembly_info")),
        "amr":           parse_tsv(args.amr),
        "plasmid":       parse_tsv(args.plasmid),
        "multiqc_path":  os.path.basename(args.multiqc),
    }

    tpl = Template(Path(args.template).read_text())
    html = tpl.render(**ctx)
    Path(getattr(args,"out_html")).write_text(html)

    try:
        from weasyprint import HTML
        HTML(string=html, base_url=".").write_pdf(getattr(args,"out_pdf"))
    except Exception as e:
        Path(getattr(args,"out_pdf")).write_bytes(b"")
        print(f"[warn] PDF generation failed: {e}")

if __name__ == "__main__":
    main()
