# Decision Record: local-ai-setup-implementation

## Metadata
- Created At: 2026-10-27
- Scope: Implementation pins and preflight constraints for the local AI setup installer.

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

### Entry 0001 (2026-10-27)
- Why now: Implementation was requested after the baseline decisions were approved. Before code changes, the exact runtime pins and the kernel-failure behavior needed to be resolved against current vendor and project sources.
- Findings / trade-offs:
  - The bounded scan covered the host OS/kernel/ROCm boundary, all five applications and their installation methods, Python management, existing installer/test skeletons, and the project's logging requirements. The prior baseline discussion is in `records/local-ai-setup-baseline.md`.
  - AMD's ROCm 10.1.0 matrix lists Ryzen AI Max+ 395 (`gfx1151`) on Ubuntu 24.04.5 with HWE kernel 7.0 and the inbox kernel driver. The Ubuntu 24.04 repository provides `amdrocm10.1-gfx1151=10.1.0-3` and `amdrocm-core-dev10.1-gfx1151=10.1.0-3`. The user confirmed that an insufficient running kernel must cause a preflight stop; the installer must not install a kernel or reboot.
  - Candidate application pins are llama.cpp v0.7.0 at `620d2225cc436ab0b001e3200e590e3b286ef9ab`; Ollama v0.40.11 with the AMD archive SHA-256 `0e45493c905b781108cdce1986dfcdb629b29c829f326ded12fc4abde1299d8e`; ComfyUI v0.43.0 at `426f5eea52a7ece1dd599fff4cb6cd1f352ddd24`; and SD.Next at `936d0d84b8f72c4467f5b100b3f0970643c0d78d`.
  - The vLLM v0.32.0 release tag resolves to commit `5df63a7203cdb9328d824a27b682e77c7b9928be`, and the release wheel index contains `vllm-0.32.0+rocm723` for CPython 3.12. Its matching ROCm build provides PyTorch `2.13.0+git733fca1`, Triton `3.8.0+git669b31ac`, and torchvision `0.28.0+8fb8771`. This is a commit-pinned release wheel, not an unpinned nightly, so the current candidate uses the wheel instead of a source build.
  - Python 3.12.16 is the candidate for Python applications. ComfyUI and SD.Next use AMD's ROCm 7.2.1 wheels: torch `2.9.1+rocm7.2.1.lw.gitff65f5bc`, torchvision `0.24.0+rocm7.2.1.gitb919bd0c`, Triton `3.5.1+rocm7.2.1.gita272dfa8`, and torchaudio `2.9.0+rocm7.2.1.gite3c6ee2b`. This app-specific user-space runtime is permitted by the baseline; it does not change the host ROCm pin.
  - The user requests keeping the implementation in the single root `install.sh` for this phase. Apps and environments remain user-owned under the invoking project directory; `sudo` is limited to OS and host ROCm dependencies. The installer must keep all five applications in scope, preserve compatible existing state, use `proto` before `mise` without installing either manager, and test without real system changes. Model downloads remain out of scope.
