# Decision Record: local-ai-setup-installed-label-source

## Metadata
- Created At: 2026-11-01
- Scope: Source of installed application labels and the Python-manager-absent state in `install.sh --check-updates` and install-time existing-state logs.

## Notes
- This file is append-only discussion history.
- Do not add mutable tracking fields here (status, remaining work, open action items).
- Do not keep open-question backlogs here. If clarification is needed, ask in chat and append the resolved facts.
- If a fact becomes a binding implementation constraint, promote it to DECISIONS.yml.
- Keep each entry as short as the discussion allows.
- Evidence and detailed promotion metadata are optional; omit them when the entry stays clear without them.

Record boundary guidance:
- Keep one record focused on one cohesive decision theme. If an independent question, component, or follow-up appears, start a new record with a new `discussion-id` instead of extending unrelated history. Mention the prior record in `Evidence / references` when the new discussion continues from it.
- Use a practical reviewability signal: when a record reaches roughly 10 entries or 1,000 words, close it at a natural boundary and continue in a new record with a new `discussion-id`. This is a heuristic, not a hard parser-enforced limit; stay in the current record only when the next same-theme entry remains concise and reviewable.

Append rules:
- Append at EOF only; do not edit earlier sections.
- Do not add status tracking or remaining-work items.

## Entry List

### Entry 0001 (2026-11-01)
- Why now: A spec-conformance review of installed-version reporting found that the label source fails on real shallow checkouts. The existing tests pass because they mock `git describe` and `llama-cli --version`.
- Findings / trade-offs:
  - ComfyUI, SD.Next, and llama.cpp are fetched as pinned shallow checkouts with `git fetch --depth 1 --no-tags` ([install.sh](../install.sh) L1490). A local reproduction (a throwaway repository with exact tag `v1.0`, fetched the same way) produced no tag, and `git describe --tags --exact-match` exited 128. The report path ([install.sh](../install.sh) L3008, L3013) therefore cannot read a tag from these checkouts. This corrects the Entry 0003 conclusion in [installed-version-reporting](./local-ai-setup-installed-version-reporting.md), which assumed a readable tag.
  - Upstream `llama-cli --version` prints `version: <build number> (<short hash>)` and a `LLAMA_COMMIT` line. The build number has no `X.Y.Z` form, so the semver extraction at [install.sh](../install.sh) L2976 returns no label. This is based on the upstream output format; the binary was not run on this host.
  - Install-time existing-state logs print short git hashes for ComfyUI and SD.Next (`git rev-parse --short HEAD`, [install.sh](../install.sh) L1567–L1600) and the hash-bearing first line of llama.cpp output. These conflict with the rule against hash identifiers in `maintenance-001-1-source-specific-metadata`.
  - Options: (a) show the approved pin tag only when checkout HEAD equals the approved commit; (b) fetch tags during the check (writes `.git` and needs network); (c) show UNKNOWN for every git checkout. The user chose (a). SD.Next has an approved commit but no approved tag, so it stays UNKNOWN, as already recorded.
- Current conclusion: An installed application label is the approved tag when checkout HEAD equals the approved commit. Otherwise it is `UNKNOWN` with a diagnostic. Install-time logs use the same rule. Neither output shows a commit or hash. Validation against this conclusion: PASS for promotion. It fits the no-hash, Installed-column, and read-only constraints, and it adds no network access to check mode. Implementation tests need real-shape fixtures instead of the current mocks.
- Promotion to DECISIONS.yml: promoted -> `maintenance-001-1-source-specific-metadata` (scope extended to install-time logs), `maintenance-001-4-installed-label-source`.
- Evidence / references (optional): Local `git describe` reproduction in a temporary directory (removed afterward); [installer](../install.sh); [behavior tests](../install.test.sh).

### Entry 0002 (2026-11-01)
- Why now: The same review found that Python is reported as `Not Installed` when neither managed-Python tool exists.
- Findings / trade-offs:
  - `wse_inspect_installed_python` returns `Not Installed` when neither `proto` nor `mise` exists ([install.sh](../install.sh) L2818–L2824). `installation-001-5-detection-scope` detects Python through the selected manager, so with no manager the absence of Python is not confirmed. `maintenance-001-1-source-specific-metadata` allows `Not Installed` only for confirmed absence.
  - `maintenance-001-version-discovery` forbids requiring a Python manager for `--check-updates`, so check mode must still run. Install mode already stops with a prerequisite error under `runtime-001-per-app-python-pytorch` and must not install a manager.
  - The user chose `UNKNOWN` for this case.
- Current conclusion: With neither manager present, the Installed Python cell is `UNKNOWN` with a diagnostic and non-zero exit. Check mode still runs without a manager. Install mode is unchanged. Validation against this conclusion: PASS for promotion. Both requirements hold together without installing or requiring a manager.
- Promotion to DECISIONS.yml: promoted -> `maintenance-001-5-python-manager-absence`.
- Evidence / references (optional): [installer](../install.sh); [behavior tests](../install.test.sh) (Python `Not Installed` assertion near L1378).

