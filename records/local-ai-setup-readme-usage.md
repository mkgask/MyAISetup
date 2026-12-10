# Decision Record: local-ai-setup-readme-usage

## Metadata
- Created At: 2026-11-01
- Scope: User-facing README guidance for operating the installed AI applications.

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

### Entry 0001 (2026-11-01)
- Why now: A user-facing README was requested, with only a brief installer explanation and practical guidance for using the five applications after setup.
- Findings / trade-offs:
  - The active application, platform, Python/runtime, project-local install-root, and ROCm launch-path decisions are implementation-approved. The README should explain use without becoming a second source of binding constraints.
  - The installer places user-owned components below `local-ai-setup/` in its invoking directory and prints exact launch commands. The llama.cpp build produces `llama-cli`; Ollama uses a configured project-local model directory; vLLM requires sourcing `activate-vllm.sh`; ComfyUI and SD.Next launch commands include the detected host ROCm library path.
  - The approved application scope excludes model downloads. The guide should show how users supply or select models and avoid implying that installation validates model inference or full UI behavior.
- Current conclusion: Create a Japanese root `README.md` with a short setup section and usage examples for llama.cpp, Ollama, vLLM, ComfyUI, and SD.Next. Base commands on the installer's printed locations, preserve the required vLLM and image-app environment setup, and describe model preparation as a separate user step. Do not modify application pins or installer behavior; no new active constraint is proposed.
- Promotion to DECISIONS.yml: none
- Evidence / references (optional): [`install.sh`](../install.sh) launch summary and project paths; [`DECISIONS.yml`](../DECISIONS.yml) application, runtime, installation, and model-scope contracts; [`local-ai-setup-implementation.md`](./local-ai-setup-implementation.md).

## Append Template (Copy and Append at EOF)

### Entry {next-sequence} ({timestamp})
- Why now:
- Findings / trade-offs:
- Current conclusion:
- Promotion to DECISIONS.yml:
- Evidence / references (optional):

### Entry 0002 (2026-11-01)
- Why now: Validate the README direction against the original request and the active application, runtime, installation, and testing contracts before documentation work begins.
- Findings / trade-offs:
  - The bounded scan covered the supported host, all five applications, project-local install locations, Python/MPI boundaries, the image-app ROCm library requirement, model scope, installer help text, and the post-install command summary. The relevant launch and smoke-check paths were inspected in `install.sh` alongside their linked decision records.
  - The focus on concise setup instructions and per-application operating examples follows from the user's request. Installer implementation, pins, model selection/download automation, remote-serving policy, and additional host support are outside this documentation scope.
  - The examples must not claim model inference or full UI validation; they should use the existing vLLM activation helper and preserve the ROCm library path for ComfyUI and SD.Next. The installer output remains the source for any detected ROCm path that differs from `/opt/rocm`.
- Current conclusion: PASS. A Japanese root README can explain operation without introducing new implementation constraints or duplicating the decision list. Keep the existing relevant decisions implementation-approved; no decision promotion or status change is needed.
- Promotion to DECISIONS.yml: none
- Evidence / references (optional): [`install.sh`](../install.sh) help text, project paths, application smoke checks, and `wse_report_success`; [`DECISIONS.yml`](../DECISIONS.yml); linked baseline, vLLM MPI, and image ROCm library-path records.

### Entry 0003 (2026-11-01)
- Why now: Record the outcome of creating the requested user guide and its documentation index entry.
- Findings / trade-offs:
  - The root `README.md` now provides concise installation guidance and usage examples for all five applications. Its launch paths match the installer summary; the examples retain the vLLM activation helper and the ROCm library path required by ComfyUI and SD.Next.
  - The image model directories were checked against the applications' documentation. The README does not claim that installation downloads models or verifies model inference/full UI behavior.
  - `rtk git diff --check -- README.md AGENTS.md records/local-ai-setup-readme-usage.md` passed. No executable behavior changed, so application tests were not run.
