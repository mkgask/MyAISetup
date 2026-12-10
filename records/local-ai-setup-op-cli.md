# Decision Record: local-ai-setup-op-cli

## Metadata
- Created At: 2026-12-10
- Scope: Root operational command for serving vLLM and Ollama through OpenAI-compatible APIs.

## Notes
- This file is append-only discussion history.
- Do not add mutable tracking fields here (status, remaining work, open action items).
- Do not keep open-question backlogs here. If clarification is needed, ask in chat and append the resolved facts.
- If a fact becomes a binding implementation constraint, promote it to DECISIONS.yml.
- Keep each entry as short as the discussion allows.
- Evidence and detailed promotion metadata are optional; omit them when the entry stays clear without them.

## Entry List

### Entry 0001 (2026-12-10)
- Why now: The user requested a root `op.sh` interface such as `./op.sh serve vllm <model-id>` and `./op.sh serve ollama <model-id>` for OpenAI-compatible API serving.
- Findings / trade-offs:
  - The root `DECISIONS.yml` is canonical and has no current operations/serve decision. The supported application, installation, model acquisition, and vLLM MPI decisions are implementation-approved.
  - vLLM's installed environment is project-local and must be activated through `local-ai-setup/activate-vllm.sh` to apply the selected MPI runtime. The current README uses `vllm serve <model> --host 127.0.0.1 --port 8000`; a Hugging Face model ID may be downloaded by vLLM on first use.
  - Ollama exposes OpenAI-compatible endpoints from its daemon at port 11434. Its model is selected in each API request, not bound at daemon startup. The README documents runtime model acquisition; `ollama pull <model>` can make the requested model available before serving. Keep Ollama data in `local-ai-setup/ollama/models`.
  - `install.sh` already validates Ollama daemon startup without a model and prints the project-local launch command. `install.test.sh` is a shell-based test suite; serving must remain a runtime operation and must not alter installation behavior.
  - The bounded focus is the root CLI, model acquisition/selection semantics, local API bind addresses, the project-local Ollama model directory, vLLM MPI activation, README usage, and shell-level tests. Installer refactoring, other applications, remote exposure, and changes to runtime pins are excluded.
