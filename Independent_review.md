Act as an independent Principal Software Architect, Distributed Systems Engineer, AI Systems Architect and SRE.

Review the proposed contract-driven AI-PDLC architecture in the architecture directory against the actual existing repository.

You are not the original architect. Do not assume the proposed architecture is correct.

Your responsibility is to challenge it aggressively and identify:

* Fundamental architectural flaws.
* Hidden probabilistic dependencies.
* Deterministic controls that can be bypassed.
* Unverified Copilot runtime assumptions.
* Incorrect component boundaries.
* Missing or inadequate contracts.
* State management and concurrency risks.
* Context engineering weaknesses.
* Shared memory consistency issues.
* Approval enforcement gaps.
* Failure recovery limitations.
* Security vulnerabilities.
* Unnecessary architectural complexity.
* Missing regression tests.
* Future scalability and maintainability problems.

Perform an architectural pre-mortem.

Assume the proposed architecture has been implemented and has failed after six months. Identify the most likely reasons.

For each finding, provide:

1. Severity: Critical, High, Medium or Low.
2. Architectural component affected.
3. Supporting evidence.
4. Failure scenario.
5. Business and technical impact.
6. Recommended correction.
7. Required regression test.

Challenge whether each proposed component is necessary. Recommend simpler alternatives where appropriate.

Pay particular attention to whether the deterministic runtime actually owns the complete execution loop or still depends on LLM instruction adherence.

Do not recommend additional prompts as a substitute for deterministic enforcement.

Conclude with one of the following verdicts:

* APPROVED
* APPROVED WITH CONDITIONS
* REQUIRES REDESIGN

Do not modify the implementation. Produce an independent architecture review report for human approval.
