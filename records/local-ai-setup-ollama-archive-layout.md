# Decision Record: local-ai-setup-ollama-archive-layout

## Metadata
- Created At: 2026-11-01
- Scope: Install the pinned Ollama AMD release from its base and ROCm archives.

## Notes
- This file is append-only discussion history.
- Do not add mutable tracking fields here (status, remaining work, open action items).
- Do not keep open-question backlogs here. If clarification is needed, ask in chat and append the resolved facts.
- If a fact becomes a binding implementation constraint, promote it to DECISIONS.yml.
- Keep each entry as short as the discussion allows.
- Evidence and detailed promotion metadata are optional; omit them when the entry stays clear without them.

Record boundary guidance:
- This archive-composition discussion is separate from the broader installer implementation and idempotency records: [local-ai-setup-implementation.md](./local-ai-setup-implementation.md) and [local-ai-setup-install-idempotency.md](./local-ai-setup-install-idempotency.md).
- Keep one record focused on one cohesive decision theme. If an independent question, component, or follow-up appears, start a new `discussion-id` instead of extending unrelated history.
- Use a practical reviewability signal: when a record reaches roughly 10 entries or 1,000 words, close it at a natural boundary and continue in a new discussion ID.

Append rules:
- Append at EOF only; do not edit earlier sections.
- Do not add status tracking or remaining-work items.

## Entry List

### Entry 0001 (2026-11-01)
- Why now: The user's Ubuntu 26.04 run downloaded the pinned 0.97 GiB AMD archive, then failed with "The verified Ollama archive has an unexpected layout." The user noted that roughly 1.3 TiB of storage remains available.
- Findings / trade-offs:
  - The active decisions pin Ollama v0.40.11 and its AMD archive SHA-256, keep applications project-local, preserve existing/partial state, and prohibit model downloads.
  - The cached AMD archive matches its approved SHA-256. Its tar entries have only the `lib/` top-level tree, including `lib/ollama/rocm_v7_2`; it contains no `bin/ollama`. Extraction succeeds, but `wse_install_ollama` then requires both `bin/ollama` and `lib/ollama`, so the failure is an archive-composition mismatch rather than a storage-capacity error.
  - Ollama's v0.40.11 upstream installer downloads the base `ollama-linux-amd64` archive before the `ollama-linux-amd64-rocm` add-on. The v0.40.11 GitHub release publishes both: the base archive digest is `7bedab90dd122661be78798e9f0edf37fccf0cccf2699d2c58ea1a3afdc04b6d`; the existing ROCm archive digest remains `0e45493c905b781108cdce1986dfcdb629b29c829f326ded12fc4abde1299d8e`.
  - The installer publishes the local Ollama directory only after its layout check, so this failure has not replaced a partial install. The verified ROCm archive remains cached and can be reused.
