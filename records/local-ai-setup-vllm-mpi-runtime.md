# Decision Record: local-ai-setup-vllm-mpi-runtime

## Metadata
- Created At: 2026-11-01
- Scope: Resolve the Open MPI ABI dependency required by the pinned vLLM/PyTorch runtime on Ubuntu 26.04.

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
- Why now: The latest user run installed vLLM and its pinned Python packages, then failed while importing PyTorch because `libmpi_cxx.so.40` could not be loaded. The user asked for this new vLLM failure to be fixed.
- Findings / trade-offs:
  - The failure occurs after wheel installation, while importing `vllm` through PyTorch's global dependency loader. This is a native MPI runtime/ABI mismatch, not a missing Python package or a failed virtual-environment creation.
  - Ubuntu 26.04's Open MPI 5 system package does not provide the legacy `libmpi_cxx.so.40` binding required by this wheel. Ubuntu 24.04's Open MPI 4 package does provide it, but installing a library from another Ubuntu release would mix host MPI runtimes and is not an acceptable workaround.
  - The installer runs both vLLM import and PyTorch/GPU smoke checks, and later vLLM commands also need the MPI loader environment. A separate project-local runtime and explicit user activation are needed; modifying the existing vLLM virtual environment is not.
  - Open MPI 4.1.8 was built from its official source archive with the published SHA-256 `466f68e3132a1dc02710cc2011fafced8336d98359fa2dae4dddcfd5719f12a9`, C++ bindings enabled, Fortran disabled, and internal PMIx, hwloc, and libevent. A staged `DESTDIR` install passed `ompi_info --version` and `ctypes.CDLL` checks for `libmpi_cxx.so.40` before and after publishing the prefix. The test build was temporary and changed neither system packages nor the user's vLLM environment. The configure option `--disable-man-pages` was unsupported and was omitted from the successful build.
  - `installation-001-2-existing-state` requires preserving the existing vLLM environment and not silently repairing partial state. The MPI runtime must therefore be a distinct project-local component, preserve host Open MPI 5, reuse only a complete runtime, and fail without overwriting an incomplete prefix.
  - This is distinct from the earlier Python-selection failure: the pinned CPython 3.12 environment now reaches package import. Keep that history in [the Python/vLLM selection discussion](./local-ai-setup-python-vllm-selection.md).
