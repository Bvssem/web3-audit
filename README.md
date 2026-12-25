# Web3 Audit Lab — Smart Contract Exploit & AI-Assisted Audit Harness

[![Smart Contract Security CI](https://github.com/Bvssem/web3-audit/actions/workflows/security-ci.yml/badge.svg)](https://github.com/Bvssem/web3-audit/actions/workflows/security-ci.yml)


Reproducible smart contract security lab: vulnerable contracts, Foundry exploit PoCs, Slither static analysis, and AI-assisted audit reports via a local OmniRoute gateway.

## Stack
- Solidity 0.8.20 + Foundry
- Slither
- Python 3
- OmniRoute local gateway (OpenAI-compatible API)

## Quick Start
```bash
cp .env.example .env
# put your OmniRoute endpoint key into .env

forge install foundry-rs/forge-std
forge test -vvvv
bash scripts/run_slither.sh
python3 scripts/ai_audit.py contracts/VulnerableVault.sol
python3 scripts/generate_index.py
```

## Vulnerabilities Demonstrated
| Contract | Vulnerability | Exploit Test |
|---|---|---|
| VulnerableVault.sol | Reentrancy | test/VaultExploit.t.sol |
| AccessControlFlaw.sol | Missing access control | test/AccessControl.t.sol |
| DelegatecallProxy.sol | Arbitrary delegatecall | test/Delegatecall.t.sol |

## Write-Up

Full methodology and findings summary: [`docs/WRITEUP.md`](./docs/WRITEUP.md)