- Current conclusion: Candidate direction: pin and verify both official v0.40.11 assets, extract the base archive and ROCm add-on into the same isolated staging tree, then validate the expected local layout before publishing it. Preserve the existing app-local target, checksum-verified cache, no-model smoke check, and failure behavior. Do not change the Ollama release or the host ROCm pin.
- Promotion to DECISIONS.yml: pending discussion-validation; proposed update -> `applications-001-1-release-pins`
- Evidence / references (optional): The user-provided installer log; SHA-256 and read-only tar inspection of the local cached ROCm archive; [Ollama v0.40.11 release assets](https://github.com/ollama/ollama/releases/tag/v0.40.11); [upstream v0.40.11 installer](https://github.com/ollama/ollama/blob/v0.40.11/scripts/install.sh); active `DECISIONS.yml`, `install.sh`, and `install.test.sh`.

### Entry 0002 (2026-11-01)
- Why now: Narrow the broad scan to the concrete archive contract before pre-promotion validation.
- Findings / trade-offs:
  - Focus on both pinned assets, checksum verification, extraction into one private staging root, resulting `bin/ollama` and `lib/ollama` layout, verified-cache reuse, and preventing publication of incomplete installs.
  - Out of scope: changing Ollama or ROCm versions, changing global/app-local ownership, downloading models, broad storage management, or changing other applications. The already verified ROCm archive should remain reusable.
  - The upstream installer and release metadata support the two-asset direction, but the base archive is not present locally for direct inspection. Discussion-validation should confirm the asset digest and that the proposed test/validation path covers the expected layout without introducing an unpinned fallback.
- Current conclusion: Keep the current Ollama v0.40.11 pin and app-local behavior; add the official base archive's exact digest alongside the existing ROCm archive digest if the two-asset direction passes validation.
- Promotion to DECISIONS.yml: pending discussion-validation; candidate refinement -> `applications-001-1-release-pins`
- Evidence / references (optional): The bounded code/test scan; the pinned upstream installer downloads and extracts the base archive before the AMD add-on; GitHub release metadata for both v0.40.11 assets.

### Entry 0003 (2026-11-01)
- Why now: Validate the archive-composition direction against the original install objective and active decisions before promotion.
- Findings / trade-offs:
  - The broad scan covered Ollama release pins, app-local install paths, checksum caching, archive extraction, existing/partial-state handling, no-model runtime checks, and the pinned upstream installer. Narrowing to the two assets and their staging/layout checks is justified.
  - The user-reported transfer completed, the cached ROCm archive matches its approved SHA-256, and the error occurs after successful extraction when the expected executable is absent. This supports an archive-composition fix rather than storage changes.
  - GitHub release metadata supplies an exact digest for the base archive; the v0.40.11 upstream installer composes base first and ROCm second. Pinning both assets and extracting them under the existing app-local target preserves the exact release, GPU libraries, existing-state contract, and no-model boundary.
  - The base archive has not been downloaded for direct local inspection. The implementation must therefore validate the combined staging layout before publishing it and cover missing/invalid layout in tests; no unpinned fallback is allowed.
- Current conclusion: PASS for promotion. Update only `applications-001-1-release-pins` to pin the v0.40.11 base archive SHA-256 `7bedab90dd122661be78798e9f0edf37fccf0cccf2699d2c58ea1a3afdc04b6d` in addition to the existing ROCm archive SHA-256. Keep `installation-001-2-existing-state` and `testing-001-1-runtime-smoke-checks` unchanged.
- Promotion to DECISIONS.yml: validated for promotion -> `applications-001-1-release-pins`
- Evidence / references (optional): Cached archive SHA-256 and tar listing; GitHub v0.40.11 release asset digests; official v0.40.11 installer order; active installer, tests, and decision contracts.

## Append Template (Copy and Append at EOF)

### Entry {next-sequence} ({timestamp})
- Why now:
- Findings / trade-offs:
- Current conclusion:
- Promotion to DECISIONS.yml:
- Evidence / references (optional):

### Entry 0004 (2026-11-01)
- Why now: Implement and close out the validated two-archive Ollama installation contract.
- Findings / trade-offs:
  - `install.sh` downloads the pinned v0.40.11 base and ROCm assets to separate versioned cache paths, verifies each SHA-256, reuses verified cache entries, and extracts base before ROCm into one private staging tree. It publishes only after confirming `bin/ollama` and `lib/ollama/rocm_v7_2`.
  - Regression coverage exercises the actual downloader with synthetic curl/checksum fixtures and synthetic archive contents: asset URLs and digest selection, cache reuse and rejection, extraction order, and withholding an incomplete layout. Existing-install skip behavior remains covered.
  - The complete `install.test.sh` suite, Bash syntax checks, and `git diff --check` passed. No large live archive download, system-level installation, daemon startup, or model/GPU inference was performed; the base archive was not directly unpacked locally. The user's existing cache and system configuration were left untouched.
- Current conclusion: The implementation matches the validated direction. Keep the pinned release assets and the explicit base-first/ROCm-second staging and layout gate active; the existing app-local installation and no-model smoke-check contract remains unchanged.
- Promotion to DECISIONS.yml: Implementation approved -> `applications-001-1-release-pins` and `applications-001-2-ollama-archive-composition`.
- Evidence / references (optional): `install.test.sh`; `bash -n install.sh install.test.sh`; `git diff --check`; the v0.40.11 release metadata and pinned upstream installer referenced above.
