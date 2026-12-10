# Decision Record: local-ai-setup-ubuntu-2604-rocm-signing-key

## Metadata
- Created At: 2026-11-01
- Scope: Authenticate and safely rotate the AMD ROCm Core APT signing key for Ubuntu 26.04.

## Notes
- This file is append-only discussion history.
- Do not add mutable tracking fields here (status, remaining work, open action items).
- Do not keep open-question backlogs here. If clarification is needed, ask in chat and append the resolved facts.
- If a fact becomes a binding implementation constraint, promote it to DECISIONS.yml.
- Keep each entry as short as the discussion allows.
- Evidence and detailed promotion metadata are optional; omit them when the entry stays clear without them.

Record boundary guidance:
- This key-trust discussion is separate from the broader Ubuntu 26.04 support record: [local-ai-setup-ubuntu-2604-support.md](./local-ai-setup-ubuntu-2604-support.md).
- Keep one record focused on one cohesive decision theme. If an independent question, component, or follow-up appears, start a new `discussion-id` instead of extending unrelated history.
- Use a practical reviewability signal: when a record reaches roughly 10 entries or 1,000 words, close it at a natural boundary and continue in a new record.

Append rules:
- Append at EOF only; do not edit earlier sections.
- Do not add status tracking or remaining-work items.

## Entry List

### Entry 0001 (2026-11-01)
- Why now: The first Ubuntu 26.04 installation reached the ROCm APT index update and failed with `NO_PUBKEY FA296B056C5BB456`.
- Findings / trade-offs:
  - The active constraints `platform-002-1-compatibility-gate` and `platform-002-3-host-rocm-pin` require a supported repository path and pinned ROCm packages; they do not permit bypassing APT signature verification.
  - `install.sh` downloads `https://repo.radeon.com/rocm/rocm.gpg.key`, whose current primary fingerprint is `CA8BB4727A47B4D09B4EE8969386B48A1A693C5C`. The current Ubuntu 26.04 ROCm Core `InRelease` is signed by subkey `FA296B056C5BB456`, belonging to primary fingerprint `D0F004A0025A1145C7807FCD0701EAC4D5E02107`.
  - Fetching the key by its full primary fingerprint from `keyserver.ubuntu.com` produced that exact key, and `gpgv` verified the current AMD `InRelease`. AMD's published installation instructions still use the old key URL and note that the key may change.
  - The failed run left the installer's old keyring and source entry in place. The current installer rejects a nonmatching keyring, so the repair must safely migrate the known old installer key while continuing to reject unrelated key/source files.
  - The user selected runtime retrieval from `keyserver.ubuntu.com` with the full primary fingerprint pinned and verified. Keep APT signature verification enabled.
- Current conclusion: Candidate direction is to fetch by the full primary fingerprint, reject any downloaded key that does not match it before installation, and replace only the known installer-managed legacy keyring. Keep the Ubuntu 26.04 repository URL and ROCm package pins unchanged. Discussion-validation must confirm the trust boundary, fail-closed behavior, and safe rerun/migration behavior before promotion.
- Promotion to DECISIONS.yml: pending discussion-validation; proposed -> platform-002-4-rocm-repository-signing-key
- Evidence / references (optional): User's APT output; `gpg --show-keys` for both key sources; `gpgv` verification of `https://stable.repo.amd.com/rocm/core/packages/ubuntu2604/dists/stable/InRelease`; AMD's [Ubuntu package-manager instructions](https://rocm.docs.amd.com/projects/install-on-linux/en/develop/install/install-methods/package-manager/package-manager-ubuntu.html).

### Entry 0002 (2026-11-01)
- Why now: Validate the proposed key-trust direction against the project objective and active decisions before promotion.
- Findings / trade-offs:
  - The bounded scan covered the host decision and ROCm pin, installer repository/keyring setup, current tests, AMD's published key instructions, and the actual signed Ubuntu 26.04 repository metadata. Narrowing to key identity, verification, and safe rerun migration is justified; ROCm version, repository URL, app stack, and OS scope do not need to change.
  - The fetched key is pinned by its full primary fingerprint, and the staged key verifies the current AMD `InRelease`. The proposed implementation keeps `signed-by` and APT's signature checks enabled, rejects mismatches before installing the key, updates only the known legacy installer keyring, and fails on unrelated files.
  - The user approved using `keyserver.ubuntu.com` with the full primary fingerprint pinned. Keyserver availability and future key rotation remain explicit operational dependencies; a changed fingerprint must fail closed until the decision is reviewed.
- Current conclusion: Direction passes pre-promotion validation and fits the existing compatibility and ROCm pin contracts. Promote `platform-002-4-rocm-repository-signing-key`; no other decision change is needed.
- Promotion to DECISIONS.yml: validated for promotion -> platform-002-4-rocm-repository-signing-key
- Evidence / references (optional): Full-fingerprint keyserver lookup, `gpgv` verification of the signed AMD `InRelease`, active `DECISIONS.yml`, current installer and tests, and the user-selected key-source approach.

### Entry 0003 (2026-11-01)
- Why now: Record the result of decision promotion before implementation begins.
- Findings / trade-offs:
  - `platform-002-4-rocm-repository-signing-key` is now active in both the canonical and Japanese decision files with status `⚠️Discussion Approved` and a link to this record.
  - The binding contract pins the primary fingerprint, keeps APT signature verification enabled, and limits legacy-keyring migration to known installer-managed state.
- Current conclusion: The validated key-trust decision is promoted and ready for implementation. Existing repository and package pins remain unchanged.
- Promotion to DECISIONS.yml: promoted -> platform-002-4-rocm-repository-signing-key
- Evidence / references (optional): YAML parsing and targeted checks of both decision files.

### Entry 0004 (2026-11-01)
- Why now: Record the implementation outcome for the promoted ROCm signing-key contract.
- Findings / trade-offs:
  - `install.sh` now fetches by the approved primary fingerprint and verifies the sole primary fingerprint in an isolated temporary GnuPG home before and after dearmoring. The source-scoped `signed-by` entry and APT signature checks remain enabled.
  - A current keyring is preserved. The known legacy keyring is replaced only when its APT source exactly matches the generated repository entry; unknown or ambiguous keys and mismatched source state fail closed.
  - Bash syntax checks and `install.test.sh` passed. Live retrieval returned the approved fingerprint, and `gpgv` verified AMD's current Ubuntu 26.04 `InRelease` with the expected signing subkey.
  - Validation did not modify system APT configuration or packages; an end-to-end migration on the target host was not run.
- Current conclusion: The promoted trust contract is implemented and its focused checks pass. No repository URL or ROCm package pin changed.
- Evidence / references (optional): `bash -n install.sh`, `bash -n install.test.sh`, `bash install.test.sh`, the live Ubuntu keyserver response, and `gpgv` verification of the AMD Ubuntu 26.04 `InRelease`.