## Append Template (Copy and Append at EOF)

### Entry {next-sequence} ({timestamp})
- Why now:
- Findings / trade-offs:
- Current conclusion:
- Promotion to DECISIONS.yml:
- Evidence / references (optional):

### Entry 0003 (2026-11-01)
- Why now: Discussion-validation before promotion of the label-source and Python-manager-absence decisions, including the user's SD.Next choice.
- Findings / trade-offs:
  - Upstream tags match the approved pins, checked read-only with `git ls-remote`: llama.cpp `v0.7.0` peels to `620d2225…`, and ComfyUI `v0.43.0` points to `426f5eea…`. SD.Next has a commit pin only and no tag.
  - Scope gap found: `applications-001-1-release-pins` also pins Ollama v0.40.11 and vLLM 0.32.0. Neither is a git checkout, so the HEAD rule does not apply. Each keeps its version-report source (`ollama --version` and the installed package version), which prints no hash. An unreadable version is UNKNOWN.
  - Entry 0001 promotion target amended: `maintenance-001-1-source-specific-metadata` is not extended. The label rule goes in a new `maintenance-001-4-installed-label-source` that covers check output and install-time logs. This keeps the approved parent text unchanged.
  - Exit scope made explicit: in check mode, UNKNOWN exits non-zero (existing `maintenance-001-1` rule). In install-time logs, the label is informational and does not change the install result, because preservation is governed by `installation-001-2-existing-state`.
  - SD.Next (user choice): show `approved revision` when checkout HEAD equals the approved commit, with no hash and exit 0. Otherwise show UNKNOWN with a diagnostic and non-zero exit in check mode. This uses the same wording the check code already uses for SD.Next (`wse_check_sdnext_head`).
  - The rule reads HEAD with local `git rev-parse` only. It uses no fetch, tag lookup, or `git describe`.
  - The unverified `llama-cli --version` format from Entry 0001 is no longer used by this rule, so it does not block promotion.
- Current conclusion: PASS for promotion. Checked: broad-scan coverage (audit gaps mapped to Entries 0001–0002 and to the maintenance-strategy and install-idempotency records; Ollama/vLLM scope added), narrowed focus (exclusions explicit), and contract fit (no hash display, Not Installed only on confirmed absence, UNKNOWN with non-zero exit in check mode, read-only, check mode runs without a manager). Entry 0002 also passes: check mode still runs without a manager, and install mode keeps the `runtime-001` prerequisite error. Implementation tests need real-shape fixtures instead of the current mocks.
- Promotion to DECISIONS.yml: add `maintenance-001-4-installed-label-source` (replaces the Entry 0001 target) and `maintenance-001-5-python-manager-absence` (Entry 0002), with status `⚠️Discussion Approved` and link to this record. Leave the `maintenance-001-1` text unchanged.
- Evidence / references (optional): [applications-001-1 pins](../DECISIONS.yml); [check-mode SD.Next path](../install.sh) (L3193–L3245); `git ls-remote --tags` results above.

### Entry 0004 (2026-11-01)
- Why now: Implementation-validation before closeout of the label-source and Python-manager-absence decisions.
- Findings / trade-offs:
  - Implemented in [install.sh](../install.sh): `wse_resolve_git_app_label` and `wse_resolve_local_app_label` derive the label from `git -C <dir> rev-parse HEAD` for git checkouts, from `ollama --version` for Ollama, and from the installed package version for vLLM. Git labels show the approved tag, or `approved revision` for SD.Next. The `git describe` path (`wse_get_local_app_report_version`) was removed, and no `describe` call remains.
  - Correction to the earlier plan: I had planned to keep the full commit in the three install-time `Preparing … at <commit>` logs (llama.cpp, ComfyUI, SD.Next). On review this conflicts with the user's choice to remove install-time hash display and with `maintenance-001-1`, which forbids commit or hash identifiers. The commit was removed from those logs. The pin constants are unchanged.
  - Python with no manager: `wse_inspect_installed_python` now reports `UNKNOWN` through `wse_report_installed_unknown`, not `Not Installed`.
  - Residual risk: the `ollama --version` output format is not verified on this host. The tests use mocks.
- Current conclusion: PASS for implementation. [install.test.sh](../install.test.sh) asserts the tag and `approved revision` labels, asserts that the git mock never receives `describe`, and covers the no-manager `UNKNOWN` case. The suite passes 63/63 with exit 0 from a scratch directory.
- Promotion to DECISIONS.yml: none new. The implementation follows `maintenance-001-4-installed-label-source` and `maintenance-001-5-python-manager-absence` as written.
- Evidence / references (optional): [installer](../install.sh); [behavior tests](../install.test.sh); [canonical decisions](../DECISIONS.yml).