- Current conclusion: The requested guide and `AGENTS.md` index entry are complete. No new binding constraint or decision-status change was found; actual model inference and full UI operation remain outside this documentation validation.
- Promotion to DECISIONS.yml: none
- Evidence / references (optional): [`README.md`](../README.md); [`install.sh`](../install.sh); [ComfyUI documentation](https://docs.comfy.org/); [SD.Next model-loading documentation](https://vladmandic.github.io/sdnext-docs/Model-Loading/).

### Entry 0004 (2026-11-01)
- Why now: The user requested a README update describing local-model and Hugging Face model workflows for llama.cpp, Ollama, and vLLM.
- Findings / trade-offs:
  - The active application and runtime-smoke decisions remain implementation-approved. Their model-download exclusion applies to installer setup and smoke checks; the existing README already describes Ollama's runtime pull behavior. This documentation can describe app-native runtime downloads without changing installer or test behavior.
  - The pinned llama.cpp CLI distinguishes a local GGUF path (`-m`) from a Hugging Face GGUF repository (`-hf`). Ollama imports a local GGUF through a `Modelfile` and `ollama create`, and its Hugging Face workflow uses a `hf.co` GGUF repository reference. vLLM uses the same positional model argument for either a supported local Transformers-format directory or a Hugging Face model ID.
  - Keep the change limited to the README: clearly distinguish model formats and argument shapes, preserve the statement that installation does not fetch models, and do not claim model inference was validated.
- Current conclusion: Candidate direction is to document local and Hugging Face usage under each of the three application sections, reusing one explanation where argument forms are the same. Discussion-validation must confirm that the examples match the pinned applications and that the wording does not imply install-time downloads, unsupported formats, or model-inference validation.
- Promotion to DECISIONS.yml: none; the existing application scope and no-model smoke-test constraints remain unchanged.
- Evidence / references (optional): [`DECISIONS.yml`](../DECISIONS.yml); [`install.sh`](../install.sh); [`README.md`](../README.md); [llama.cpp CLI options](../local-ai-setup/llama.cpp/tools/cli/README.md); [Ollama import documentation](https://docs.ollama.com/import); [Hugging Face Ollama guide](https://huggingface.co/docs/hub/ollama); [vLLM Hugging Face integration](https://docs.vllm.ai/en/v0.32.0/design/huggingface_integration.html).

### Entry 0005 (2026-11-01)
- Why now: Validate the README direction against the requested three applications and the active installation, model-scope, and smoke-test contracts before implementation.
- Findings / trade-offs:
  - The broad scan covered the three requested application interfaces, their pinned versions, local-model formats, Hugging Face entry points, model storage/caching boundaries, and the installer/runtime smoke-check scope. Narrowing to the llama.cpp, Ollama, and vLLM README sections is justified; ComfyUI/SD.Next, installer code, pins, and model inference validation are out of scope.
  - The candidate is consistent with the active decisions: it documents application runtime model acquisition while preserving that install.sh and installer smoke checks do not download models. The examples must distinguish llama.cpp/Ollama GGUF from vLLM's supported Transformers-format model directory; vLLM uses the same positional argument for a local path or Hub ID.
  - The repository-level `DECISIONS.yml` remains the canonical decision list. This documentation adds no new binding constraint and does not duplicate decision text as a new project rule.
- Current conclusion: PASS. Update only the root README with the three local/Hugging Face workflows, clarify runtime versus install-time downloads, and retain all affected decision statuses as implementation-approved. No decision promotion is needed.
- Promotion to DECISIONS.yml: none.
- Evidence / references (optional): [`DECISIONS.yml`](../DECISIONS.yml); [Ollama v0.40.11 Modelfile reference](https://github.com/ollama/ollama/blob/v0.40.11/docs/modelfile.mdx); [Hugging Face Ollama guide](https://huggingface.co/docs/hub/ollama); [vLLM v0.32 Hugging Face integration](https://docs.vllm.ai/en/v0.32.0/design/huggingface_integration.html).

### Entry 0006 (2026-11-01)
- Why now: Record the outcome of implementing and validating the requested model-usage guidance.
- Findings / trade-offs:
  - The README now distinguishes local GGUF paths from Hugging Face GGUF repositories for llama.cpp and Ollama, and documents that vLLM accepts either a local Transformers-format model directory or a Hugging Face model ID in the same positional argument.
  - Targeted searches found all six usage forms and no trailing whitespace; the README has an even number of fenced-code markers. No model was downloaded and no inference was run because this was a documentation-only change.
  - The examples remain subject to model compatibility, access, and hardware requirements; the guide does not claim those examples were inference-tested.
- Current conclusion: The requested README scope is complete and consistent with the active installation and no-model smoke-test constraints. No newly binding constraint was discovered.
- Promotion to DECISIONS.yml: none.
- Evidence / references (optional): [`README.md`](../README.md); targeted `rg` checks for the usage examples, trailing whitespace, and fenced-code markers.
