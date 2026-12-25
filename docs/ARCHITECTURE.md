# Architecture

1. Target Layer — intentionally vulnerable Solidity contracts.
2. Proof Layer — Foundry exploit PoCs.
3. Static Analysis Layer — Slither outputs.
4. AI Audit Layer — combines source + Slither output and calls OmniRoute.
5. Routing Layer — OmniRoute local gateway (Kiro/Claude + fallbacks).
6. CI/CD Layer — GitHub Actions runs Foundry tests and Slither on push.
