#!/usr/bin/env python3
from pathlib import Path

reports_dir = Path("reports")
reports_dir.mkdir(exist_ok=True)
lines = ["# Audit Reports Index", "", "| Report | File |", "|---|---|"]
for md in sorted(reports_dir.glob("audit_*.md")):
    lines.append(f"| {md.stem.replace('audit_', '')} | [{md.name}](./{md.name}) |")
if len(lines) == 4:
    lines.append("\n_No audit reports generated yet._")
(reports_dir / "README.md").write_text("\n".join(lines) + "\n", encoding="utf-8")
print("[+] reports/README.md updated")
