# Decision Record: local-ai-setup-python-vllm-selection

## Metadata
- Created At: 2026-11-01
- Scope: Managed Python selection and the vLLM app-local environment failure.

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
- Why now: The first installation selected Python 3.15.2 and stopped during vLLM setup; after Python 3.12.16 was installed, the retry stopped on an incomplete vLLM directory.
- Findings / trade-offs:
  - The active contract pins Python 3.12.16 for vLLM, ComfyUI, and SD.Next, and the vLLM wheel requires CPython 3.12. ROCm and llama.cpp do not require the installer's managed Python runtime.
  - `wse_choose_installed_python_version` selects the exact pin when available, but otherwise falls back first to any same-minor version and then to the newest installed version. `wse_install_managed_python` treats any non-empty manager inventory as reusable. The test suite currently asserts the incompatible-version fallback, which explains why Python 3.15.2 was selected instead of installing 3.12.16.
  - `wse_install_vllm` creates `local-ai-setup/vllm/venv` before checking the wheel's Python ABI. The preserved `pyvenv.cfg` identifies Python 3.15.2, and the environment has no `vllm` launcher. On rerun, existing-state validation runs before managed Python selection and correctly refuses to overwrite this incomplete state.
  - The project `.prototools` now pins 3.12.16, and the installed-manager inventory contains both 3.12.16 and 3.15.2. Explicit `proto run` selects 3.12.16. ComfyUI and SD.Next share the selected Python runtime but were not reached in this run.
  - The user-owned partial vLLM directory and both installed proto versions must remain untouched. Broader transactional recovery for all application directories is outside this focused discussion.
- Current conclusion: Candidate direction: use only the exact approved Python pin for new app-local environments and install it through the selected manager when absent; never fall back to an arbitrary installed Python. Validate the required CPython 3.12 ABI before creating a vLLM environment. Preserve the current partial vLLM state and keep the existing no-overwrite behavior.
- Promotion to DECISIONS.yml: Pending discussion-validation; candidate clarification -> `runtime-001-3-managed-python-selection`. Keep `installation-001-2-existing-state` unchanged.
- Evidence / references (optional): The user-provided run logs; `.prototools`; `proto versions python --installed --json`; `proto run python 3.12.16 -- --version`; `local-ai-setup/vllm/venv/pyvenv.cfg`; `install.sh`, `install.test.sh`, and the linked implementation/idempotency records.

## Append Template (Copy and Append at EOF)

### Entry {next-sequence} ({timestamp})
- Why now:
- Findings / trade-offs:
- Current conclusion:
- Promotion to DECISIONS.yml:
- Evidence / references (optional):

### Entry 0002 (2026-11-01)
- Why now: Validate the proposed Python selection and early ABI check against the original setup objective and active decision contracts before promotion.
- Findings / trade-offs:
  - The bounded scan covered host ROCm and non-Python applications, manager inventory and project pinning, the shared Python runtime for vLLM/ComfyUI/SD.Next, the vLLM installation sequence, rerun detection, existing-state protection, and current tests. Narrowing to selection and pre-environment validation is justified by both observed failures.
  - The candidate follows the approved Python 3.12.16 pin and the CPython 3.12 vLLM wheel. Installing that exact pin through the already-selected manager when missing avoids substituting an installed but incompatible interpreter; validating the runtime before creating app environments avoids repeating this failure mode.
  - The current partial vLLM directory must remain unchanged under `installation-001-2-existing-state`. Automatic deletion or repair is neither needed for the code fix nor authorized by the current contract. Moving it aside for a retry remains a user-controlled recovery step.
  - The shared Python choice also affects ComfyUI and SD.Next, so the selection rule belongs under `runtime-001-per-app-python-pytorch`. Their broader install-recovery behavior, the existing `.prototools` pin, Python 3.15.2, host ROCm, llama.cpp, and Ollama remain out of scope.
  - The selection fallback is not explicitly contracted today, and the current test codifies the incompatible fallback. This is a hidden binding that must be promoted rather than left only in this record.
- Current conclusion: PASS for promotion. Add `runtime-001-3-managed-python-selection`: use only the exact approved Python pin for new app-local environments, install it through the selected manager if absent, and validate the required CPython 3.12 ABI before creating those environments. Keep `installation-001-2-existing-state` unchanged.
- Promotion to DECISIONS.yml: Validated for promotion -> `runtime-001-3-managed-python-selection`.
- Evidence / references (optional): Current runtime/install decisions; `install.sh` stage order, selection, and vLLM creation functions; `install.test.sh` fallback assertion; `.prototools`; installed proto version inventory; the partial vLLM `pyvenv.cfg` and `bin/` listing.

### Entry 0003 (2026-11-01)
- Why now: Record implementation outcomes for the promoted Python-selection contract before closeout.
- Findings / trade-offs:
  - Managed Python selection now reuses only the exact approved pin. If that version is absent, the selected manager installs it even when other Python versions are present; the manager-selected interpreter is then validated as CPython 3.12 before application environments are created.
  - The shared ABI check also validates CPython implementation and minor version for app-local interpreters before installing ABI-specific wheels.
  - Tests cover exact-pin reuse, installing the pin instead of selecting Python 3.12.8 or 3.15.2, rejecting PyPy and CPython 3.15, and preserving an incomplete vLLM directory while explaining manual recovery.
  - `rtk bash ./install.test.sh` passed. Bash syntax, decision YAML parsing, and editor diagnostics passed. No live installation or system configuration was changed; `.prototools` was not modified.
  - The user's existing incomplete vLLM directory still blocks installer preflight under the non-destructive existing-state rule. It must be moved aside manually, after the user confirms the contents, before retrying. No move or deletion was performed.
- Current conclusion: The implementation matches `runtime-001-3-managed-python-selection` and is ready for implementation-validation. Live installation and GPU inference remain unverified.
- Promotion to DECISIONS.yml: No additional decision was needed; `installation-001-2-existing-state` remains unchanged.
- Evidence / references (optional): `install.sh`, `install.test.sh`, `DECISIONS.yml`, `.docs/ja/DECISIONS.yml`, and the focused test/check results above.
