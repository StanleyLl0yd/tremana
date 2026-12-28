# TreMana engineering rules

- Work in GitHub branches and pull requests. Do not modify main directly.
- TreMana is a native macOS 27 remote client for Transmission, not a torrent engine.
- Prefer up-to-date stable Swift, Xcode and Apple frameworks; minimize dependencies.
- Maintain legacy Transmission 3.00 / RPC 16 compatibility.
- Do not imply unsupported capabilities are functional.
- Sequential piece download and strict per-file queue are independent requirements.
- Never implement file order by assigning high/medium/low file priorities.
- Do not add category management.
- Never persist or log plaintext credentials. Preserve TLS verification.
- Protect user torrent state: no destructive RPC action without explicit UI intent.
- Add regression tests for behavior and protocol compatibility.
- After each milestone perform a full repository-wide audit, security review,
  code review and refactoring pass (not merely the diff). Record results and CI
  evidence before accepting a milestone.
- English-only code comments, concise documentation and focused commits.

### CI/CD Continuity Policy

- Pending, queued, or running GitHub Actions workflows are temporary execution states, not terminal development blockers.
- Never terminate an otherwise productive development session solely because CI is running.
- Continue independent high-value implementation, testing, review, or remediation while awaiting CI results.
- Enable protected auto-merge for eligible, reviewed, and authorized pull requests.
- Use event-driven workflows for deterministic downstream integration and release steps where appropriate.
- When no independent work remains, use bounded, resource-efficient waiting where supported by the execution environment.
- Resume from existing workflow results without restarting completed work.
- Do not repeatedly poll unchanged workflow states or unnecessarily restart workflows.
- Preserve all required checks, independent approvals, repository protections, security boundaries, full repository-wide audits, and release acceptance criteria.
- If execution limits prevent further waiting, persist exact workflow IDs, commit SHAs, PR numbers, pending checks, and the next executable action in the canonical checkpoint.
- Distinguish temporary CI dependencies from genuine external blockers requiring owner intervention.
