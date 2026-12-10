# Decision Record: local-ai-setup-install-idempotency

## Metadata
- Created At: 2026-10-29
- Scope: Idempotent behavior for the no-argument local AI installer.

## Notes
- This file is append-only discussion history.
- Do not add mutable tracking fields here (status, remaining work, open action items).
- Do not keep open-question backlogs here. If clarification is needed, ask in chat and append the resolved facts.
- If a fact becomes a binding implementation constraint, promote it to DECISIONS.yml.
- Keep each entry as short as the discussion allows.
- Evidence and detailed promotion metadata are optional; omit them when the entry stays clear without them.

Record boundary guidance:
- Keep one record focused on one cohesive decision theme. If an independent question, component, or follow-up appears, start a new `discussion-id` instead of extending unrelated history. Mention the prior record in `Evidence / references` when the new discussion continues from it.
- Use a practical reviewability signal: when a record reaches roughly 10 entries or 1,000 words, close it at a natural boundary and continue in a new discussion ID. This is a heuristic, not a hard parser-enforced limit; stay in the current record only when the next same-theme entry remains concise and reviewable.

Append rules:
- Append at EOF only; do not edit earlier sections.
- Do not add status tracking or remaining-work items.

## Entry List

### Entry 0001 (2026-10-29)
- Why now: The user requested that running `install.sh` without arguments skip already installed software, regardless of version, and install only missing software.
- Findings / trade-offs:
  - The bounded scan covered the host OS/ROCm stages, managed Python, per-application PyTorch environments, all five applications, existing-state validation, stage order, and behavior tests.
  - Current code is not idempotent under the requested rule: it rejects several non-pinned existing states, repeats PyTorch installation for ComfyUI/SD.Next and vLLM, and repeats host/Python setup stages. Ollama partially skips its local install, while llama.cpp reuses an existing executable but still requires the pinned source/build state.
  - The active `installation-001-2-existing-state` decision preserves compatible versions and reports incompatibilities; runtime decisions pin host ROCm, Python, and separate PyTorch stacks. The new request permits retaining different versions, but those versions may fail existing compatibility or GPU smoke checks.
  - The user selected all setup components (OS dependencies, host ROCm, Python, PyTorch, and the five applications), system-level detection for registered components, and current-project-only detection for AI applications. The user also confirmed that existing different-version runtimes should not be replaced and that required smoke/compatibility checks should still run and fail explicitly when they do not pass.
  - ComfyUI and SD.Next have no standard system registration; scanning arbitrary home-directory contents would be slow and prone to false positives. Their application paths are therefore limited to the current project. PyTorch remains app-local, and vLLM retains its separate runtime stack.
- Current conclusion: Candidate policy: before each component installation, detect whether its intended installation target is present. If present, preserve it and skip installation regardless of version; if absent, use the approved pin. Report detected versions when available. Run the required compatibility and no-model smoke checks against reused applications; fail explicitly if checks fail. Do not overwrite or silently repair partial/uninspectable state. For AI applications, inspect only the current project's install paths; use system package metadata for registered OS/ROCm components and the selected Python/runtime locations.
- Promotion to DECISIONS.yml: Pending discussion-validation. Candidate target is `installation-001-2-existing-state`; the validator must check alignment with the exact-pin decisions, per-app Python/PyTorch isolation, and required smoke checks before promotion.
- Evidence / references:
  - [Canonical decisions](../DECISIONS.yml), especially `installation-001-2-existing-state`, `platform-002-3-host-rocm-pin`, `runtime-001-1-python-pin`, `runtime-001-2-image-pytorch-pins`, `runtime-002-1-vllm-stable-wheel`, and `testing-001-1-runtime-smoke-checks`.
  - [Implementation record](./local-ai-setup-implementation.md), [installer](../install.sh), and [behavior tests](../install.test.sh).

## Append Template (Copy and Append at EOF)

### Entry {next-sequence} ({timestamp})
- Why now:
- Findings / trade-offs:
- Current conclusion:
- Promotion to DECISIONS.yml:
- Evidence / references (optional):

### Entry 0002 (2026-10-29)
- Why now: The candidate no-argument rerun behavior was checked against the supported installation model and the user's scope clarifications before promotion.
- Findings / trade-offs:
  - The broad scan covers every installation layer and its existing-state checks; the narrowed focus on presence detection, safe skipping, and reuse validation is justified by the observed repeated installs and version-mismatch failures.
  - System packages and host ROCm are detected through their package/runtime records. Python remains managed through the already-selected proto/mise path, and PyTorch remains isolated in each app's environment; an unrelated global Python/PyTorch installation does not satisfy an app-local runtime.
  - AI app discovery is limited to complete installation markers beneath the current project's `local-ai-setup/` tree. No recursive home/system scan is included. Existing version pins remain the source for missing components, not a reason to overwrite detected state.
  - Reused components still undergo the required compatibility/no-model smoke checks. A detected but incompatible runtime may therefore cause a clear non-zero failure; this is preferable to silently claiming the setup succeeded. Partial or uninspectable state is not overwritten.
- Current conclusion: PASS for promotion. Update `installation-001-2-existing-state` to require presence-based skipping regardless of version, version reporting when available, approved pins only for missing components, and validation of reused state with explicit failures. No application release pin or compatibility claim is promoted by mere presence.
- Promotion to DECISIONS.yml: Update `installation-001-2-existing-state`; keep the exact pins and runtime smoke-check contracts as the install and validation behavior for missing/reused components respectively.
- Evidence / references (optional): Current `install.sh` stage flow and `install.test.sh` assertions; user scope confirmations recorded in Entry 0001.

