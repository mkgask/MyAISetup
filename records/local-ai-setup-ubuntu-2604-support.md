# Decision Record: local-ai-setup-ubuntu-2604-support

## Metadata
- Created At: 2026-10-31
- Scope: Ubuntu 26.04 LTS and later LTS support for the Ryzen AI Max+ 395 local AI setup.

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

### Entry 0001 (2026-10-31)
- Why now: An installation attempt on Ubuntu 26.04.1 was rejected. The user selected Ubuntu 26.04 LTS and later LTS releases as the target, replacing Ubuntu 24.04 and requiring validation before adding each later LTS.
- Findings / trade-offs:
  - The host reports `ID=ubuntu`, `VERSION_ID=26.04`, and `PRETTY_NAME="Ubuntu 26.04.1 LTS"`. The installer reads `ID` and `VERSION_ID`, so the reported OS was accurate rather than a parsing error.
  - Active decisions `platform-001-supported-host` and `platform-002-1-compatibility-gate` still require Ubuntu 24.04. The installer hardcodes the AMD ROCm `ubuntu2404` repository, and the OS tests accept only Ubuntu 24.04.
  - AMD's ROCm 10.1.0 matrix lists Ryzen AI Max+ 395 (`gfx1151`), Ubuntu 26.04.1, and the GA 7.0 kernel with the inbox kernel driver. The signed AMD `ubuntu2604` package index contains the pinned `amdrocm10.1-gfx1151` and `amdrocm-core-dev10.1-gfx1151` packages at `10.1.0-3`. This supports the host ROCm path, not the complete application stack.
  - Application evidence is uneven for the current pins: Ollama lists Ryzen AI Max+ 395 and requires ROCm v7 on Linux but does not specify Ubuntu releases; vLLM documents Linux and ROCm 7.0.2+ for Ryzen AI Max, but its stable wheel matrix lists ROCm 7.0 and 7.2.1; llama.cpp documents a generic HIP build path; SD.Next's AMD guide lists Ubuntu 24.04 and 22.04; AMD's ComfyUI ROCm guide lists Ubuntu 24.04 and 22.04 with Instinct GPUs. These sources do not certify the full pinned `gfx1151` stack on Ubuntu 26.04.
  - Ubuntu 26.04's GA kernel version meets the existing kernel minimum of 7.0, but each app's exact install path and runtime smoke checks still need validation on the target.