- Current conclusion: Candidate implementation direction: pin host ROCm 10.1.0 and gate installation on Ubuntu 24.04 and a running kernel at least 7.0; stop without kernel changes when the gate fails. Pin the five application sources/releases and their app-specific Python/PyTorch stacks above, using the stable commit-pinned vLLM wheel. Keep the implementation in `install.sh`, install local components beneath the invoking project, and fail explicitly rather than silently skipping an unsupported application. The implementation and tests must also satisfy the existing console/file logging requirements. Discussion-validation must confirm that these details fit the approved scope, existing non-destructive constraints, and the distinction between host ROCm and app-specific runtimes before promotion.
- Promotion to DECISIONS.yml: pending discussion-validation; candidate updates affect `platform-002-rocm-version-policy`, `applications-001-supported-ai-stack`, `runtime-001-per-app-python-pytorch`, `runtime-002-vllm-build-fallback`, `installation-001-installer-contract`, and `testing-001-install-test`.
- Evidence / references:
  - [Prior baseline discussion](./local-ai-setup-baseline.md)
  - [AMD ROCm compatibility matrix](https://rocm.docs.amd.com/en/latest/compatibility/compatibility-matrix.html) and [ROCm Ubuntu package repository](https://stable.repo.amd.com/rocm/core/packages/ubuntu2404/)
  - [AMD Ryzen PyTorch installation and wheel pins](https://rocm.docs.amd.com/projects/radeon-ryzen/en/latest/docs/install/installryz/native_linux/install-pytorch.html)
  - [vLLM v0.32.0 release](https://github.com/vllm-project/vllm/releases/tag/v0.32.0), [tag reference](https://api.github.com/repos/vllm-project/vllm/git/refs/tags/v0.32.0), and [ROCm release wheel index](https://wheels.vllm.ai/rocm/5df63a7203cdb9328d824a27b682e77c7b9928be/rocm723/vllm/)
  - [llama.cpp HIP build documentation](https://github.com/ggml-org/llama.cpp/blob/master/docs/build.md), [Ollama v0.40.11 release](https://github.com/ollama/ollama/releases/tag/v0.40.11), [ComfyUI v0.43.0 release](https://github.com/Comfy-Org/ComfyUI/releases/tag/v0.43.0), and [SD.Next pinned source](https://github.com/vladmandic/automatic/commit/936d0d84b8f72c4467f5b100b3f0970643c0d78d)

## Append Template (Copy and Append at EOF)

### Entry {next-sequence} ({timestamp})
- Why now:
- Findings / trade-offs:
- Current conclusion:
- Promotion to DECISIONS.yml:
- Evidence / references (optional):

### Entry 0002 (2026-10-27)
- Why now: The pre-promotion audit checked whether the vendor evidence proves the complete host and app-runtime combinations, not just each component separately.
- Findings / trade-offs: AMD documents ROCm 10.1 support for the target APU and Ubuntu/kernel pair, while its Ryzen PyTorch guide separately publishes ROCm 7.2.1 wheels; the vLLM release index separately publishes a ROCm 7.2.3 wheel. These sources do not certify every combined runtime on the target machine. The installer therefore needs runtime smoke checks and must stop with a non-zero result if a required GPU-capable application fails its check. It must not download a model to test inference. Ollama's actual model inference cannot be proven without a user-provided model and remains outside this install-time check.
- Current conclusion: Preserve all five applications as required targets, perform the strongest no-model runtime checks available for each, and report the Ollama inference limitation explicitly. Passing static version checks alone must not be reported as proof of GPU execution. This validation requirement is a candidate active test constraint.
- Promotion to DECISIONS.yml: pending discussion-validation; add an explicit installer smoke-test contract under `testing-001-install-test`.
- Evidence / references (optional): AMD [ROCm compatibility matrix](https://rocm.docs.amd.com/en/latest/compatibility/compatibility-matrix.html), [Ryzen PyTorch installation](https://rocm.docs.amd.com/projects/radeon-ryzen/en/latest/docs/install/installryz/native_linux/install-pytorch.html), and the [pinned vLLM ROCm wheel index](https://wheels.vllm.ai/rocm/5df63a7203cdb9328d824a27b682e77c7b9928be/rocm723/vllm/).

### Entry 0003 (2026-10-27)
- Why now: The candidate direction and its new runtime-test requirement were checked against the original objective and current decision contracts before promotion.
- Findings / trade-offs: The broad scan covers the host platform and kernel, host and app-specific ROCm, all five applications, Python tooling, install scope, existing-state safety, logging, and test boundaries. The focus on exact pins, a preflight-only kernel gate, the stable vLLM release wheel, and per-application runtime checks follows from that scan and does not reduce the requested application scope. The candidate remains aligned with Ubuntu 24.04 LTS on Ryzen AI Max+ 395, user-owned local apps, `proto`/`mise` policy, and no model downloads. The complete combination of host ROCm 10.1 and every app-specific runtime is not certified by one vendor matrix; installation-time smoke checks must therefore fail closed. Ollama inference remains unverified without a user-provided model. Project-specific constraints will be owned by `DECISIONS.yml`; the general logging contract remains in `PRINCIPLES.md`.
- Current conclusion: PASS for promotion with the runtime-check limitation explicit. The implementation must not claim GPU compatibility from version checks alone, silently omit a failed application, change the kernel, or reboot.
- Promotion to DECISIONS.yml: update `platform-002-rocm-version-policy`, `applications-001-supported-ai-stack`, `runtime-001-per-app-python-pytorch`, `runtime-002-vllm-build-fallback`, `installation-001-installer-contract`, and `testing-001-install-test`, including the exact runtime pins, kernel gate, single-file scope, and failure behavior.
- Evidence / references (optional): The user-confirmed preflight-only kernel policy; AMD's [ROCm compatibility matrix](https://rocm.docs.amd.com/en/latest/compatibility/compatibility-matrix.html) and [Ryzen PyTorch wheel guidance](https://rocm.docs.amd.com/projects/radeon-ryzen/en/latest/docs/install/installryz/native_linux/install-pytorch.html); vLLM's [v0.32.0 release](https://github.com/vllm-project/vllm/releases/tag/v0.32.0) and [commit-pinned ROCm wheel index](https://wheels.vllm.ai/rocm/5df63a7203cdb9328d824a27b682e77c7b9928be/rocm723/vllm/).

### Entry 0004 (2026-10-27)
- Why now: Reviewing SD.Next's pinned launcher showed an installation-path constraint that affects every app installed beneath the invoking project.
- Findings / trade-offs: SD.Next documentation warns that hidden directory components and paths containing spaces can prevent startup. The installer cannot safely meet the five-app contract in such a path merely by quoting shell arguments. Rejecting that path during preflight avoids host changes and gives the user a clear correction.
- Current conclusion: Require the invoking project path used for local installs to contain no hidden path components and no whitespace; report the SD.Next constraint before any system changes.
- Promotion to DECISIONS.yml: update `installation-001-4-project-install-root` with the path requirement.
- Evidence / references (optional): [SD.Next installation guidance](https://vladmandic.github.io/sdnext-docs/Installation/), which warns against hidden/space-containing paths and recommends a user-owned writable location.

### Entry 0005 (2026-10-28)
- Why now: The single-file implementation and its non-installing behavior tests are complete and were checked against the promoted decisions.
- Findings / trade-offs:
  - `install.sh` implements the preflight, pinned host and app runtimes, local install paths, logging, and no-model runtime checks for all five applications. `install.test.sh` covers CLI handling, pins, preflight failures, stage ordering, log separation, dependency resolution, CMake target validation, and cleanup without sudo or system installs.
  - Review fixes ensure image-wheel dependencies are resolved under the exact version constraints, valid CMake cache target types are accepted, Ollama model data is kept under `local-ai-setup/` in launch guidance, and smoke-test processes are stopped with a bounded wait.
  - `bash -n install.sh install.test.sh` and `bash install.test.sh` pass all 25 reported checks. ShellCheck is unavailable in this environment.
- Current conclusion: The installer implementation and focused behavior checks match the promoted contract. No apt installation, upstream component download, or target-GPU smoke test was run here, so this is not evidence of end-to-end hardware compatibility; Ollama inference also remains unverified without a user-provided model.
- Promotion to DECISIONS.yml: No new binding constraint was discovered; the implementation details remain within the existing decision contracts.
