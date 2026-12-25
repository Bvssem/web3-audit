# Write-Up — Web3 Audit Lab

## Goal
Demonstrate offensive smart contract security skills end-to-end:
find → prove → analyze → report → verify in CI.

## Methodology

| Phase | Tool | Output |
|---|---|---|
| Target authoring | Solidity 0.8.20 | 3 intentionally vulnerable contracts |
| Exploit proof | Foundry (`forge test -vvvv`) | 3 passing PoCs with full traces |
| Static analysis | Slither (102 detectors) | `reports/slither.txt` + `slither.json` |
| AI-assisted audit | OmniRoute -> `kiro/claude-sonnet-4.5` | `reports/audit_*.md` |
| CI gate | GitHub Actions | `forge test` + Slither on every push |

## Findings Summary

### 1. Reentrancy — `VulnerableVault.withdraw()`
- **Root cause**: `balances[msg.sender] = 0` executes **after** `msg.sender.call{value: amount}("")`.
- **Exploit**: `VaultAttacker.receive()` recursively re-enters `withdraw()` until the vault is empty.
- **Result**: Vault balance goes from 3 ETH -> 0 in one transaction.
- **Fix**: Checks-Effects-Interactions + `ReentrancyGuard`.

### 2. Broken Access Control — `AccessControlFlaw`
- **Root cause**: `setOwner()` and `withdrawAll()` have no modifier; any address can call them.
- **Exploit**: attacker overwrites `owner`, then drains the entire treasury.
- **Fix**: `onlyOwner` modifier + zero-address validation.

### 3. Arbitrary Delegatecall — `DelegatecallProxy`
- **Root cause**: `execute(target, data)` performs `target.delegatecall(data)` with no target whitelist.
- **Exploit**: attacker passes a `MaliciousLogic.hijack()` payload -> slot 0 (`owner`) is overwritten.
- **Fix**: whitelist targets or use a hardened proxy pattern (UUPS / Transparent).

## AI-Assisted Audit Pipeline


The LLM receives **source code + Slither output** and produces a recruiter-readable report. Static findings are cross-mapped to report IDs in the "Slither Mapping" section.

## Reproducing Locally

```bash
forge install foundry-rs/forge-std
forge test -vvvv                       # 3 exploit PoCs pass
bash scripts/run_slither.sh            # slither.txt + slither.json
python3 scripts/ai_audit.py contracts/VulnerableVault.sol
python3 scripts/generate_index.py
Slither catches reentrancy and delegatecall patterns reliably, but manual reasoning is still required to judge exploitability and impact.

AI-generated reports are only useful when fed real static-analysis output — without Slither, the prompt is just an LLM guessing.

Pinning a CI gate to forge test forces every exploit PoC to keep passing after refactors.
