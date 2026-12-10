# Decision Record: local-ai-setup-update-check-output

## Metadata
- Created At: 2026-10-30
- Scope: Human-readable output for `install.sh --check-updates`.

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
- Why now: The user found the `--check-updates` output too dense for human use and requested only the component name, current value, candidate, and compatibility.
- Findings / trade-offs:
  - The current report prints extra context, source URLs, dates, integrity strings, and explanatory text for eight app/runtime groups. The approved `maintenance-001-1-source-specific-metadata` decision currently requires source/date/integrity details in the report, so the presentation change requires updating that contract.
  - Source-specific metadata, candidate selection, integrity parsing, and the rule that candidates are not compatibility approvals remain necessary. They need not be repeated in every human-facing row.
  - Discovery failures must remain visible as `UNKNOWN`, emit an explicit diagnostic, and cause a non-zero result. The command must remain read-only and preserve the existing pins and preflight behavior.
  - SD.Next has a commit-only upstream. Its row can communicate the pinned/current revision and whether a newer branch revision exists without exposing commit identifiers. PyTorch rows can retain package names and readable version/channel values while omitting build hashes.
- Current conclusion: Candidate direction: display a compact table with only `component`, `current`, `candidate`, and `compatibility` columns; remove narrative/context lines, source/date/integrity fields, commit IDs, hashes, and verbose parenthetical explanations. Keep the same component groups, upstream lookups, candidate logic, compatibility states (`NOT VALIDATED`, `MANUAL REVIEW`, `UNKNOWN`), diagnostics, and non-zero behavior for incomplete discovery. Represent SD.Next revisions descriptively rather than printing their identifiers.
- Promotion to DECISIONS.yml: Pending discussion-validation. Candidate target is `maintenance-001-1-source-specific-metadata`; update it to distinguish internal metadata collection from the concise human-facing output.
- Evidence / references:
  - [Previous maintenance discussion](./local-ai-setup-maintenance-strategy.md)
  - [Canonical decisions](../DECISIONS.yml), especially `maintenance-001-1-source-specific-metadata`, `maintenance-001-2-pinned-installation`, and `maintenance-001-3-candidate-validation`.
  - [Installer](../install.sh) and [behavior tests](../install.test.sh).

### Entry 0002 (2026-10-30)
- Why now: A pre-promotion audit checked the candidate presentation against the complete update-discovery flow and its active maintenance contracts.
- Findings / trade-offs:
  - The bounded scan covered the maintenance decisions, all eight app/runtime report groups, metadata parsing, user-facing success/error output, and existing success/failure tests.
  - The proposed table changes presentation only. Official-source lookups, stable-release selection, integrity parsing, read-only behavior, unchanged pins, and compatibility review requirements remain intact.
  - Failed or incomplete lookups remain explicit through `UNKNOWN`, stderr diagnostics, and a non-zero exit. Source URLs and identifiers are not needed in the normal report.
  - SD.Next's current pin and branch candidate can be compared internally and rendered as descriptive revision labels. No new compatibility or approval claim is introduced.
- Current conclusion: PASS for promotion. Narrowing to the four requested columns is justified by the current output and does not omit a required runtime or application group. Only the source-metadata sub-decision's presentation contract needs updating; the parent read-only contract and candidate-validation gate remain unchanged. The new record owns this presentation history, the child decision owns the binding rule, and `AGENTS.md` only indexes the record.
- Promotion to DECISIONS.yml: Update `maintenance-001-1-source-specific-metadata` to require only component, current, candidate, and compatibility in human-facing output while retaining source-specific internal metadata and unknown/error behavior. Link this child to the present record.
- Evidence / references (optional): Existing `install.test.sh` assertions for metadata success, failure, and missing integrity data; `maintenance-001-2-pinned-installation` and `maintenance-001-3-candidate-validation`.

## Append Template (Copy and Append at EOF)

### Entry {next-sequence} ({timestamp})
- Why now:
- Findings / trade-offs:
- Current conclusion:
- Promotion to DECISIONS.yml:
- Evidence / references (optional):

### Entry 0003 (2026-10-30)
- Why now: The validated four-column presentation contract was implemented and checked against the mocked update-discovery flow.
- Findings / trade-offs:
  - Successful output now contains a header and one row per existing component group with only component, current, candidate, and compatibility.
  - App releases display version values without commit/checksum metadata. SD.Next displays descriptive revision labels, and image PyTorch displays package versions without build hashes.
  - Failed metadata still produces an `UNKNOWN` row, a stderr diagnostic, and a non-zero exit. Source-specific metadata parsing and integrity review data remain internal; no candidate or approved pin is changed.
  - `install.test.sh`, Bash syntax checks, and `git diff --check` pass.
- Current conclusion: The implementation satisfies the promoted display rule while preserving update-discovery behavior and its failure contract.
- Promotion to DECISIONS.yml: `maintenance-001-1-source-specific-metadata` was moved to `⚠️Implementing` for closeout validation.
- Evidence / references (optional): [Installer](../install.sh), [behavior tests](../install.test.sh), and [canonical decision](../DECISIONS.yml).

### Entry 0004 (2026-10-30)
- Why now: Closeout validation checked the executable output, supporting tests, decision mirrors, and record links against the promoted presentation contract.
- Findings / trade-offs:
  - The regression suite confirms exactly one header and eight four-column component rows, and rejects displayed source/date/integrity fields and raw commit/checksum hashes.
  - Mocked failure cases confirm `UNKNOWN`, an explicit stderr diagnostic, and non-zero exit remain intact. Bash syntax, whitespace, and English/Japanese decision ID/status/link checks pass.
  - No live metadata request was needed to validate this presentation-only change; candidate selection and upstream lookup behavior were not modified.
- Current conclusion: Closeout validation passed. The implementation and related artifacts match `maintenance-001-1-source-specific-metadata`; no blocking issues or new binding constraints remain.
- Promotion to DECISIONS.yml: Set `maintenance-001-1-source-specific-metadata` to `✅️Implementation Approved`.
- Evidence / references (optional): [Installer](../install.sh), [behavior tests](../install.test.sh), [canonical decisions](../DECISIONS.yml), and [Japanese mirror](../.docs/ja/DECISIONS.yml).
