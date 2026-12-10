# Decision Record: local-ai-setup-maintenance-strategy

## Metadata
- Created At: 2026-10-28
- Scope: Upstream version discovery and safe promotion of local AI setup updates.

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

### Entry 0001 (2026-10-28)
- Why now: Reviewing the many exact release, commit, runtime, and checksum pins raised a concern that keeping each upstream source current requires repeated manual research.
- Findings / trade-offs:
  - Upstream metadata is not uniform. On 2026-10-28, GitHub's latest stable release endpoints returned llama.cpp v0.8.0 and Ollama v0.40.12, while vLLM v0.32.0 and ComfyUI v0.43.0 matched the current selected releases. SD.Next has no GitHub latest-release entry; its current source is a commit on `master`. A single tag-only resolver therefore cannot cover all five applications.
  - Some integrity metadata can be collected automatically: the Ollama v0.40.12 release asset API exposes a SHA-256 digest. That is not guaranteed for every upstream artifact, so missing integrity metadata must not be presented as verified.
  - Host ROCm, Python, AMD PyTorch wheels, and the vLLM wheel set are coupled by Ubuntu/kernel/GPU, Python ABI, and ROCm compatibility. Selecting the numerically newest release for each component independently would not establish a supported stack.
  - The current installer, tests, and decision records contain deliberate exact pins and compatibility checks; no version-discovery command or scheduled update workflow exists. Existing decisions also require reproducible pinned installs, preservation of incompatible existing state, and runtime smoke checks.
