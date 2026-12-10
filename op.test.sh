#!/usr/bin/env bash
set -Eeuo pipefail

# Exercise the operations launcher with isolated application and HTTP command stubs.
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
OP_SCRIPT="${SCRIPT_DIR}/op.sh"

# Fail the test with a concise reason.
wse_fail() {
  printf 'FAIL: %s\n' "$*" >&2
  exit 1
}

# Report a completed behavior check.
wse_pass() {
  printf 'PASS: %s\n' "$*"
}

# Remove the temporary project and mock commands after each test run.
TEST_ROOT="$(mktemp -d)"
trap 'rm -rf -- "$TEST_ROOT"' EXIT
PROJECT_ROOT="${TEST_ROOT}/project"
MOCK_BIN="${TEST_ROOT}/mock-bin"
mkdir -p -- "${PROJECT_ROOT}/local-ai-setup/vllm/venv/bin" \
  "${PROJECT_ROOT}/local-ai-setup/ollama/bin" "$MOCK_BIN"
cp -- "$OP_SCRIPT" "${PROJECT_ROOT}/op.sh"

if help_output="$("${PROJECT_ROOT}/op.sh" --help 2>&1)"; then
  :
else
  wse_fail "--help should succeed"
fi
[[ "$help_output" == *"serve <vllm|ollama> <model-id>"* ]] \
  || wse_fail "--help should show the serve command"
if invalid_output="$("${PROJECT_ROOT}/op.sh" serve 2>&1)"; then
  wse_fail "missing model arguments should fail"
fi
[[ "$invalid_output" == *"Usage:"* ]] || wse_fail "invalid arguments should show usage"
[[ "$invalid_output" == *"❌️ERROR:"* ]] || wse_fail "errors should include the requested label"
[[ "$invalid_output" != *$'\033'* ]] || wse_fail "redirected errors should not contain ANSI colors"
if unsupported_output="$("${PROJECT_ROOT}/op.sh" serve other example/model 2>&1)"; then
  wse_fail "unsupported servers should fail"
fi
[[ "$unsupported_output" == *"Unsupported server"* ]] \
  || wse_fail "unsupported servers should report the problem"
tty_error_output="$(script -q -e -c "\"${PROJECT_ROOT}/op.sh\" serve other example/model" /dev/null 2>&1 || true)"
[[ "$tty_error_output" == *$'\033[31m❌️ERROR\033[0m:'* ]] \
  || wse_fail "terminal errors should be red"
display_command='source "$1"; wse_error failure; wse_warning notice; wse_success ready; wse_info working'
bash -c "$display_command" -- "$OP_SCRIPT" \
  > "${TEST_ROOT}/display-stdout" 2> "${TEST_ROOT}/display-stderr"
[[ "$(<"${TEST_ROOT}/display-stdout")" == $'✅️SUCCESS: ready\nINFO: working' ]] \
  || wse_fail "success and info should use plain labels on stdout"
[[ "$(<"${TEST_ROOT}/display-stderr")" == $'❌️ERROR: failure\n⚠️WARNING: notice' ]] \
  || wse_fail "error and warning should use plain labels on stderr"
if grep -Fq $'\033' "${TEST_ROOT}/display-stdout" "${TEST_ROOT}/display-stderr"; then
  wse_fail "redirected display output should not contain ANSI colors"
fi
tty_display_output="$(script -q -e -c "bash -c 'source \"${OP_SCRIPT}\"; wse_error failure; wse_warning notice; wse_success ready; wse_info working'" /dev/null 2>&1)"
[[ "$tty_display_output" == *$'\033[31m❌️ERROR\033[0m: failure'* \
  && "$tty_display_output" == *$'\033[33m⚠️WARNING\033[0m: notice'* \
  && "$tty_display_output" == *$'\033[32m✅️SUCCESS\033[0m: ready'* ]] \
  || wse_fail "terminal display categories should use red, yellow, and green"
[[ "$tty_display_output" == *$'INFO: working\r'* ]] \
  || wse_fail "terminal info should have no emoji or color"
no_color_output="$(script -q -e -c "NO_COLOR=1 bash -c 'source \"${OP_SCRIPT}\"; wse_error failure; wse_warning notice; wse_success ready'" /dev/null 2>&1)"
[[ "$no_color_output" != *$'\033'* ]] || wse_fail "NO_COLOR should suppress terminal colors"
wse_pass "message labels, streams, terminal colors, and NO_COLOR are handled"
wse_pass "help and invalid arguments are handled"

