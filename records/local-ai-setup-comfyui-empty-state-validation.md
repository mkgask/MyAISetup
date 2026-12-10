# Decision Record: local-ai-setup-comfyui-empty-state-validation

## Metadata
- Created At: 2026-11-02
- Scope: Prevent an incomplete ComfyUI directory from being reported as successfully installed.

## Notes
- This file is append-only discussion history.
- Do not add mutable tracking fields here (status, remaining work, open action items).
- Do not keep open-question backlogs here. If clarification is needed, ask in chat and append the resolved facts.
- If a fact becomes a binding implementation constraint, promote it to DECISIONS.yml.
- Keep each entry as short as the discussion allows.
- Evidence and detailed promotion metadata are optional; omit them when the entry stays clear without them.

## Entry List

### Entry 0001 (2026-11-02)
- Why now: The user reports that the ComfyUI launch command produces no output and that both `local-ai-setup/comfyui/main.py` and `venv/bin/python` are empty, despite the installer reporting success.
- Findings / trade-offs:
  - The 2026-11-01 operation log says the setup completed, but its system log says ComfyUI was detected as existing (`version: 124a271`) and skipped. The files are both zero bytes. There is no ComfyUI Git repository at that path: `git -C` resolves to the parent MyAISetup repository, and `main.py` is absent from that repository's HEAD.
  - Existing-state detection accepts an executable file and a regular entrypoint without requiring content or a working interpreter. The image-app smoke check accepts exit status alone. Running the empty executable through Bash produces no output and exits successfully, explaining the false-positive smoke result. `wse_resolve_git_app_label` also reads the parent repository's HEAD when the app directory is not itself a Git repository, which produced a misleading short hash.
  - Active decisions `installation-001-2-existing-state`, `testing-001-1-runtime-smoke-checks`, and `maintenance-001-4-installed-label-source` are implementation-approved: partial state must be preserved and rejected, reused environments must pass compatibility/smoke checks, and app labels must not expose hashes.
  - Focus on ComfyUI completeness/interpreter validation, the shared image-app smoke path, and Git-root validation for checkout detection and labels. Do not remove or repair the user's existing directory, run the full installer, change platform/application pins, or expand to model downloads. The installer should fail clearly and leave partial state untouched so the user can choose a recovery path.
- Current conclusion: Candidate direction is to reject empty entrypoints and invalid/empty Python environments, validate the reused ComfyUI environment before smoke testing, require meaningful smoke output, and ensure Git version lookup is rooted in the application checkout rather than a parent project. Add regression tests for empty markers and nested Git paths. Discussion-validation must confirm these changes satisfy the existing preservation, Python-pin, smoke-test, and no-hash contracts without changing their scope; no new binding decision is currently proposed.
- Promotion to DECISIONS.yml: none proposed.
- Evidence / references (optional): [`install.sh`](../install.sh); [`install.test.sh`](../install.test.sh); [`DECISIONS.yml`](../DECISIONS.yml); [`local-ai-setup-install-idempotency.md`](./local-ai-setup-install-idempotency.md); [`local-ai-setup-installed-label-source.md`](./local-ai-setup-installed-label-source.md); `local-ai-setup/logs/op-20261101-owln2.log`; `local-ai-setup/logs/sys-20261101-35w2z.log`.

### Entry 0002 (2026-11-02)
- Why now: Validate the proposed installer correction against the user report, affected app/runtime surfaces, and existing decisions before promotion.
- Findings / trade-offs:
  - The broad scan included the exact install logs and files, ComfyUI source/venv markers, project-vs-app Git roots, installer state detection and smoke helpers, regression tests, README launch command, and linked preservation/version-label records. The narrowed focus is justified: the successful run skipped ComfyUI as an existing install, while the app files are empty and Git resolved to the parent project.
  - A Bash reproduction confirms an empty executable returns status 0 with no output, so the current exit-status-only smoke check can falsely pass. This matches the recorded success log; the command did not install ComfyUI in that run.
  - Tightening file/interpreter checks, validating the reused Python environment, checking smoke output, and ensuring a Git checkout is its own repository root all implement existing contracts: `installation-001-2-existing-state`, `testing-001-1-runtime-smoke-checks`, and `maintenance-001-4-installed-label-source`. The user's partial directory must remain untouched; any retry after an explicit partial-state error is user-controlled.
- Current conclusion: PASS. Implement the focused installer and test changes; no DECISIONS.yml promotion or status change is needed. The reason the empty marker files were originally created is unknown and does not block fixing the false-success path.
- Promotion to DECISIONS.yml: none.
- Evidence / references (optional): `local-ai-setup/logs/op-20261101-owln2.log`; `local-ai-setup/logs/sys-20261101-35w2z.log`; the zero-byte file metadata and `git -C ... rev-parse --show-prefix` result; the Bash empty-executable reproduction; pinned [ComfyUI v0.43.0 main.py](https://raw.githubusercontent.com/Comfy-Org/ComfyUI/426f5eea52a7ece1dd599fff4cb6cd1f352ddd24/main.py).

### Entry 0003 (2026-11-02)
- Why now: Record the implementation and deterministic closeout checks for the false-success path.
- Findings / trade-offs:
  - Local application entrypoints and Python interpreters must be non-empty; reused vLLM, ComfyUI, and SD.Next environments are validated against the pinned Python version before smoke checks.
  - ComfyUI's no-model `--help` smoke check now requires output as well as a successful exit. Git checkout validation and installed labels reject application paths nested under a parent repository.
  - Partial state remains untouched. Installer diagnostics and the README direct users to move an incomplete application directory aside manually before retrying.
  - `bash -n install.sh install.test.sh`, the complete `install.test.sh` suite, and `git diff --check` passed. The installer was not run against the user's partial ComfyUI directory.
- Current conclusion: Implementation matches the approved preservation, Python-version, smoke-check, and no-hash decisions. No DECISIONS.yml promotion or status change is needed; the reason the original files were empty remains unknown.
- Promotion to DECISIONS.yml: none.
- Evidence / references (optional): [install.sh](../install.sh); [install.test.sh](../install.test.sh); [README.md](../README.md).
