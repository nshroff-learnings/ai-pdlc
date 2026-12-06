# AI PDLC V2
Local GitHub Copilot agents, skills and PowerShell 7+ only. Open this folder in VS Code. Copy config/repositories.json to config/repositories.local.json and set authorized local repo paths and mandatory documents. Use read-only cloud credentials. In Copilot Chat select an agent-capable harness with terminal and skill support, type `/ai-pdlc Enable workload identity for Payments API`. If slash discovery fails, open SKILL.md and ask Copilot to follow it; verify your installed version supports skills. Subagent support varies; fallback is explicit manual agent selection, not simulated delegation.

## Workflow
Interactive intake -> approved intake -> PO requirements -> approved requirements -> lead design -> approved design -> specialist work -> validation -> independent judge -> approved delivery -> complete. Use `/ai-pdlc resume <id>` or `/ai-pdlc status <id>`. Approvals require explicit user confirmation and exact artifact hash. State and memory live under ignored runs/. Existing V1 runs are not migrated.

## Local verification
Run `pwsh -File scripts/Test-V2.ps1`. Then test slash discovery and real subagent delegation in VS Code. Review terminal commands before approving. The PowerShell gate validates artifact hashes and declared validation results, not authenticity of human identity or evidence. Local files and prompts are not a security boundary. No live AKS/Splunk adapters, automated LLM evaluation runner, vector retrieval or enterprise deployment included. Evaluation fixtures are manual replay cases. No production changes permitted. See core/protocol.md.