printf '%s\n' \
  '#!/usr/bin/env bash' \
  'source "${BASH_SOURCE[0]%/*}/vllm/venv/bin/activate"' \
  > "${PROJECT_ROOT}/local-ai-setup/activate-vllm.sh"
printf '%s\n' \
  '#!/usr/bin/env bash' \
  'export VLLM_TEST_ACTIVATED=1' \
  'export PATH="${BASH_SOURCE[0]%/*}:$PATH"' \
  > "${PROJECT_ROOT}/local-ai-setup/vllm/venv/bin/activate"
printf '%s\n' \
  '#!/usr/bin/env bash' \
  'printf "%s\n" "$@" > "$OP_TEST_VLLM_ARGS"' \
  'printf "%s\n" "${VLLM_TEST_ACTIVATED:-}" > "$OP_TEST_VLLM_ENV"' \
  > "${PROJECT_ROOT}/local-ai-setup/vllm/venv/bin/vllm"
chmod +x -- "${PROJECT_ROOT}/local-ai-setup/vllm/venv/bin/vllm"
export OP_TEST_VLLM_ARGS="${TEST_ROOT}/vllm-args" OP_TEST_VLLM_ENV="${TEST_ROOT}/vllm-env"
vllm_output="$(
  cd -- "$TEST_ROOT"
  "${PROJECT_ROOT}/op.sh" serve vllm example/model
)"
[[ "$vllm_output" == "INFO: Starting vLLM OpenAI-compatible API at http://127.0.0.1:8000/v1" ]] \
  || wse_fail "vLLM startup should be plain INFO output"
[[ "$(<"$OP_TEST_VLLM_ARGS")" == $'serve\nexample/model\n--host\n127.0.0.1\n--port\n8000' ]] \
  || wse_fail "vLLM should receive the model and loopback API options"
[[ "$(<"$OP_TEST_VLLM_ENV")" == "1" ]] \
  || wse_fail "vLLM should run through the activation helper"
wse_pass "vLLM uses its activation helper and loopback API"

export OP_TEST_SERVER_PID_FILE="${TEST_ROOT}/ollama-pid"
export OP_TEST_SERVER_ENV_FILE="${TEST_ROOT}/ollama-env"
export OP_TEST_PULL_LOG="${TEST_ROOT}/ollama-pull"
export OP_TEST_STOPPED="${TEST_ROOT}/ollama-stopped"
export OP_TEST_PULL_FAIL=false OP_TEST_CURL_FAIL=false OP_TEST_PREEXISTING_SERVER=false
printf '%s\n' \
  '#!/usr/bin/env bash' \
  'case "${1:-}" in' \
  '  serve)' \
  '    printf "%s\n" "$$" > "$OP_TEST_SERVER_PID_FILE"' \
  '    printf "%s\n" "$OLLAMA_HOST" "$OLLAMA_MODELS" > "$OP_TEST_SERVER_ENV_FILE"' \
  '    trap '\''printf stopped > "$OP_TEST_STOPPED"; exit 0'\'' TERM INT' \
  '    while :; do /usr/bin/sleep 0.1; done' \
  '    ;;' \
  '  pull)' \
  '    printf "%s\n" "$2" >> "$OP_TEST_PULL_LOG"' \
  '    [[ "$OP_TEST_PULL_FAIL" == false ]] || exit 8' \
  '    ;;' \
  '  *) exit 9 ;;' \
  'esac' \
  > "${PROJECT_ROOT}/local-ai-setup/ollama/bin/ollama"
chmod +x -- "${PROJECT_ROOT}/local-ai-setup/ollama/bin/ollama"
printf '%s\n' \
  '#!/usr/bin/env bash' \
  'if [[ "$OP_TEST_PREEXISTING_SERVER" == true ]]; then printf '\''{"version":"0.40.11"}\n'\''; exit 0; fi' \
  '[[ "$OP_TEST_CURL_FAIL" == false ]] || exit 22' \
  '[[ -e "$OP_TEST_SERVER_PID_FILE" ]] || exit 23' \
  'kill -0 "$(<"$OP_TEST_SERVER_PID_FILE")" 2>/dev/null || exit 24' \
  'printf '\''{"version":"0.40.11"}\n'\''' \
  > "${MOCK_BIN}/curl"
