---
name: ai-pdlc
description: Start, resume, inspect or approve an interactive platform engineering or SRE workflow.
---
# Entry point
Read AGENTS.md and core/protocol.md. Use scripts/Invoke-PDLC.ps1 for state operations. Do not run a new workflow for resume/status/approve. Parse user request, select platform-change, incident, vulnerability, pr-review, optimize or prevent. For a new request run `pwsh -File scripts/Invoke-PDLC.ps1 -Action New -Type <type> -Request <request>` and retain returned ID. Read the matching workflow file. For resume/status use Action Status with WorkflowId. For approve, only after explicit user approval of the displayed artifact, use Action Approve with Stage and the exact displayed SHA256 via ExpectedHash. Never approve on behalf of the user. Stop at each gate.
## Intake
Use context-engineering and shared-memory skills before questioning. Discover authorized repositories and read mandatory and scoped instructions. Invoke intake-agent if supported; otherwise conduct the interview directly in the current chat using intake-discovery skill, explicitly identifying this fallback. Ask 2–4 high-value questions at a time, persist each answer using Action Record -Kind answer -InputFile <JSON>. Update intake.md after each round. Stop and wait for answers. Do not ask for discoverable facts. When all blocking questions are resolved, fill intake.json, run Action CheckIntake and display intake.md and hash. Wait for explicit approval.
## After intake
Use lead-agent as subagent where available; otherwise ask user to select it and provide workflow ID. Follow core/protocol.md. Each agent gets a task-specific context manifest and reads shared memory. Do not simulate delegation or judge. Use Action Advance only when prerequisites pass. Stop at requirements, design and delivery approval gates. No production writes. Record evaluations and propose knowledge only after verified completion.