- Current conclusion: Candidate direction: add a read-only `--check-updates` mode that uses source-specific official metadata to report the current approved pin, available candidate, provenance/date, available integrity data, and an explicit compatibility state. Use stable releases where provided; for commit-only sources such as SD.Next, report the branch head as informational/manual-review data rather than a validated release. Resolve ROCm/Python/wheel candidates from their vendor metadata as a compatible set, not as independent latest versions. Missing or failed metadata must be reported as unknown, not as "up to date." Normal installation must continue using exact approved pins and must not install or promote a discovered candidate. Promote a candidate only after compatibility review of the complete host/app runtime and the required target smoke checks.
- Promotion to DECISIONS.yml: Pending discussion-validation; consider one maintenance decision for read-only discovery and a sub-decision separating available candidates from validated install pins. No current version pin is proposed for promotion.
- Evidence / references:
  - GitHub latest-release metadata queried with `gh api` on 2026-10-28: [llama.cpp v0.8.0](https://github.com/ggml-org/llama.cpp/releases/tag/v0.8.0), [Ollama v0.40.12](https://github.com/ollama/ollama/releases/tag/v0.40.12), [vLLM v0.32.0](https://github.com/vllm-project/vllm/releases/tag/v0.32.0), and [ComfyUI v0.43.0](https://github.com/Comfy-Org/ComfyUI/releases/tag/v0.43.0).
  - [Ollama latest-release API](https://api.github.com/repos/ollama/ollama/releases/latest) returned the ROCm archive asset digest `sha256:5862ce3425b73947675659a026cf5b237bbd1774ff4f738c406ddeec517dc475`.
  - [SD.Next latest-release API](https://api.github.com/repos/vladmandic/automatic/releases/latest) returned 404; its [master branch head](https://api.github.com/repos/vladmandic/automatic/commits/master) was commit `936d0d84b8f72c4467f5b100b3f0970643c0d78d`.
  - [Prior implementation decision record](./local-ai-setup-implementation.md) documents the host/app runtime constraints and the need for target smoke validation.

## Append Template (Copy and Append at EOF)

### Entry {next-sequence} ({timestamp})
- Why now:
- Findings / trade-offs:
- Current conclusion:
- Promotion to DECISIONS.yml:
- Evidence / references (optional):

### Entry 0002 (2026-10-28)
- Why now: The pre-promotion audit checked the candidate direction against the active install, compatibility, integrity, and existing-state contracts.
- Findings / trade-offs:
  - The check mode should be runnable without the target CPU/GPU, kernel, Python manager, or sudo preflight; collecting release metadata does not require the install host and should not be blocked by it.
  - "Latest available" and "compatible/validated" are different states. A failed or incomplete query must be reported as unknown, and a commit-only upstream must not be presented as a stable release.
  - The focus is source-specific candidate discovery and a safe pin-promotion gate. Changing current pins, installing latest versions, and adding a scheduled workflow/cadence are intentionally outside this discussion.
- Current conclusion: PASS for promotion. Add a read-only `--check-updates` mode that only reports candidates and evidence, does not alter system/app installations or approved pins, and is independent of hardware preflight. Keep normal installation on exact approved pins. Candidate approval still requires integrity review, full-stack compatibility assessment, and target runtime smoke checks.
- Promotion to DECISIONS.yml: Add `maintenance-001-version-discovery` with concise sub-decisions for source-specific provenance and unknown results, unchanged pinned installation, and the compatibility/integrity gate for promoting candidates.
- Evidence / references (optional): Existing `platform-002`, `applications-001`, `runtime-001`, `installation-001`, and `testing-001` contracts; GitHub release API results summarized in Entry 0001.

### Entry 0003 (2026-10-28)
- Why now: The validated maintenance direction was promoted into the canonical project decision list.
- Findings / trade-offs: `maintenance-001-version-discovery` separates source-specific candidate discovery from approved installation pins and requires a compatibility gate before promotion. The current version pins and supported platform were not changed.
- Current conclusion: Upstream availability is now explicitly treated as discovery evidence, not proof of compatibility or authorization to upgrade.
- Promotion to DECISIONS.yml: Promoted `maintenance-001-version-discovery` and sub-decisions `maintenance-001-1-source-specific-metadata`, `maintenance-001-2-pinned-installation`, and `maintenance-001-3-candidate-validation`.
- Evidence / references (optional): [Canonical decisions](../DECISIONS.yml) and [Japanese mirror](../.docs/ja/DECISIONS.yml).

### Entry 0004 (2026-10-28)
- Why now: The promoted maintenance policy was implemented in the root installer.
- Findings / trade-offs:
  - `--check-updates` reads official GitHub metadata for the latest stable releases of llama.cpp, Ollama, vLLM, and ComfyUI, and the default-branch commit for SD.Next. It reports current pins, candidates, dates, sources, available integrity data, and compatibility state.
  - Failed or incomplete source metadata is reported as `UNKNOWN` and makes the check exit non-zero. Missing candidate artifact digests remain explicitly unknown; candidates are never installed or promoted by the command.
  - The mode bypasses installer preflight and requires only curl and system Python 3; it does not require sudo or a Python manager. The coupled ROCm/Python/PyTorch pins are shown as compatibility context and are not independently advanced.
- Current conclusion: Update discovery is metadata-only; exact pins and the no-argument installation path remain unchanged. Mocked tests cover release/commit metadata and unknown results; live public metadata requests for all five application sources succeeded.
- Promotion to DECISIONS.yml: The maintenance decisions now reflect the implemented behavior and are marked `✅️Implementation Approved`.
- Evidence / references (optional): [Installer](../install.sh), [behavior tests](../install.test.sh), [canonical decisions](../DECISIONS.yml), and [Japanese mirror](../.docs/ja/DECISIONS.yml).

### Entry 0005 (2026-10-28)
- Why now: A final scope-alignment pass extended update discovery to the coupled runtime sources before closeout.
- Findings / trade-offs:
  - ROCm package candidates require a common version for both pinned host packages; Python candidates stay within the pinned minor series; image PyTorch candidates are grouped from one AMD ROCm release and CPython ABI wheel index.
  - Runtime candidates remain unvalidated. Integrity metadata missing from a source is shown as `UNKNOWN`; the separate vLLM wheel set remains manual review because its AMD wheel index is commit-specific.
  - The expanded mode uses `dpkg` only for Debian package-version ordering and still bypasses install preflight, sudo, and Python managers.
- Current conclusion: The report now covers the host ROCm package pair, Python minor series, image PyTorch wheel set, four stable application release feeds, and SD.Next's default-branch commit. It never installs candidates or changes approved pins. Shell tests, mocked failure cases, and live metadata requests passed.
- Promotion to DECISIONS.yml: Maintenance decisions remain `✅️Implementation Approved` after the scope-alignment extension.
- Evidence / references (optional): [Installer](../install.sh), [behavior tests](../install.test.sh), [canonical decisions](../DECISIONS.yml), and [Japanese mirror](../.docs/ja/DECISIONS.yml).

### Entry 0006 (2026-11-01)
- Why now: The same review found that candidate integrity data is parsed and then discarded, and that Python.org and AMD wheel sources publish no digests. How missing digests are reported changes the exit status of every run.
- Findings / trade-offs:
  - Each `wse_check_*` parses integrity data, then prints a hard-coded `NOT VALIDATED` or `MANUAL REVIEW` state ([install.sh](../install.sh) L3183–L3399). Parsed `UNKNOWN (...)` integrity values are never shown, although Entry 0005 already requires missing integrity metadata to be shown as `UNKNOWN`.
  - The Python.org release directory checked publishes `.asc`, `.sig`, `.sigstore`, `.crt`, and `.spdx.json` files, but no SHA-256 file. The AMD ROCm wheel index lists wheel names without digests. The installer comment for Python says the same. Under the earlier choice of `UNKNOWN` with non-zero exit, the Python and Image PyTorch rows would fail every run.
  - Entry 0004 makes failed or incomplete metadata non-zero. A source that publishes no digest has not failed to answer, so treating it as a failure would merge two different conditions.
  - The user chose: missing digests show `UNKNOWN` with a stderr diagnostic and keep exit status 0; discovery or metadata failure keeps the non-zero exit. Promotion still requires source-specific integrity review under `maintenance-001-3-candidate-validation`, so `UNKNOWN` integrity blocks promotion.
- Current conclusion: Candidate integrity cases: missing digest → `UNKNOWN` with a diagnostic, exit 0; fetch or parse failure → `UNKNOWN` with a diagnostic, non-zero exit. Check mode never promotes a candidate with unknown integrity. Validation against this conclusion: PASS for promotion. It keeps the read-only and no-promotion rules intact and does not merge two different conditions.
- Promotion to DECISIONS.yml: promoted -> `maintenance-001-6-candidate-discovery-failure`, `maintenance-001-7-candidate-integrity-unknown`.
- Evidence / references (optional): [installer](../install.sh) (integrity handling in `wse_check_*`); [canonical decisions](../DECISIONS.yml); [Python.org 3.12.16 release directory](https://www.python.org/ftp/python/3.12.16/); [AMD ROCm manylinux index](https://repo.radeon.com/rocm/manylinux/rocm-rel-7.2.1/).

### Entry 0007 (2026-11-01)
- Why now: Discussion-validation before promotion of the candidate-discovery-failure and candidate-integrity-unknown decisions.
- Findings / trade-offs:
  - The header of Entry 0006 duplicated the number `0003` at the end of this file. It was renumbered to 0006; no content changed.
  - Code path re-checked: `wse_check_sdnext_head` ([install.sh](../install.sh) L3193–L3245) shows candidates as `new branch revision` or `same as current`, so check output contains no commit hash. It prints integrity as a fixed `MANUAL REVIEW`, confirming the discarded-integrity gap in Entry 0006.
  - Spec check: `maintenance-001-3-candidate-validation` blocks promotion without source-specific integrity review. UNKNOWN integrity therefore blocks promotion, which fits the `unknown_exit_zero` choice.
  - Gap found: the non-zero exit for candidate discovery failure is not in `DECISIONS.yml`. `maintenance-001-1-source-specific-metadata` states it only for present state. Entry 0004 records it, but a record alone is not binding. `maintenance-001-6` makes it explicit.
  - Boundary: a missing digest is not incomplete metadata. Incomplete means a required field for the candidate row (version, date, or commit) is missing. Malformed or unreadable digest data counts as a discovery failure.
  - The Python.org and full AMD listing checks are partial. The decision does not depend on them, because it applies to any source that publishes no digest.
- Current conclusion: PASS for promotion. Broad-scan coverage was checked against the audit gaps, and the narrowed focus (candidate discovery only; no pin changes, no installs, no scheduling) is justified. Promotion targets are unchanged: `maintenance-001-6-candidate-discovery-failure` and `maintenance-001-7-candidate-integrity-unknown`. `maintenance-001-3` needs no change.
- Promotion to DECISIONS.yml: add both as sub-decisions under `maintenance-001-version-discovery`, with status `⚠️Discussion Approved` and link to this record.
- Evidence / references (optional): [installer](../install.sh); [canonical decisions](../DECISIONS.yml).

### Entry 0008 (2026-11-01)
- Why now: Implementation-validation before closeout of `maintenance-001-6-candidate-discovery-failure` and `maintenance-001-7-candidate-integrity-unknown`.
- Findings / trade-offs:
  - Release metadata ([install.sh](../install.sh) `wse_parse_release_metadata`): no expected asset, a missing asset, or a missing or empty digest returns `UNKNOWN` for integrity. A present but malformed digest is a discovery failure.
  - AMD ROCm packages: both packages are validated. Missing digests return `UNKNOWN`. Malformed digests are a discovery failure.
  - Python.org and image wheel parsers now return `UNKNOWN:` prefixed integrity instead of discarding it.
  - `wse_report_candidate_row` prints `NOT VALIDATED (integrity UNKNOWN)` and a stderr diagnostic. It does not increment the discovery-failure counter, so the exit status stays 0. Discovery failures still increment it, so check mode exits non-zero.
  - Judgment call: SD.Next keeps `MANUAL REVIEW` with no integrity cell, because it has no digest source. This is the only candidate row without an integrity state.
- Current conclusion: PASS for implementation. The malformed-digest case is covered by a test (`a malformed candidate digest is a discovery failure`), and the suite passes 63/63 with exit 0.
- Promotion to DECISIONS.yml: none new. The implementation follows `maintenance-001-6` and `maintenance-001-7` as written.
- Evidence / references (optional): [installer](../install.sh); [behavior tests](../install.test.sh); [canonical decisions](../DECISIONS.yml).
