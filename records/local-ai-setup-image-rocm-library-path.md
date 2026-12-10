# Decision Record: local-ai-setup-image-rocm-library-path

## Metadata
- Created At: 2026-11-01
- Scope: Host ROCm library visibility for ComfyUI and SD.Next.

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
- Why now: The SD.Next installation log shows that pinned PyTorch and application requirements install, but the post-install `torch` import fails because `libroctx64.so.4` is not found.
- Findings / trade-offs:
  - The installed `amdrocm-profiler-base10.1` package provides `libroctx64.so.4` under the active host ROCm library directory. The dynamic linker cache does not list it, so a process that does not receive the ROCm library path cannot load the library.
  - The existing `wse_run_with_rocm` helper prepends the selected host ROCm `lib` directory without changing global shell state. ROCm discovery and llama.cpp use it, while ComfyUI and SD.Next entrypoint/GPU smoke paths currently invoke their app-local Python or launcher without it.
  - The existing SD.Next environment imports `torch` successfully when run with `LD_LIBRARY_PATH=/opt/rocm/lib`, matching the missing library in the supplied traceback.
  - ComfyUI and SD.Next share the pinned AMD ROCm 7.2.1 PyTorch stack. vLLM uses a separate ROCm wheel/runtime and should not inherit the host ROCm path as part of this fix.
  - The existing-state contract requires preserving the installed SD.Next environment and retrying its smoke checks rather than reinstalling or repairing it. Changing global linker configuration or package state is unnecessary.
- Current conclusion: Candidate direction for validation: run ComfyUI and SD.Next entrypoint, launcher, and GPU smoke commands with the detected host ROCm `lib` directory prepended to `LD_LIBRARY_PATH`, preserving inherited entries; include the same path in the user-facing launch commands. Do not change PyTorch pins, global linker configuration, or the separate vLLM runtime. Discussion-validation should confirm this is scoped to the shared image-generation runtime and preserves existing-install behavior.
- Promotion to DECISIONS.yml: Pending discussion-validation; candidate decision `runtime-001-4-image-rocm-library-path` under `runtime-001-per-app-python-pytorch`.
- Evidence / references (optional): User-provided SD.Next log dated 2026-11-01; `dpkg -S libroctx64.so.4`; `ldconfig -p`; `LD_LIBRARY_PATH=/opt/rocm/lib <SD.Next venv>/bin/python -c 'import torch'`; `wse_run_with_rocm`, `wse_smoke_image_application`, `wse_smoke_sdnext_launcher`, and `wse_report_success` in `install.sh`; `runtime-001-2-image-pytorch-pins` and `installation-001-2-existing-state`.

## Append Template (Copy and Append at EOF)

### Entry {next-sequence} ({timestamp})
- Why now:
- Findings / trade-offs:
- Current conclusion:
- Promotion to DECISIONS.yml:
- Evidence / references (optional):

### Entry 0002 (2026-11-01)
- Why now: Validate the proposed runtime-library handling against the original installer objective and active decisions before promotion.
- Findings / trade-offs:
  - The bounded scan covered the failing import, the installed ROCm library and linker-cache state, the existing ROCm command wrapper, ComfyUI and SD.Next launch/smoke paths, user-facing launch guidance, and the separate vLLM runtime.
  - The candidate reuses the existing per-command ROCm environment helper. It avoids global linker configuration or package changes, preserves the current SD.Next environment, and makes reruns exercise the smoke checks with the required host library path.
  - Applying this host ROCm path to vLLM would cross its separate wheel/runtime boundary, so vLLM remains explicitly excluded.
- Current conclusion: PASS for promotion. Add `runtime-001-4-image-rocm-library-path` under `runtime-001-per-app-python-pytorch`. Limit it to ComfyUI and SD.Next processes using the pinned image PyTorch stack; prepend the detected host ROCm `lib` directory to `LD_LIBRARY_PATH` for installer smoke checks and user launch commands, preserving inherited entries. Do not alter PyTorch pins, global linker configuration, or vLLM.
- Promotion to DECISIONS.yml: Validated for promotion -> `runtime-001-4-image-rocm-library-path`; restore the unchanged `runtime-001-2-image-pytorch-pins` decision to `✅️Implementation Approved`.
- Evidence / references (optional): User log; `dpkg -S libroctx64.so.4`; `ldconfig -p`; confirmed `torch` import with `LD_LIBRARY_PATH=/opt/rocm/lib`; `install.sh`; `install.test.sh`; `installation-001-2-existing-state`; `runtime-002-1-vllm-stable-wheel`.

### Entry 0003 (2026-11-01)
- Why now: Record the implementation and its executable evidence before the implementation closeout check.
- Findings / trade-offs:
  - ComfyUI's command-line/GPU smoke checks and SD.Next's launcher/GPU smoke checks now run through `wse_run_with_rocm`. User-facing launch commands prepend the detected ROCm library directory while preserving the caller's existing `LD_LIBRARY_PATH`.
  - The ROCm wrapper no longer appends an empty `LD_LIBRARY_PATH` element when the caller has no value. Test coverage also verifies that the image-specific host path is not applied to vLLM.
  - `bash -n install.sh install.test.sh` and `bash ./install.test.sh` passed. The existing SD.Next venv imported `torch` successfully through the wrapper. No SD.Next UI session or real GPU operation was launched.
- Current conclusion: The implementation satisfies the promoted library-path constraint without changing PyTorch pins, global linker configuration, or the user's app environment. The full behavior suite and real import check pass; GPU execution remains unverified.
- Promotion to DECISIONS.yml: `runtime-001-4-image-rocm-library-path` remains the active implementation decision; no additional binding constraint was discovered.
- Evidence / references (optional): `bash -n install.sh install.test.sh`; `bash ./install.test.sh`; `wse_run_with_rocm` importing `torch` from the existing SD.Next venv; `install.sh`; `install.test.sh`.

### Entry 0004 (2026-11-01)
- Why now: Complete the implementation-validation closeout for the promoted ROCm library-path decision.
- Findings / trade-offs:
  - Shell syntax validation, the full installer behavior suite, and both decision YAML parses passed.
  - The existing SD.Next venv imported `torch` through `wse_run_with_rocm` using the active `/opt/rocm` prefix. The test suite verifies ComfyUI and SD.Next environment propagation, inherited-path preservation, empty-path handling, user-facing launch commands, and vLLM isolation.
  - No system linker configuration, packages, or app environments were changed. Real GPU execution and a full SD.Next UI session were not run.
- Current conclusion: Implementation-validation PASS. The code, tests, user guidance, decision contract, and translated record align. Mark `runtime-001-4-image-rocm-library-path` `✅️Implementation Approved`; the only remaining uncertainty is real GPU/UI behavior in the user's environment.
- Promotion to DECISIONS.yml: Finalized `runtime-001-4-image-rocm-library-path` as `✅️Implementation Approved`.
- Evidence / references (optional): `bash -n install.sh install.test.sh`; `bash ./install.test.sh`; YAML parsing; actual `torch` import via `wse_run_with_rocm`; `install.sh`; `install.test.sh`.
