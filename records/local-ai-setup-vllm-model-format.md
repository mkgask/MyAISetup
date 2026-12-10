# Decision Record: local-ai-setup-vllm-model-format

## Metadata
- Created At: 2026-11-01
- Scope: Correct the vLLM model-format example after a GGUF repository failed with the default loader.

## Notes
- This file is append-only discussion history.
- Do not add mutable tracking fields here (status, remaining work, open action items).
- Do not keep open-question backlogs here. If clarification is needed, ask in chat and append the resolved facts.
- If a fact becomes a binding implementation constraint, promote it to DECISIONS.yml.
- Keep each entry as short as the discussion allows.
- Evidence and detailed promotion metadata are optional; omit them when the entry stays clear without them.

## Entry List

### Entry 0001 (2026-11-01)
- Why now: The user reported that the README's vLLM command fails; the command used `unsloth/gemma-3-1b-it-GGUF`.
- Findings / trade-offs:
  - The active application, pinned vLLM runtime, and no-model installer-smoke decisions are implementation-approved. The existing README usage and Gemma-example records are the relevant documentation history.
  - The supplied vLLM 0.32.0 log resolves `Gemma3ForCausalLM` and uses `load_format=auto`, then fails in the default loader with `Cannot find any model weights`. The Hugging Face unauthenticated warning is not the immediate cause: configuration and repository metadata were fetched before weight loading failed.
  - The README says vLLM uses a Transformers-format model directory or Hugging Face model ID, but its Gemma example points to a `-GGUF` repository. The pinned vLLM release includes Gemma 3 model support; `google/gemma-3-1b-it` is the matching Transformers-format model ID and may require accepting Google's terms and Hugging Face authentication.
  - Focus on correcting the vLLM README example and making its expected format explicit. Do not change llama.cpp/Ollama GGUF guidance, installer behavior, application pins, or the model-download exclusion for installation and smoke checks. Do not attempt model download or GPU inference in this documentation correction.
- Current conclusion: Candidate direction is to replace the vLLM example with `google/gemma-3-1b-it` and clarify that the shown `vllm serve` path expects Transformers-format weights, unlike the GGUF examples for llama.cpp and Ollama. Discussion-validation must confirm the fix matches the supplied failure, the pinned vLLM model support, and existing application/model-scope decisions; no new binding constraint is currently proposed.
- Promotion to DECISIONS.yml: none proposed.
- Evidence / references (optional): [`README.md`](../README.md); [`DECISIONS.yml`](../DECISIONS.yml); [`local-ai-setup-readme-usage.md`](./local-ai-setup-readme-usage.md); [`local-ai-setup-readme-gemma-examples.md`](./local-ai-setup-readme-gemma-examples.md); [vLLM v0.32.0 Gemma 3 implementation](https://github.com/vllm-project/vllm/blob/v0.32.0/vllm/model_executor/models/gemma3.py); [Gemma 3 1B model card](https://huggingface.co/google/gemma-3-1b-it).

### Entry 0002 (2026-11-01)
- Why now: Validate the proposed correction against the pinned vLLM release and active project contracts before promotion.
- Findings / trade-offs:
  - The bounded scan covered the supplied failure log, the README's three model workflows, the prior README/Gemma records, active application/runtime/testing decisions, the installer configuration, and the pinned vLLM loader. Narrowing to the vLLM example is justified because the failing command is identical to that example and the other applications use different model interfaces.
  - The vLLM v0.32.0 GGUF guide says GGUF is experimental and requires the separate `vllm-gguf-plugin`; its Hub example also uses a `repo_id:quant_type` reference and a base-model tokenizer. This project's installer does not add that plugin. The reported plain GGUF repository ID with `load_format=auto` therefore does not match the documented default Transformers-model path.
  - The candidate `google/gemma-3-1b-it` is the Transformers-format Gemma model supported by the pinned vLLM release. Its gated access may require accepting Google's terms and authenticating with Hugging Face. The change remains documentation-only and does not alter installer downloads, pins, smoke checks, or llama.cpp/Ollama GGUF guidance.
- Current conclusion: PASS. Correct the vLLM example to use `google/gemma-3-1b-it`, clarify that the documented default path expects Transformers-format weights, and note that GGUF requires a separately installed experimental plugin not included here. Existing decision statuses remain implementation-approved; no new binding rule or decision promotion is needed.
- Promotion to DECISIONS.yml: none.
- Evidence / references (optional): [vLLM v0.32.0 GGUF guide](https://docs.vllm.ai/en/v0.32.0/features/quantization/gguf/); [vLLM v0.32.0 Gemma 3 implementation](https://github.com/vllm-project/vllm/blob/v0.32.0/vllm/model_executor/models/gemma3.py); [`install.sh`](../install.sh); the supplied error log showing `load_format=auto` and `Cannot find any model weights`.

### Entry 0003 (2026-11-01)
- Why now: Record the implementation and closeout validation for the corrected vLLM guidance.
- Findings / trade-offs:
  - The README now uses `google/gemma-3-1b-it` for vLLM and explains that the documented path uses Transformers-format weights; it notes that experimental GGUF loading needs the separate plugin not installed by this setup. llama.cpp and Ollama GGUF examples are unchanged.
  - Targeted checks found both vLLM command forms and the new model ID, found the old GGUF ID only in the Ollama example, found no trailing whitespace, and confirmed an even number of Markdown code fences. No model download or GPU inference was run; this documentation-only correction does not verify live access to gated Gemma weights.
  - The new record is indexed in `AGENTS.md`. Active application, runtime, and no-model smoke-test decisions remain implementation-approved; no new binding constraint was discovered.
- Current conclusion: The README correction is complete and consistent with the pinned vLLM guidance. The user can retry with the Transformers-format model after accepting any Hugging Face access terms and authenticating. Live model loading remains environment-specific and unverified.
- Promotion to DECISIONS.yml: none; affected decision statuses remain unchanged.
- Evidence / references (optional): [`README.md`](../README.md); [`AGENTS.md`](../AGENTS.md); targeted searches for vLLM commands, the replacement model ID, trailing whitespace, and Markdown code fences; [vLLM v0.32.0 GGUF guide](https://docs.vllm.ai/en/v0.32.0/features/quantization/gguf/).
