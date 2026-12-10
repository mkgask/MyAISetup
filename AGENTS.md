


# Restrictions

- File editing must be done via the editor API. Editing using terminal commands such as `cat >` is prohibited because it will not be recorded in the editor's change history or updated file list.
- Without pandering to users or providing answers they desire, we consistently provide calm, honest answers and work based on science, facts, and the latest information, determined by deep insight.
- The agent may inspect repository state and run read-only Git commands, but must not run `git commit` or `git push`; the user performs those operations unless explicitly requested otherwise by the user.



# Index

- Read each document only when necessary.
- Whenever you create a new document, be sure to add it here.
- Japanese versions under `.docs/ja/` are for human readers. Create or update them only when writing Japanese documentation, following [PRINCIPLES.md](.docs/PRINCIPLES.md); do not consider them during normal work, and do not list them in this index.
- You do not need to make any changes to AGENTS.md other than adding or removing documentation.

## User guide

- [README.md](README.md)


## PRINCIPLES (Documents, Developments, Condig, Tests)

[PRINCIPLES.md](.docs/PRINCIPLES.md)

## All DECISIONS for this repository

[DECISIONS.yml](DECISIONS.yml)

## records history for this repository

[records/](records/)
- [local-ai-setup-baseline.md](records/local-ai-setup-baseline.md)
- [local-ai-setup-implementation.md](records/local-ai-setup-implementation.md)
- [local-ai-setup-maintenance-strategy.md](records/local-ai-setup-maintenance-strategy.md)
- [local-ai-setup-update-check-output.md](records/local-ai-setup-update-check-output.md)
- [local-ai-setup-installed-version-reporting.md](records/local-ai-setup-installed-version-reporting.md)
- [local-ai-setup-installed-label-source.md](records/local-ai-setup-installed-label-source.md)
- [local-ai-setup-install-idempotency.md](records/local-ai-setup-install-idempotency.md)
- [local-ai-setup-ubuntu-2604-support.md](records/local-ai-setup-ubuntu-2604-support.md)
- [local-ai-setup-ubuntu-2604-rocm-signing-key.md](records/local-ai-setup-ubuntu-2604-rocm-signing-key.md)
- [local-ai-setup-ollama-archive-layout.md](records/local-ai-setup-ollama-archive-layout.md)
- [local-ai-setup-python-vllm-selection.md](records/local-ai-setup-python-vllm-selection.md)
- [local-ai-setup-vllm-mpi-runtime.md](records/local-ai-setup-vllm-mpi-runtime.md)
- [local-ai-setup-image-rocm-library-path.md](records/local-ai-setup-image-rocm-library-path.md)
- [local-ai-setup-sdnext-launch-env-preservation.md](records/local-ai-setup-sdnext-launch-env-preservation.md)
- [local-ai-setup-readme-usage.md](records/local-ai-setup-readme-usage.md)
- [local-ai-setup-readme-gemma-examples.md](records/local-ai-setup-readme-gemma-examples.md)
- [local-ai-setup-vllm-model-format.md](records/local-ai-setup-vllm-model-format.md)
- [local-ai-setup-comfyui-empty-state-validation.md](records/local-ai-setup-comfyui-empty-state-validation.md)
- [local-ai-setup-op-cli.md](records/local-ai-setup-op-cli.md)



<!-- BEGIN MYDEVSETUP DEV TOOLS -->
## Installed development tools
- `python`: `python3`
- `ruby`: `ruby`
- `node`: `node`
- `ripgrep`: `rg` - Fast Rust line-oriented recursive regex search; respects .gitignore and skips hidden/binary files by default. Use rg -uuu to disable filtering.
- `rtk`: `rtk` - High-performance output-filtering/compression proxy for LLM context. Use rtk --help; useful subcommands include ls, tree, read, git, psql, pnpm, json, env, find, diff, log, grep, and npx.
- `codegraph`: `codegraph` - Maps code to tests, breakage, affected flows, and business-logic risk.
- `uv`: `uv`
- `serena`: `serena`
- `ShellCheck`: `.dev/bin/shellcheck` - Use it to lint shell scripts when relevant.
<!-- END MYDEVSETUP DEV TOOLS -->
