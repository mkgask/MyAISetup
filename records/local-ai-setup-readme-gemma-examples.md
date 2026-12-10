# Decision Record: local-ai-setup-readme-gemma-examples

## Metadata
- Created At: 2026-11-01
- Scope: Replace Qwen model examples in the user-facing README with Gemma examples.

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
- Why now: The user requested replacing the README's Qwen model examples with Gemma-family examples.
- Findings / trade-offs:
  - The root README has two Qwen examples: a llama.cpp Hugging Face GGUF repository and a vLLM Hugging Face model ID. The Ollama section uses a generic Hugging Face repository placeholder, not a Qwen example.
  - The project pins llama.cpp v0.7.0 and vLLM v0.32.0; their interfaces and model formats must remain unchanged. The pinned llama.cpp documentation itself gives `ggml-org/gemma-3-1b-it-GGUF` as a `-hf` example, and the pinned vLLM source includes Gemma 3 model support. The corresponding Hugging Face model ID is `google/gemma-3-1b-it`.
  - The previous README-usage record [`local-ai-setup-readme-usage.md`](./local-ai-setup-readme-usage.md) is already above the reviewability word-count guideline, so this focused example-preference follow-up starts a separate record.
- Current conclusion: Candidate direction is to replace only the two Qwen identifiers with the corresponding Gemma 3 1B repositories, preserving the local-vs-Hugging-Face usage instructions, formats, flags, and all other examples. Discussion-validation must confirm both identifiers fit the pinned applications and that no unrelated model or installer behavior is being changed.
- Promotion to DECISIONS.yml: none; this is a README example preference, not a new project-wide implementation constraint.
- Evidence / references (optional): [`README.md`](../README.md); [`DECISIONS.yml`](../DECISIONS.yml); [`install.sh`](../install.sh); [llama.cpp model examples](../local-ai-setup/llama.cpp/docs/models.md); [vLLM Gemma 3 model implementation](https://github.com/vllm-project/vllm/blob/v0.32.0/vllm/model_executor/models/gemma3.py); [Gemma 3 1B model card](https://huggingface.co/google/gemma-3-1b-it); prior [README usage discussion](./local-ai-setup-readme-usage.md).

## Append Template (Copy and Append at EOF)

### Entry {next-sequence} ({timestamp})
- Why now:
- Findings / trade-offs:
- Current conclusion:
- Promotion to DECISIONS.yml:
- Evidence / references (optional):

### Entry 0002 (2026-11-01)
- Why now: Validate the Gemma example choice against the README scope and the pinned model-format support before editing user-facing commands.
- Findings / trade-offs:
  - The bounded scan found exactly two Qwen examples, in the llama.cpp and vLLM sections. The exact Gemma 3 1B GGUF repository appears in the pinned llama.cpp model guide; the pinned vLLM source includes its Gemma 3 implementation. The selected Hugging Face model IDs match each application's expected format.
  - The change is limited to example identifiers. The Ollama section's generic repository placeholder, command syntax, model-download behavior, release pins, and other application examples are unchanged.
  - Gemma model access may require accepting Google's terms/authentication; the README already warns that gated Hugging Face models require authentication.
- Current conclusion: PASS. Replace both Qwen example identifiers with Gemma 3 1B equivalents. The active application and release-pin decisions remain implementation-approved; no decision needs promotion or status change.
- Promotion to DECISIONS.yml: none.
- Evidence / references (optional): [`README.md`](../README.md); [`DECISIONS.yml`](../DECISIONS.yml); [llama.cpp Gemma example](../local-ai-setup/llama.cpp/docs/models.md); [vLLM Gemma 3 source at the pinned release](https://github.com/vllm-project/vllm/blob/v0.32.0/vllm/model_executor/models/gemma3.py); [Gemma model card](https://huggingface.co/google/gemma-3-1b-it).

### Entry 0003 (2026-11-01)
- Why now: Record the outcome of replacing the README's Qwen model examples.
- Findings / trade-offs:
  - The llama.cpp example now uses `ggml-org/gemma-3-1b-it-GGUF`; the vLLM example now uses `google/gemma-3-1b-it`. The local-model instructions, command flags, and Ollama placeholder are unchanged.
  - Targeted checks found no remaining `Qwen` in the README, found both Gemma IDs, found no trailing whitespace, and confirmed an even count of fenced-code markers. Model downloads and inference were not run.
  - Gemma model access may require accepting Google's terms or Hugging Face authentication; the existing README already covers access-restricted models.
- Current conclusion: The requested example substitution is complete and aligned with the pinned model formats. No new binding constraint or decision-status change was found.
- Promotion to DECISIONS.yml: none.
- Evidence / references (optional): [`README.md`](../README.md); [`AGENTS.md`](../AGENTS.md); targeted `rg` checks.
