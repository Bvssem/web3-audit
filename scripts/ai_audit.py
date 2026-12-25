#!/usr/bin/env python3
import argparse
import os
from pathlib import Path
import requests

DEFAULT_URL = "http://127.0.0.1:20128/api/v1/chat/completions"
DEFAULT_MODEL = "kiro/claude-sonnet-4.5"


def read_text(path: Path) -> str:
    return path.read_text(encoding="utf-8") if path.exists() else ""


def build_prompt(contract_path: Path, slither_text: str, slither_json: str) -> str:
    code = read_text(contract_path)
    return f"""You are a senior smart contract security auditor.
Perform a professional security audit of the Solidity contract below.
Use the Slither output as supporting evidence.

Format in Markdown:
1. Executive Summary
2. Scope
3. Findings table (Severity | Title | Location | Status)
4. Detailed Findings (Description, Root Cause, Impact, PoC, Recommended Fix)
5. Slither Mapping
6. Recommendations

CONTRACT: {contract_path.name}

```solidity
{code}
```

SLITHER TEXT:
```text
{slither_text[:12000]}
```

SLITHER JSON:
```json
{slither_json[:6000]}
```
"""


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("contract")
    parser.add_argument("--out", default=None)
    parser.add_argument("--model", default=os.getenv("OMNIROUTE_MODEL", DEFAULT_MODEL))
    parser.add_argument("--url", default=os.getenv("OMNIROUTE_URL", DEFAULT_URL))
    args = parser.parse_args()

    contract_path = Path(args.contract)
    if not contract_path.exists():
        raise SystemExit(f"Contract not found: {contract_path}")

    api_key = os.getenv("OMNIROUTE_API_KEY", "")
    if not api_key or api_key.startswith("replace_"):
        raise SystemExit("Set OMNIROUTE_API_KEY first.")

    prompt = build_prompt(
        contract_path,
        read_text(Path("reports/slither.txt")),
        read_text(Path("reports/slither.json")),
    )

    payload = {
        "model": args.model,
        "messages": [
            {"role": "system", "content": "You are a precise smart contract security auditor."},
            {"role": "user", "content": prompt},
        ],
        "temperature": 0.2,
    }
    headers = {"Authorization": f"Bearer {api_key}", "Content-Type": "application/json"}

    print(f"[*] Calling {args.url} with model {args.model} ...")
    resp = requests.post(args.url, headers=headers, json=payload, timeout=180)
    resp.raise_for_status()
    report = resp.json()["choices"][0]["message"]["content"]

    out_path = Path(args.out) if args.out else Path("reports") / f"audit_{contract_path.stem}.md"
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(report, encoding="utf-8")
    print(f"[+] Saved {out_path}")


if __name__ == "__main__":
    main()