### Entry 0003 (2026-10-29)
- Why now: The validated idempotency policy was promoted into the canonical installer decisions.
- Findings / trade-offs: Existing-state handling now distinguishes preserving a detected installation from approving its version. Missing components retain their approved pins; reused components must still pass the established compatibility and smoke checks. Detection scope is explicit for system packages, Python/PyTorch runtimes, and project-local applications.
- Current conclusion: The no-argument installation contract now requires version-agnostic skipping without silent repair or upgrade, while preserving explicit failure behavior for incompatible reused state.
- Promotion to DECISIONS.yml: Updated `installation-001-2-existing-state` and added `installation-001-5-detection-scope` under `installation-001-installer-contract`; both are `⚠️Discussion Approved` and link to this record.
- Evidence / references (optional): [Canonical decisions](../DECISIONS.yml) and [Japanese mirror](../.docs/ja/DECISIONS.yml).

### Entry 0004 (2026-10-29)
- Why now: The promoted version-independent reuse contract has been implemented and focused validation completed.
- Findings / trade-offs:
  - The no-argument installer now detects installed OS packages from dpkg state, installs only missing packages, preserves an existing ROCm prefix/version, and requests sudo only when system changes are needed. Reused ROCm still has to discover gfx1151 through `rocminfo`.
  - The selected proto/mise manager is queried for installed Python versions. An installed interpreter is reused; the approved Python pin is installed only when none is present. New CPython-specific PyTorch/vLLM wheels fail explicitly if the selected interpreter ABI is incompatible.
  - Complete application markers under the invoking project's `local-ai-setup/` tree control app-level skips. Available versions/revisions are reported, reused applications run their required smoke checks, and partial local state fails before system changes. Ollama's API version is compared exactly with its CLI version.
  - `install.test.sh` covers installed-state detection, version-independent skipping, partial-state failures, package/ROCm state, Python selection, and the no-sudo reuse path.
- Current conclusion: The implementation matches the promoted decisions. Focused tests, shell syntax checks, and `git diff --check` pass. Actual ROCm/GPU application smoke tests were not run in this environment and remain hardware-dependent.
- Promotion to DECISIONS.yml: No new implementation constraints were discovered. `installation-001-2-existing-state` and `installation-001-5-detection-scope` are now `✅️Implementation Approved`.
- Evidence / references (optional): [Canonical decisions](../DECISIONS.yml), [installer](../install.sh), and [behavior tests](../install.test.sh).

### Entry 0005 (2026-11-01)
- Why now: The phrase "regardless of version" in `installation-001-2-existing-state` was checked against the reused app-local Python environment path, where a mismatch fails explicitly. The user chose to keep that failure.
- Findings / trade-offs:
  - `wse_validate_virtualenv` ([install.sh](../install.sh) L989–L1011) fails when an existing app-local environment uses a Python other than the selected exact pin, and leaves it unchanged. This matches "failing explicitly when unsupported" in the parent decision, but "regardless of version" can be read to cover it.
  - `runtime-001-1-python-pin` pins Python per application environment, and `runtime-001-3-managed-python-selection` requires the exact approved pin for new environments. A reused environment on another interpreter cannot satisfy that ABI requirement.
  - The user chose the explicit failure over silently rebuilding the environment or accepting the mismatch.
- Current conclusion: "Regardless of version" applies to a component's application or runtime version. A reused app-local environment must match its exact Python pin; a mismatch fails explicitly without modification. Validation against this conclusion: PASS for promotion. It changes wording only, not behavior.
- Promotion to DECISIONS.yml: promoted (clarified) -> `installation-001-2-existing-state`.
- Evidence / references (optional): [installer](../install.sh) (`wse_validate_virtualenv`); [behavior tests](../install.test.sh); [installed-label-source record](./local-ai-setup-installed-label-source.md) for the related Python-manager state.

### Entry 0006 (2026-11-01)
- Why now: Discussion-validation before promotion of the `installation-001-2-existing-state` wording clarification.
- Findings / trade-offs:
  - `runtime-001-1-python-pin` and `runtime-001-3-managed-python-selection` both exist in [DECISIONS.yml](../DECISIONS.yml), so the clarification cites real IDs.
  - The wording change does not change behavior. `wse_validate_virtualenv` ([install.sh](../install.sh) L989–L1011) already fails on a Python mismatch and leaves the environment unchanged.
  - The clarified wording limits "regardless of version" to the application or runtime version and states that a reused app-local Python environment must match its exact pin. This resolves the ambiguity without changing skip behavior for applications.
- Current conclusion: PASS for promotion. Promotion target: `installation-001-2-existing-state` (wording only). Because its text changes, its status moves to `⚠️Discussion Approved` until implementation validation confirms it.
- Promotion to DECISIONS.yml: update the `installation-001-2-existing-state` wording and status. Its link stays on this record.
- Evidence / references (optional): [installer](../install.sh); [canonical decisions](../DECISIONS.yml).

### Entry 0007 (2026-11-01)
- Why now: Implementation-validation before closeout of `installation-001-2-existing-state`.
- Findings / trade-offs:
  - Behavior of reused environments is unchanged. `wse_validate_virtualenv` still fails on a Python mismatch without modifying the environment. Partial application state still fails explicitly without being overwritten, and existing host ROCm versions are still preserved.
  - The change in this implementation is confined to the installed-state label and the install-time `Preparing` log. Install-time logs no longer print commit identifiers (see [installed-label-source record](./local-ai-setup-installed-label-source.md) Entry 0004).
  - The behavior tests for these cases pass: partial application state, an incomplete MPI runtime, and existing ROCm versions.
- Current conclusion: PASS for implementation. The clarified wording matches the code. The tests cover the reuse and failure paths.
- Promotion to DECISIONS.yml: none new.
- Evidence / references (optional): [installer](../install.sh); [behavior tests](../install.test.sh); [canonical decisions](../DECISIONS.yml).