- Current conclusion: Candidate direction, not yet binding: support Ubuntu 26.04 LTS instead of 24.04; keep interim releases out of scope; add each future LTS only after release-specific compatibility validation. Retain the Ryzen AI Max+ 395 and five-app scope. Validate the 26.04 host repository, OS dependencies, pinned app runtimes, and runtime smoke checks before enabling the release. Do not accept arbitrary versions `>=26.04` or infer support for future releases.
- Promotion to DECISIONS.yml: none
- Evidence / references:
  - [AMD ROCm 10.1.0 compatibility matrix](https://rocm.docs.amd.com/en/latest/compatibility/compatibility-matrix.html)
  - [AMD Ubuntu 26.04 ROCm package index](https://stable.repo.amd.com/rocm/core/packages/ubuntu2604/dists/stable/main/binary-amd64/Packages.gz) and [signed InRelease](https://stable.repo.amd.com/rocm/core/packages/ubuntu2604/dists/stable/InRelease)
  - [Ollama GPU support](https://docs.ollama.com/gpu), [vLLM stable GPU installation](https://docs.vllm.ai/en/stable/getting_started/installation/gpu/), and [llama.cpp build guide](https://github.com/ggml-org/llama.cpp/blob/master/docs/build.md)
  - [SD.Next AMD ROCm guide](https://vladmandic.github.io/sdnext-docs/AMD-ROCm/) and [AMD ComfyUI ROCm installation](https://rocm.docs.amd.com/projects/comfyui/en/docs-26.04/install/comfyui-install.html)
  - User-provided `/etc/os-release`; `install.sh`, `install.test.sh`, and current project decisions.

## Append Template (Copy and Append at EOF)

### Entry {next-sequence} ({timestamp})
- Why now:
- Findings / trade-offs:
- Current conclusion:
- Promotion to DECISIONS.yml:
- Evidence / references (optional):

### Entry 0002 (2026-10-31)
- Why now: The pre-promotion audit checked whether the requested OS-scope change still fits the project objective and active installer contracts.
- Findings / trade-offs:
  - The broad scan covered OS detection and user-facing instructions, the Ryzen APU, kernel and host driver requirements, the AMD ROCm repository and package pins, app-local Python/PyTorch runtimes, all five applications, and their tests. The selected scope is not based on the OS check alone.
  - The user-selected boundary is Ubuntu 26.04 LTS as the initial target; Ubuntu 24.04 and interim releases are excluded. Each later LTS must be separately validated and explicitly added before the installer accepts it.
  - AMD's ROCm 10.1.0 compatibility matrix and the matching signed `ubuntu2604` package index support the host ROCm path. The app documentation does not certify every current pinned runtime on this host release, so the existing per-app compatibility gate and runtime smoke checks remain required.
  - The installer must reject unsupported releases before system changes. It must not infer support from a numeric `>=26.04` comparison, silently omit an app, change an approved pin, or downgrade host ROCm to compensate for an app runtime.
- Current conclusion: The direction passes validation for promotion, with the exact-release boundary above. Keep the CPU, five-app set, install scope, non-destructive behavior, and runtime checks unchanged. Promote the supported-host policy, the release-specific compatibility gate, and the matching ROCm repository requirement; implementation validation must still verify the 26.04 paths and tests.
- Promotion to DECISIONS.yml: pending -> platform-001-supported-host, platform-002-1-compatibility-gate, platform-002-3-host-rocm-pin
- Evidence / references (optional): The sources and local artifacts in Entry 0001; the user's selected release scope.

### Entry 0003 (2026-11-01)
- Why now: A read-only preflight on the target host passed the updated OS check but failed CPU identification.
- Findings / trade-offs: The host reports `AMD RYZEN AI MAX+ 395 w/ Radeon 8060S`; the existing case-sensitive substring check rejects this exact target. Matching case-insensitively while requiring the `Ryzen AI Max+ 395` SKU fixes the false negative without accepting related SKUs or broadening hardware support.
- Current conclusion: Keep the exact Ryzen AI Max+ 395 hardware scope and make model-name matching case-insensitive. Exercise the reported host string and nearby non-target SKUs in `install.test.sh`.
- Promotion to DECISIONS.yml: promoted -> platform-001-supported-host
- Evidence / references (optional): Read-only `lscpu` and installer preflight output; the uppercase regression test failed before the matching change.

### Entry 0004 (2026-11-01)
- Why now: Implementation and closeout checks completed for the validated Ubuntu 26.04 target.
- Findings / trade-offs:
  - `install.sh` now accepts Ubuntu 26.04 point releases only, uses AMD's `ubuntu2604` repository, and rejects Ubuntu 24.04, interim releases, and unvalidated future LTS releases before system changes. The CPU check handles capitalization variants while rejecting nearby non-target SKUs.
  - `bash -n install.sh install.test.sh` and `bash install.test.sh` pass. A read-only preflight on the target host passed with kernel `7.0.0-38-generic`, the Ryzen AI Max+ 395 model string, and GPU device access. AMD's signed 26.04 package metadata contains both pinned ROCm packages at `10.1.0-3`.
  - The no-argument installer and live app GPU smoke checks were not run because they would modify system/app state. The installer continues to run its required smoke checks during installation; the exact end-to-end app stack on this host remains unverified until that operation is performed.
- Current conclusion: The OS gate, matching ROCm repository, CPU identification, decision contracts, and automated tests align with the approved scope. Future LTS releases remain disabled until individually validated. No additional binding rule was discovered.
- Promotion to DECISIONS.yml: implementation approved -> platform-001-supported-host, platform-002-1-compatibility-gate, platform-002-3-host-rocm-pin
- Evidence / references (optional): Focused installer tests, read-only host preflight, and AMD ROCm 10.1.0/Ubuntu 26.04 package metadata.

### Entry 0005 (2026-11-01)
- Why now: A focused Ubuntu package check found an unavailable build dependency in the installer.
- Findings / trade-offs:
  - Ubuntu 26.04 has no candidate for `libncursesw5-dev`, while `libncurses-dev` is available. The installer now requires the available package, and the regression suite prevents restoring the unavailable package name.
  - The other OS dependencies missing on this host all have Ubuntu 26.04 package candidates. The regression test failed before the package-name correction.
- Current conclusion: The Ubuntu 26.04 dependency list now uses a package available from the target release; this is an implementation correction within the existing supported-host decision, not a change to the support scope.
- Promotion to DECISIONS.yml: none; no new binding rule was introduced.
- Evidence / references (optional): Read-only `apt-cache policy` checks for the missing OS dependencies and the focused regression test.

### Entry 0006 (2026-11-01)
- Why now: Close out the Ubuntu 26.04 dependency correction after focused validation.
- Findings / trade-offs:
  - `install.sh` now uses `libncurses-dev`, and `install.test.sh` guards against the unavailable package name. Bash syntax checks, the installer regression suite, and read-only host preflight all pass; every required OS package has an Ubuntu 26.04 candidate in the configured repositories.
  - The full installation and live application GPU smoke tests remain unrun because they modify system and application state.
- Current conclusion: The package availability blocker is resolved without changing the supported OS scope or active decision constraints. End-to-end application behavior remains unverified until installation.
- Promotion to DECISIONS.yml: none; the existing approved decisions remain current.
- Evidence / references (optional): `bash -n install.sh install.test.sh`, `bash install.test.sh`, read-only `apt-cache policy` checks, and read-only host preflight.