chmod +x -- "${MOCK_BIN}/curl"
printf '%s\n' \
  '#!/usr/bin/env bash' \
  'exit 0' \
  > "${MOCK_BIN}/sleep"
chmod +x -- "${MOCK_BIN}/sleep"
export PATH="${MOCK_BIN}:${PATH}"

"${PROJECT_ROOT}/op.sh" serve ollama example:model > "${TEST_ROOT}/ollama-output" 2>&1 &
OP_PID=$!
for ((attempt = 0; attempt < 50; attempt += 1)); do
  [[ -s "$OP_TEST_PULL_LOG" ]] && break
  /usr/bin/sleep 0.1
 done
[[ -s "$OP_TEST_PULL_LOG" ]] || wse_fail "Ollama should pull the requested model after startup"
[[ "$(<"$OP_TEST_PULL_LOG")" == "example:model" ]] \
  || wse_fail "Ollama should pull only the requested model"
[[ "$(<"$OP_TEST_SERVER_ENV_FILE")" == $'127.0.0.1:11434\n'"${PROJECT_ROOT}/local-ai-setup/ollama/models" ]] \
  || wse_fail "Ollama should use loopback and project-local model storage"
grep -Fqx "INFO: Starting Ollama at http://127.0.0.1:11434 (models: ${PROJECT_ROOT}/local-ai-setup/ollama/models)" \
  "${TEST_ROOT}/ollama-output" || wse_fail "Ollama startup should be plain INFO output"
grep -Fqx "INFO: Pulling requested Ollama model: example:model" \
  "${TEST_ROOT}/ollama-output" || wse_fail "Ollama model pull should be plain INFO output"
grep -Fqx '✅️SUCCESS: Ollama OpenAI-compatible API is ready at http://127.0.0.1:11434/v1' \
  "${TEST_ROOT}/ollama-output" || wse_fail "Ollama readiness should be SUCCESS output"
kill -TERM "$OP_PID"
wait "$OP_PID" || true
[[ -e "$OP_TEST_STOPPED" ]] || wse_fail "Ollama daemon should stop when the launcher is interrupted"
wse_pass "Ollama starts locally, pulls the selected model, and cleans up on interruption"

rm -f -- "$OP_TEST_PULL_LOG" "$OP_TEST_STOPPED" "$OP_TEST_SERVER_PID_FILE"
export OP_TEST_PULL_FAIL=true
if "${PROJECT_ROOT}/op.sh" serve ollama example:broken > "${TEST_ROOT}/ollama-failure-output" 2>&1; then
  wse_fail "Ollama pull failures should fail the launcher"
fi
[[ -e "$OP_TEST_STOPPED" ]] || wse_fail "Ollama daemon should stop after a pull failure"
grep -Fq '❌️ERROR:' "${TEST_ROOT}/ollama-failure-output" \
  || wse_fail "Ollama pull failures should use the ERROR label"
wse_pass "Ollama pull failures stop the supervised daemon"

rm -f -- "$OP_TEST_STOPPED" "$OP_TEST_SERVER_PID_FILE"
export OP_TEST_PULL_FAIL=false OP_TEST_CURL_FAIL=true
if "${PROJECT_ROOT}/op.sh" serve ollama example:unready > "${TEST_ROOT}/ollama-readiness-output" 2>&1; then
  wse_fail "Ollama readiness failures should fail the launcher"
fi
[[ -e "$OP_TEST_STOPPED" ]] || wse_fail "Ollama daemon should stop after a readiness failure"
wse_pass "Ollama readiness failures stop the supervised daemon"

rm -f -- "$OP_TEST_STOPPED" "$OP_TEST_SERVER_PID_FILE" "$OP_TEST_PULL_LOG"
export OP_TEST_CURL_FAIL=false OP_TEST_PREEXISTING_SERVER=true
if "${PROJECT_ROOT}/op.sh" serve ollama example:existing > "${TEST_ROOT}/ollama-existing-output" 2>&1; then
  wse_fail "an existing Ollama API should not be reused"
fi
[[ ! -e "$OP_TEST_SERVER_PID_FILE" && ! -e "$OP_TEST_PULL_LOG" ]] \
  || wse_fail "an existing Ollama API should not be sent a pull request"
grep -Fq '❌️ERROR:' "${TEST_ROOT}/ollama-existing-output" \
  || wse_fail "existing Ollama API failures should use the ERROR label"
wse_pass "an existing Ollama API is rejected without pulling models"