- Current conclusion: Candidate direction: add `op.sh serve <vllm|ollama> <model-id>`; use vLLM's MPI-aware helper and loopback OpenAI API on port 8000; for Ollama, acquire the requested model through its native pull operation, then run its daemon with the project-local model directory and explain that API clients still send the same model ID in each request to `http://127.0.0.1:11434/v1`. The command should fail with usage on missing/unsupported arguments and preserve foreground Ctrl+C shutdown. Discussion-validation must confirm that these runtime downloads fit the existing model-scope contract, that Ollama's non-model-bound daemon semantics are explicit, and that loopback defaults and argument behavior satisfy the request without broadening the supported stack.
- Promotion to DECISIONS.yml: Pending discussion-validation.
- Evidence / references (optional): [`DECISIONS.yml`](../DECISIONS.yml); [`README.md`](../README.md); [`install.sh`](../install.sh); [`install.test.sh`](../install.test.sh); [`activate-vllm.sh`](../local-ai-setup/activate-vllm.sh); [Ollama OpenAI compatibility](https://docs.ollama.com/api/openai-compatibility); [`local-ai-setup-readme-usage.md`](./local-ai-setup-readme-usage.md).

## Append Template (Copy and Append at EOF)

### Entry {next-sequence} ({timestamp})
- Why now:
- Findings / trade-offs:
- Current conclusion:
- Promotion to DECISIONS.yml:
- Evidence / references (optional):

### Entry 0002 (2026-12-10)
- Why now: Validate whether Ollama's model can be acquired before starting the daemon as proposed in Entry 0001.
- Findings / trade-offs: The installed pinned Ollama CLI is 0.40.11. Its `pull` command is a client of the daemon and warns when no server is running; `serve` accepts `OLLAMA_HOST` and `OLLAMA_MODELS` environment configuration but no model argument. A single `serve ollama <model-id>` command must therefore start the project-local daemon, wait for its local version endpoint, pull the requested model through that daemon, then keep the daemon alive. Startup, pull, or readiness failures must stop the child process; normal foreground operation must preserve Ctrl+C shutdown. The existing root CLI is to remain scoped to vLLM and Ollama.
- Current conclusion: Refine the candidate accordingly: Ollama serving is a supervised daemon lifecycle, not a direct `exec` of `ollama serve`. The requested model is explicitly pulled into the project-local store before the command reports the API ready; clients still select it in each OpenAI-compatible request. Discussion-validation must assess the added process-management and cleanup requirements, as well as confirm the model-download interpretation against the README's user-directed runtime-download examples and active application scope.
- Promotion to DECISIONS.yml: Pending discussion-validation.
- Evidence / references (optional): Pinned local CLI `ollama --version`, `ollama pull --help`, and `ollama serve --help`; [`README.md`](../README.md); [Ollama OpenAI compatibility](https://docs.ollama.com/api/openai-compatibility).

### Entry 0003 (2026-12-10)
- Why now: Complete the required pre-promotion validation against the original request and active contracts.
- Findings / trade-offs: The bounded scan covered the project-level decision list and its scope rule, application/model and runtime decisions, linked README/model-usage and vLLM MPI records, root installer launch/smoke behavior, the existing test harness, the vLLM activation helper, and pinned Ollama CLI semantics. The focus on one root serving command and its user-facing guidance/tests follows from the requested interface. The old application-level phrase that model downloads are out of scope is broader than the existing README's explicit user-directed runtime download examples; clarify its ownership rather than let the new command silently conflict. Installer and installer smoke behavior must continue to download no models. A serve invocation may retrieve only its explicit model argument. Ollama's daemon does not bind that model; OpenAI clients must send it in each request. The additional supervised daemon lifecycle is justified because the pinned Ollama `pull` command requires a running server. Loopback-only binds preserve the local-use posture and avoid introducing a remote-serving policy.
- Current conclusion: PASS for promotion. Clarify `applications-001-supported-ai-stack` by moving model-download scope into a child rule: installer/setup smoke checks do not download models, while an explicit user-invoked operation may retrieve only the requested model using the application's native behavior. Add an `Operations` decision for `op.sh serve <vllm|ollama> <model-id>` with project-root paths, loopback defaults (vLLM port 8000; Ollama port 11434), MPI-aware vLLM activation, Ollama project-local storage and supervised start/readiness/pull/cleanup, API endpoint/model-selection guidance, and usage/error behavior. Keep the existing app pins, installation flow, smoke checks, and supported app list unchanged. No unresolved direction remains.
- Promotion to DECISIONS.yml: Validated for promotion -> `applications-001-supported-ai-stack`, new child `applications-001-3-user-directed-model-downloads`, new `operations-001-openai-api-serving`.
- Evidence / references (optional): Active contracts in [`DECISIONS.yml`](../DECISIONS.yml); [`README.md`](../README.md); [`install.sh`](../install.sh); [`install.test.sh`](../install.test.sh); [`activate-vllm.sh`](../local-ai-setup/activate-vllm.sh); pinned Ollama CLI help output; [Ollama OpenAI compatibility](https://docs.ollama.com/api/openai-compatibility); [`local-ai-setup-readme-usage.md`](./local-ai-setup-readme-usage.md); [`local-ai-setup-vllm-mpi-runtime.md`](./local-ai-setup-vllm-mpi-runtime.md).

### Entry 0004 (2026-12-10)
- Why now: Record the implementation and deterministic validation results for the promoted serving contract.
- Findings / trade-offs: Root `op.sh` now resolves application paths from its own location, uses the MPI-aware vLLM helper with a loopback-only API, and supervises the project-local Ollama daemon through readiness, requested-model pull, foreground serving, and cleanup. `op.test.sh` uses isolated stubs to verify argument errors, vLLM activation/arguments, Ollama model storage and pull selection, interruption cleanup, and readiness/pull failure cleanup. README usage documents both endpoints and Ollama's per-request model field. `bash -n op.sh op.test.sh` and `bash op.test.sh` passed. No real model was downloaded and no inference was run; ShellCheck is not installed in the environment.
- Current conclusion: The changed artifacts match the promoted contracts. Mark `applications-001-supported-ai-stack`, `applications-001-3-user-directed-model-downloads`, and `operations-001-openai-api-serving` `✅️Implementation Approved`. No implementation blocker remains. Real hardware/model inference remains unverified and is outside this CLI contract check.
- Promotion to DECISIONS.yml: Finalize the three affected decisions as implementation-approved.
- Evidence / references (optional): [`op.sh`](../op.sh); [`op.test.sh`](../op.test.sh); [`README.md`](../README.md); `bash -n op.sh op.test.sh`; `bash op.test.sh`.

### Entry 0005 (2026-12-10)
- Why now: Final review found a local-daemon collision risk before model pulls.
- Findings / trade-offs: If another Ollama API already responds on `127.0.0.1:11434`, a client-side `ollama pull` could target that unmanaged daemon rather than the project-local process and model store. The launcher must refuse the operation before creating project model data or issuing a pull. This refines, but does not expand, the approved local-only serve behavior.
- Current conclusion: Update `operations-001-openai-api-serving` to require rejecting an already-responding Ollama API, and keep the affected decisions in `⚠️Implementing` until the new regression test and final checks pass.
- Promotion to DECISIONS.yml: Update existing decision -> `operations-001-openai-api-serving`.
- Evidence / references (optional): Pinned Ollama CLI host-selection behavior; [`op.sh`](../op.sh); [`op.test.sh`](../op.test.sh).

### Entry 0006 (2026-12-10)
- Why now: Validate the daemon-collision guard and close the implementation after the regression test passed.
- Findings / trade-offs: The launcher now checks the loopback Ollama version endpoint before creating the project model directory or starting a daemon. The new test confirms an existing API is rejected and receives no pull. `bash -n op.sh op.test.sh`, the complete `bash op.test.sh` suite, both decision YAML parses, VS Code diagnostics, and `git diff --check` passed. ShellCheck and real model inference were unavailable/not performed.
- Current conclusion: The implementation satisfies the refined serving contract. Mark `applications-001-3-user-directed-model-downloads` and `operations-001-openai-api-serving` `✅️Implementation Approved`; the parent supported-stack decision remains implementation-approved. No blocking risk remains within scope.
- Promotion to DECISIONS.yml: Finalize the affected child and operations decisions as implementation-approved.
- Evidence / references (optional): [`op.sh`](../op.sh); [`op.test.sh`](../op.test.sh); `bash -n op.sh op.test.sh`; `bash op.test.sh`; Ruby YAML parsing; `git diff --check`.

### Entry 0007 (2026-12-11)
- Why now: The user requested distinct visual formatting for the root operations command's messages, while explicitly excluding logging levels or a logging system.
- Findings / trade-offs: Current `printf` calls in `op.sh` emit unstyled start/progress/success text and `Error:` failures. The output destinations already distinguish failures (stderr) from normal progress (stdout). The relevant surface is only these launcher messages and their shell tests. `PRINCIPLES.md` defines project logging behavior, but this request is not about logs and must not alter that policy, add log files, or introduce a logging abstraction. No current non-fatal warning condition exists, so do not invent one merely to emit a warning.
- Current conclusion: Candidate output contract: show `❌️ERROR` in red and `⚠️WARNING` in yellow on stderr; show `✅️SUCCESS` in green and `INFO` without emoji or color on stdout. Emit ANSI colors only to a terminal and keep redirected output plain. Keep existing message meaning and stdout/stderr routing; add no logging concepts or new warning conditions. Discussion-validation must confirm this remains display-only and that the tests cover colored terminal output and plain redirected output.
- Promotion to DECISIONS.yml: Pending discussion-validation -> update `operations-001-openai-api-serving` only.
- Evidence / references (optional): User request; [`op.sh`](../op.sh); [`op.test.sh`](../op.test.sh); [`.docs/PRINCIPLES.md`](../.docs/PRINCIPLES.md).

### Entry 0008 (2026-12-11)
- Why now: Validate the proposed output refinement against the user request and active operation contract before promotion.
- Findings / trade-offs: The scan covered every user-facing `printf` in `op.sh`, the dedicated test suite, the current `operations-001-openai-api-serving` contract, and the repository logging guidance. Narrowing to message labels, ANSI color selection, and stdout/stderr preservation is justified because no other behavior or output surface is requested. Keeping ANSI off redirected streams makes command output stable for scripts; respecting `NO_COLOR` also preserves user terminal preferences. The logging policy remains untouched, and there is no existing warning condition to relabel.
- Current conclusion: PASS. Update only `operations-001-openai-api-serving` to require `❌️ERROR` red and `⚠️WARNING` yellow on stderr, `✅️SUCCESS` green on stdout, and plain `INFO` on stdout; colors apply only to terminal output and are suppressed when `NO_COLOR` is set. Preserve message meaning and stream routing. Add no log system, logging levels, log files, or warning conditions. The acceptance check is a shell test that confirms ANSI color on a TTY, plain labels on redirected output, and unchanged stream ownership.
- Promotion to DECISIONS.yml: Validated for promotion -> `operations-001-openai-api-serving` only.
- Evidence / references (optional): User request; active [`DECISIONS.yml`](../DECISIONS.yml); [`op.sh`](../op.sh); [`op.test.sh`](../op.test.sh); [`.docs/PRINCIPLES.md`](../.docs/PRINCIPLES.md).

### Entry 0009 (2026-12-11)
- Why now: Record the implementation outcome for the approved display-only output contract.
- Findings / trade-offs: `op.sh` now formats ERROR/WARNING/SUCCESS with their requested labels and applies red/yellow/green ANSI colors only to terminal streams, unless `NO_COLOR` is set. INFO is plain text without emoji or color. Existing stdout/stderr routing and message meanings remain intact; no warning condition or logging mechanism was added. `op.test.sh` verifies all four labels on redirected streams and a pseudo-terminal, `NO_COLOR`, and the actual vLLM/Ollama progress, readiness, and pull-failure paths. `bash -n op.sh op.test.sh` and `bash op.test.sh` passed.
- Current conclusion: The implementation matches the display contract. Mark `operations-001-openai-api-serving` `✅️Implementation Approved`. No remaining risk was found within the requested output-only scope.
- Promotion to DECISIONS.yml: Finalize `operations-001-openai-api-serving` as implementation-approved.
- Evidence / references (optional): [`op.sh`](../op.sh); [`op.test.sh`](../op.test.sh); `bash -n op.sh op.test.sh`; `bash op.test.sh`.
