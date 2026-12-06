---
name: shared-memory
description: Persist and retrieve workflow state, findings, evidence, decisions and cross-agent contracts.
---
Use Invoke-PDLC Action Memory to read current workflow records. Use Action Record with Kind answer, finding, evidence, decision, contract, handoff, question or evaluation and InputFile JSON containing agent, summary, sources and status. Records are immutable unique files. Findings and proposed decisions are not approvals. Lead reconciles conflicts by publishing superseding records referencing previous IDs; never delete history. Consumers must verify contracts against approved design. Use approved knowledge only as historical guidance, not authorization. Never store secrets.
