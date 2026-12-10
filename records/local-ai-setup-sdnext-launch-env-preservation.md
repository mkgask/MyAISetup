# Decision Record: local-ai-setup-sdnext-launch-env-preservation

## Metadata
- Created At: 2026-11-03
- Scope: Preserve ROCm and virtual-environment library paths for SD.Next launch and smoke checks.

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

### Entry 0001 (2026-11-03)
- Why now: The user confirmed that SD.Next launches when `DISABLE_VENV_LIBS=1` is combined with explicit ROCm and venv library paths, and asks whether this is a better README example.
- Findings / trade-offs:
  - The active `runtime-001-4-image-rocm-library-path` decision requires the detected host ROCm library directory in SD.Next user commands while preserving inherited paths. Its linked record covered the initial missing-library error but not SD.Next's later environment rewrite.
  - `webui.sh` replaces an incoming `LD_LIBRARY_PATH` with the venv library path when `venv/lib` exists, unless `DISABLE_VENV_LIBS` is set. Direct loading confirms the ROCm library exists at the selected host path; adding more directories alone cannot work around the launcher's overwrite.
  - The user-confirmed command explicitly sets `DISABLE_VENV_LIBS=1` and keeps the host ROCm path, venv library path, and inherited entries. The installer uses the same launcher for SD.Next smoke checks, and its success output currently prints an older command, so both surfaces and their regression test are in scope.
  - Keep the change local to launch/smoke environment setup and documentation. Do not edit the pinned SD.Next source, change global linker configuration or package pins, or alter the separate vLLM runtime. The user has already confirmed a successful SD.Next launch; no full launcher run is needed during this documentation/runtime-guidance update.
- Current conclusion: Candidate direction is to add an SD.Next sub-decision specifying `DISABLE_VENV_LIBS=1` and an explicit `LD_LIBRARY_PATH` containing the detected host ROCm library directory, SD.Next `venv/lib`, and inherited entries. Apply the confirmed command to the README and installer success guidance, preserve the same paths in the installer smoke invocation, and update focused regression assertions. Discussion-validation must confirm this is consistent with the existing ROCm-path decision and does not widen into global configuration or unrelated app runtimes.
- Promotion to DECISIONS.yml: Pending discussion-validation; candidate sub-decision `runtime-001-4-1-sdnext-launch-env-preservation`.
- Evidence / references (optional): [prior ROCm-path record](./local-ai-setup-image-rocm-library-path.md); [webui.sh](../local-ai-setup/sdnext/webui.sh); [install.sh](../install.sh); [install.test.sh](../install.test.sh); [README.md](../README.md); user-confirmed successful SD.Next launch on 2026-11-03.

### Entry 0002 (2026-11-03)
- Why now: Validate the proposed SD.Next launch-environment guidance against the active ROCm-path decision and all affected runtime surfaces before promotion.
- Findings / trade-offs:
  - The bounded scan covered the pinned SD.Next wrapper, the successful user command, the existing runtime decision and linked record, the README, installer success output, launcher smoke path, and focused regression assertions.
  - The candidate is directly supported by the wrapper: it overwrites the incoming library path unless `DISABLE_VENV_LIBS` is set. The user-confirmed command retains the host ROCm directory, venv library directory, and inherited entries, and the library load was verified through both ROCm path aliases.
  - Updating only the README would leave installer output and the install-time SD.Next smoke check inconsistent. Applying the same environment to those two surfaces is within the existing runtime-001-4 boundary.
  - The README will explain the launcher's environment behavior; the binding constraint belongs in `DECISIONS.yml`, while the rationale and history stay in this record. No global linker changes, app-source edits, pin changes, or vLLM changes are justified.
- Current conclusion: PASS. Promote `runtime-001-4-1-sdnext-launch-env-preservation` as a child of `runtime-001-4-image-rocm-library-path`. Keep the parent decision unchanged and implementation-approved. Update the README and installer guidance/smoke path together, with tests for the emitted command and the launch environment.
- Promotion to DECISIONS.yml: Validated for promotion -> `runtime-001-4-1-sdnext-launch-env-preservation`.
- Evidence / references (optional): [webui.sh](../local-ai-setup/sdnext/webui.sh); user-confirmed SD.Next startup; focused reads of [install.sh](../install.sh), [install.test.sh](../install.test.sh), [README.md](../README.md), and the active runtime contract in [DECISIONS.yml](../DECISIONS.yml).

### Entry 0003 (2026-11-03)
- Why now: Record the implementation outcome and focused executable checks for the promoted SD.Next environment constraint.
- Findings / trade-offs:
  - The README and installer completion output now use `DISABLE_VENV_LIBS=1` and explicitly retain the detected ROCm library directory, SD.Next `venv/lib`, and inherited entries.
  - The install-time SD.Next launcher smoke check now receives the same environment. Regression assertions cover both the emitted command and the launcher's `DISABLE_VENV_LIBS` and library-path values.
  - The fail-first regression test failed on the old launch guidance. After implementation, `bash -n install.sh install.test.sh` and the complete `install.test.sh` suite passed.
  - The user's already-confirmed successful launcher command was not rerun; this change did not modify the installed SD.Next environment or execute an install.
- Current conclusion: Implementation matches `runtime-001-4-1-sdnext-launch-env-preservation`; final decision-record, status, and terminology checks remain for implementation-validation.
- Promotion to DECISIONS.yml: `runtime-001-4-1-sdnext-launch-env-preservation` remains `⚠️Implementing` pending implementation-validation.
- Evidence / references (optional): [install.sh](../install.sh); [install.test.sh](../install.test.sh); [README.md](../README.md); user-confirmed SD.Next launch command.

### Entry 0004 (2026-11-03)
- Why now: Complete implementation-validation closeout for the SD.Next launcher environment update.
- Findings / trade-offs:
  - The full installer test suite, shell syntax checks, decision YAML parse, and whitespace check passed.
  - The README, installer completion output, installer smoke environment, regression expectations, active decision, and linked discussion record use consistent SD.Next library-path terminology and ordering.
  - The user's successful full launch confirms the documented command. No global linker changes, app-source edits, package changes, or full installer run were made.
- Current conclusion: Implementation-validation PASS. `runtime-001-4-1-sdnext-launch-env-preservation` is finalized as `✅️Implementation Approved`; the parent ROCm-path decision remains unchanged.
- Promotion to DECISIONS.yml: Finalized `runtime-001-4-1-sdnext-launch-env-preservation` as `✅️Implementation Approved`.
- Evidence / references (optional): `bash -n install.sh install.test.sh`; `bash ./install.test.sh`; YAML parse; `git diff --check`; [DECISIONS.yml](../DECISIONS.yml); user-confirmed SD.Next launch.

## Append Template (Copy and Append at EOF)

### Entry {next-sequence} ({timestamp})
- Why now:
- Findings / trade-offs:
- Current conclusion:
- Promotion to DECISIONS.yml:
- Evidence / references (optional):
