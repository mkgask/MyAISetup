# Decision Record: local-ai-setup-installed-version-reporting

## Metadata
- Created At: 2026-10-30
- Scope: Installed-version reporting in `install.sh --check-updates`.

## Notes
- This file is append-only discussion history.
- Do not add mutable tracking fields here (status, remaining work, open action items).
- Do not keep open-question backlogs here. If clarification is needed, ask in chat and append the resolved facts.
- If a fact becomes a binding implementation constraint, promote it to DECISIONS.yml.
- Keep each entry as short as the discussion allows.
- Evidence and detailed promotion metadata are optional; omit them when the entry stays clear without them.

Record boundary guidance:
- Keep one record focused on one cohesive decision theme. If an independent question, component, or follow-up appears, start a new record with a new `discussion-id` instead of extending unrelated history. Mention the prior record in `Evidence / references` when the new discussion continues from it.
- Use a practical reviewability signal: when a record reaches roughly 10 entries or 1,000 words, close it at a natural boundary and continue in a new discussion ID. This is a heuristic, not a hard parser-enforced limit; stay in the current record only when the next same-theme entry remains concise and reviewable.

Append rules:
- Append at EOF only; do not edit earlier sections.
- Do not add status tracking or remaining-work items.

## Entry List

### Entry 0001 (2026-10-30)
- Why now: After seeing that `Current` meant an approved pin rather than the installed version, the user requested installed versions first and `Not Installed` when a component is absent.
- Findings / trade-offs:
  - The user selected `Component | Installed | Pinned | Candidate | Compatibility` and wants installed-state reporting for all existing rows: ROCm, managed Python, image PyTorch, and the five AI applications.
  - The active `maintenance-001-version-discovery` contract keeps `--check-updates` read-only, independent of hardware preflight, and usable without sudo or a Python-manager prerequisite. Optional installed-state inspection must not turn these tools into prerequisites or modify installations/pins.
  - The active `installation-001-5-detection-scope` limits system/runtime checks to package/runtime records, Python to the selected manager, PyTorch to app-local environments, and AI application discovery to the invoking project's `local-ai-setup/` tree.
  - An absent target should be distinguishable from a present but partial or uninspectable installation. Do not report `Not Installed` when an existing installation's version query fails; use `UNKNOWN` with an explicit diagnostic. Do not expose commit IDs or hashes in the report.
  - The existing Image PyTorch group covers separate ComfyUI and SD.Next environments. Its installed cell must not imply that both share one version when they differ.
- Current conclusion: Candidate direction: insert an `Installed` column before `Pinned`, retain the approved pin and existing candidate/compatibility fields, and apply the same reporting to all current component groups. Use `Not Installed` only when the applicable authoritative check establishes absence; report an installed but unidentifiable, partial, or uninspectable state as `UNKNOWN`. Follow `installation-001-5-detection-scope`, keep manager/package probes optional, preserve read-only behavior, and never print commit/hash identifiers.
- Promotion to DECISIONS.yml: Pending discussion-validation. Candidate target is `maintenance-001-1-source-specific-metadata`; update its output contract and link this record. Existing installation-detection scope remains governed by `installation-001-5-detection-scope`.
- Evidence / references:
  - [Previous update-output discussion](./local-ai-setup-update-check-output.md)
  - [Canonical decisions](../DECISIONS.yml), especially `maintenance-001-version-discovery`, `maintenance-001-1-source-specific-metadata`, and `installation-001-5-detection-scope`.
  - [Installer](../install.sh), [behavior tests](../install.test.sh), and [idempotency discussion](./local-ai-setup-install-idempotency.md).

## Append Template (Copy and Append at EOF)

### Entry {next-sequence} ({timestamp})
- Why now:
- Findings / trade-offs:
- Current conclusion:
- Promotion to DECISIONS.yml:
- Evidence / references (optional):

### Entry 0002 (2026-10-30)
- Why now: A pre-promotion audit checked the installed-version proposal against the active detection, update-discovery, and no-upgrade contracts.
- Findings / trade-offs:
  - The bounded scan covered all eight report groups, the existing package/runtime and app-local detection helpers, the update-check flow, prior idempotency decisions, and the concise-output tests.
  - The user explicitly chose to retain the approved pin, place `Installed` before it, and include every existing component group. The PyTorch group must expose ComfyUI and SD.Next environments separately when their installed versions differ.
  - Treating absence as `Not Installed` is safe only after an authoritative scoped check. A partial target, unavailable state query, or installed app without a readable non-hash version must be `UNKNOWN`, with diagnostics and a non-zero result.
  - Optional inspection can reuse the existing detection scope without adding sudo, hardware preflight, or Python-manager prerequisites. It must not alter installation or candidate lookup behavior.
- Current conclusion: PASS for promotion. The chosen output serves the user's request and fits existing scope constraints. No additional decision object is needed; update `maintenance-001-1-source-specific-metadata` to add installed/pinned values and the absence/unknown distinction, while relying on `installation-001-5-detection-scope` for detection boundaries.
- Promotion to DECISIONS.yml: Update `maintenance-001-1-source-specific-metadata`, link this record, and preserve the parent read-only contract and existing detection-scope decision.
- Evidence / references (optional): User's selected columns/scope; `installation-001-2-existing-state`, `installation-001-5-detection-scope`, and `maintenance-001-version-discovery`.

### Entry 0003 (2026-10-30)
- Why now: The validated five-column report and scoped installed-state probes were implemented and exercised.
- Findings / trade-offs:
  - The report now shows installed state before the approved pin, candidate, and compatibility for all eight existing component groups.
  - Optional installed-state probes keep update discovery independent of sudo and Python-manager availability. Confirmed absence is `Not Installed`; failed, partial, or unidentifiable state is `UNKNOWN` with diagnostics and a non-zero result.
  - ComfyUI and SD.Next PyTorch environments are reported independently. Build identifiers are removed; an app checkout without an exact readable release tag remains `UNKNOWN` rather than exposing its commit.
  - `bash -n install.sh install.test.sh` and `bash install.test.sh` passed. Tests covered absent and installed versions, optional-probe failures, partial application/PyTorch states, hash suppression, and install-root symlink rejection. Upstream metadata was mocked by the test suite.
- Current conclusion: The implementation matches the promoted output and detection contracts. No additional binding constraint was discovered.
- Promotion to DECISIONS.yml: No further promotion was needed; the implemented behavior is covered by `maintenance-001-1-source-specific-metadata` and the existing `installation-001-5-detection-scope`.