- Current conclusion: Candidate for validation: provide the pinned vLLM wheel with Open MPI 4.1.8 C++ bindings from the checksum-verified upstream archive in a separate project-local prefix; leave system MPI and the vLLM environment untouched. Reuse only a verified complete prefix and fail on incomplete state. Set the local runtime environment for vLLM and PyTorch smoke checks and provide a user activation helper for later vLLM commands. Discussion-validation should confirm alignment with the pinned vLLM wheel and existing-state contract, coverage of both installer smoke checks and user commands, checksum verification, and that no host MPI or existing app state is replaced.
- Promotion to DECISIONS.yml: Pending discussion-validation; proposed child decision -> `runtime-002-2-vllm-openmpi-runtime`.
- Evidence / references (optional): User-provided installation log; [Open MPI v4.1 releases and checksums](https://www.open-mpi.org/software/ompi/v4.1/); [Ubuntu 26.04 Open MPI package file list](https://packages.ubuntu.com/resolute/amd64/libopenmpi40/filelist); [Ubuntu 24.04 Open MPI package file list](https://packages.ubuntu.com/noble/amd64/libopenmpi3t64/filelist); [matching vLLM issue](https://github.com/vllm-project/vllm/issues/34090); `install.sh`, `install.test.sh`, and the staged source-build, `ompi_info`, and `ctypes.CDLL` results.

## Append Template (Copy and Append at EOF)

### Entry {next-sequence} ({timestamp})
- Why now:
- Findings / trade-offs:
- Current conclusion:
- Promotion to DECISIONS.yml:
- Evidence / references (optional):

### Entry 0002 (2026-11-01)
- Why now: Refine the candidate against the existing-state contract and the project's Ubuntu 24.04 support, so the vLLM fix does not add an unnecessary MPI runtime or silently replace a compatible one.
- Findings / trade-offs:
  - Ubuntu 24.04's Open MPI 4 package includes `libmpi_cxx.so.40`, while Ubuntu 26.04's Open MPI 5 package does not. The 24.04 library is useful only when already installed and loadable; adding a system package or importing a library from another Ubuntu release is not required.
  - Prefer a loadable host `libmpi_cxx.so.40` when it is already present. If unavailable, use a separate project-local Open MPI 4.1.8 runtime built from the checksum-verified official archive.
  - If the project-local runtime target already exists, preserve it and verify its required C++ binding/runtime behavior. Reuse a complete compatible runtime regardless of version; fail explicitly without modifying it if it is incomplete or incompatible. Apply the 4.1.8 pin only when the local runtime is absent.
  - The selected host or local runtime must be the one used for both installer smoke checks and later user vLLM commands. A user activation helper can activate the existing vLLM environment and add local MPI variables only when the local fallback is selected.
- Current conclusion: Refined candidate for discussion-validation: prefer an already-installed, loadable host Open MPI C++ binding; otherwise build the checksum-pinned Open MPI 4.1.8 runtime in a separate project-local prefix. Preserve the host runtime, existing vLLM environment, and any existing local runtime. Reuse only a compatible complete runtime, fail on incomplete/incompatible local state, and propagate the selected runtime environment to smoke checks and the user activation helper. Validation should confirm this host-first/local-fallback behavior still covers Ubuntu 26.04 without adding a cross-release or global package dependency.
- Promotion to DECISIONS.yml: Pending discussion-validation; proposed child decision -> `runtime-002-2-vllm-openmpi-runtime`.
- Evidence / references (optional): Current `runtime-002-vllm-build-fallback`, `runtime-002-1-vllm-stable-wheel`, `installation-001-1-install-scope`, and `installation-001-2-existing-state`; Ubuntu package file lists linked above; `install.sh` and `install.test.sh`.

### Entry 0003 (2026-11-01)
- Why now: Validate the refined runtime direction against the original setup objective and active decision contracts before promotion.
- Findings / trade-offs:
  - The bounded scan covered the host MPI packages on both supported Ubuntu releases, the pinned vLLM/PyTorch wheel and Python environment, installer smoke-test flow, existing-install detection, local install ownership, source-build prerequisites and integrity, and the current user-facing vLLM launch guidance. The import traceback narrows the fix to a native MPI dependency while the smoke and launch surfaces define where the selected runtime must be exposed.
  - Preferring a loadable existing host binding avoids unnecessary local builds on hosts that already satisfy the ABI; the checksum-pinned project-local fallback addresses Ubuntu 26.04 without changing Open MPI 5 or installing a cross-release/system package. The distinction from the earlier Python-selection failure is justified because the pinned CPython 3.12 environment now reaches PyTorch import.
  - The candidate preserves `runtime-002-1-vllm-stable-wheel` and the Python pin. It also satisfies `installation-001-1-install-scope` by keeping the fallback user-owned and project-local, and `installation-001-2-existing-state` by preserving existing environments and failing rather than repairing incomplete or incompatible runtime state.
  - Other AI applications, vLLM wheel/PyTorch pins, system Open MPI packages, cross-release packages, model downloads, and full model inference are outside this discussion. The isolated Open MPI build and library-load checks passed, but the pinned vLLM import and GPU smoke checks have not yet been run against the user's environment; those remain required validation when the installer executes.
- Current conclusion: PASS for promotion. Add `runtime-002-2-vllm-openmpi-runtime` under `runtime-002-vllm-build-fallback`: use an already-installed host `libmpi_cxx.so.40` only when loadable; otherwise, when no compatible local runtime exists, build Open MPI 4.1.8 with C++ bindings from the official archive using SHA-256 `466f68e3132a1dc02710cc2011fafced8336d98359fa2dae4dddcfd5719f12a9` into a separate project-local prefix. Preserve existing host/application/runtime state, reuse only compatible complete runtimes, fail without overwriting incomplete or incompatible local state, and apply the selected runtime environment to installer smoke checks and user vLLM commands. Leave the parent wheel and installation decisions unchanged.
- Promotion to DECISIONS.yml: Validated for promotion -> `runtime-002-2-vllm-openmpi-runtime`.
- Evidence / references (optional): User-provided traceback; the active decision contracts listed above; Ubuntu/Open MPI package file lists and official Open MPI source checksum linked above; isolated staged build and loader checks; `install.sh` and `install.test.sh`.

### Entry 0004 (2026-11-01)
- Why now: Resolve the selection order between a pre-existing project-local MPI prefix and a loadable host binding before promotion.
- Findings / trade-offs:
  - `installation-001-2-existing-state` requires inspecting an intended component target before installation, reusing compatible existing state, and failing rather than changing partial or incompatible state. A pre-existing local MPI prefix must not be bypassed merely because the host also has a binding.
  - The non-destructive selection order is therefore: if the local prefix exists, validate and reuse it when compatible, otherwise fail without modification; only when the local prefix is absent, use a loadable host `libmpi_cxx.so.40`; build the pinned local runtime only when both are unavailable.
- Current conclusion: Refine `runtime-002-2-vllm-openmpi-runtime` to make the existing local prefix authoritative when present. This preserves the active installation contract while retaining the host fallback and the checksum-pinned Open MPI 4.1.8 fallback for the observed Ubuntu 26.04 failure.
- Promotion to DECISIONS.yml: Pending revalidation of the refined selection order; proposed child decision -> `runtime-002-2-vllm-openmpi-runtime`.
- Evidence / references (optional): `installation-001-2-existing-state`; the existing-state findings in Entry 0002 above.

### Entry 0005 (2026-11-01)
- Why now: Revalidate the final runtime-selection order after clarifying how a pre-existing local prefix interacts with the non-destructive installation contract.
- Findings / trade-offs:
  - The bounded scan remains sufficient: the failure is in the pinned vLLM/PyTorch native runtime; both supported Ubuntu host-package layouts, installer import/GPU smoke checks, existing vLLM state, local runtime ownership, and user launch environment were considered. Narrowing to one vLLM MPI child decision avoids changing the unrelated Python, wheel, ROCm, or other application contracts.
  - Checking the intended local prefix first follows `installation-001-2-existing-state`. A complete compatible prefix is reused; an incomplete or incompatible prefix fails explicitly without mutation. Only an absent local prefix permits using a loadable host binding or building the pinned fallback.
  - This selection still serves the project objective: Ubuntu 26.04 can run the pinned vLLM wheel without replacing Open MPI 5, while hosts that already satisfy the ABI need no new MPI build or system package.
  - The isolated runtime build and loader validation passed; the user's pinned vLLM import and GPU smoke remain untested until the installer executes. Other applications, model downloads, and full model inference remain outside scope.
- Current conclusion: PASS for promotion. Add only `runtime-002-2-vllm-openmpi-runtime` under `runtime-002-vllm-build-fallback`. If the project-local runtime target exists, reuse it only when complete and compatible; otherwise fail without modification. If absent, use a loadable host `libmpi_cxx.so.40`; if neither is available, build Open MPI 4.1.8 with C++ bindings from the official archive pinned to SHA-256 `466f68e3132a1dc02710cc2011fafced8336d98359fa2dae4dddcfd5719f12a9` into a separate project-local prefix. Keep host and app state untouched, and apply the selected runtime to installer smoke checks and user vLLM commands. Leave the existing wheel and installation decisions unchanged.
- Promotion to DECISIONS.yml: Validated for promotion -> `runtime-002-2-vllm-openmpi-runtime`.
- Evidence / references (optional): `runtime-002-1-vllm-stable-wheel`, `installation-001-1-install-scope`, `installation-001-2-existing-state`, linked Open MPI/Ubuntu package references, isolated staged build and loader checks, and `install.sh` / `install.test.sh`.

### Entry 0006 (2026-11-01)
- Why now: Record the implementation outcome and close the promoted runtime decision after deterministic validation.
- Findings / trade-offs:
  - `bash -n install.sh install.test.sh` and the full `bash ./install.test.sh` suite passed. The focused coverage includes local-runtime reuse and preservation, host-runtime reuse, checksum-verified download/cache handling, staged local build, selected-runtime smoke environment, and activation-helper behavior.
  - The implementation keeps the host Open MPI and existing vLLM environment untouched. It does not repair partial runtime or user-owned helper state.
  - The user's live vLLM import and GPU smoke test were not run in this session; the passing installer suite does not establish real-hardware inference compatibility.
- Current conclusion: The implementation matches `runtime-002-2-vllm-openmpi-runtime`; mark it `✅️Implementation Approved`. No code-level blocker remains. Live vLLM/GPU validation remains an explicit environment-specific limitation.
- Promotion to DECISIONS.yml: Status finalized as `✅️Implementation Approved` for `runtime-002-2-vllm-openmpi-runtime`.
- Evidence / references (optional): `bash -n install.sh install.test.sh`; `bash ./install.test.sh`; `install.sh`; `install.test.sh`.
