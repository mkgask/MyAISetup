#!/usr/bin/env bash
set -Eeuo pipefail

# Serve supported local language models through OpenAI-compatible APIs.
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
INSTALL_ROOT="${SCRIPT_DIR}/local-ai-setup"
OLLAMA_PID=""

# Write a categorized message with terminal color while preserving redirected output.
wse_write_display() {
  local stream="$1"
  local ansi_color="$2"
  local message_label="$3"
  shift 3

  if [[ -t "$stream" && -z "${NO_COLOR:-}" ]]; then
    printf '\033[%sm%s\033[0m: %s\n' "$ansi_color" "$message_label" "$*" >&"$stream"
  else
    printf '%s: %s\n' "$message_label" "$*" >&"$stream"
  fi
}

# Display failures on stderr without changing their existing stream ownership.
wse_error() {
  wse_write_display 2 31 '❌️ERROR' "$*"
}

# Format non-fatal warnings for any future warning condition.
wse_warning() {
  wse_write_display 2 33 '⚠️WARNING' "$*"
}

# Display successful operations on stdout.
wse_success() {
  wse_write_display 1 32 '✅️SUCCESS' "$*"
}

# Display ordinary progress without emoji or color.
wse_info() {
  printf 'INFO: %s\n' "$*"
}

# Show supported operations and their local API endpoints.
wse_usage() {
  cat <<'USAGE'
Usage:
  ./op.sh serve <vllm|ollama> <model-id>
  ./op.sh serve vllm <model-id>
  ./op.sh serve ollama <model-id>
  ./op.sh --help

vLLM API:  http://127.0.0.1:8000/v1
Ollama API: http://127.0.0.1:11434/v1 (include the model ID in each request)
USAGE
}

# Stop the managed Ollama daemon without masking the original exit status.
wse_shutdown() {
  local exit_status="$?"
  trap - EXIT INT TERM HUP
  if [[ -n "$OLLAMA_PID" ]] && kill -0 "$OLLAMA_PID" 2>/dev/null; then
    kill -TERM "$OLLAMA_PID" 2>/dev/null || true
    wait "$OLLAMA_PID" 2>/dev/null || true
  fi
  exit "$exit_status"
}

# Start the project-local Ollama daemon, fetch the requested model, and supervise it.
wse_serve_ollama() {
  local model_id="$1"
  local ollama_executable="${INSTALL_ROOT}/ollama/bin/ollama"
  local ollama_host="127.0.0.1:11434"
  local ollama_models="${INSTALL_ROOT}/ollama/models"
  local attempt
  local ready=false

  if [[ ! -x "$ollama_executable" ]]; then
    wse_error "Ollama is not installed at $ollama_executable. Run ./install.sh first."
    return 1
  fi
  if ! command -v curl >/dev/null 2>&1 || ! command -v sleep >/dev/null 2>&1; then
    wse_error 'curl and sleep are required to supervise the Ollama API.'
    return 1
  fi
  if curl --fail --silent --show-error --connect-timeout 1 \
    "http://${ollama_host}/api/version" >/dev/null 2>&1; then
    wse_error "An Ollama API already responds at http://$ollama_host; stop it before using the project-local server."
    return 1
  fi
  mkdir -p -- "$ollama_models"
  trap wse_shutdown EXIT
  trap 'exit 130' INT
  trap 'exit 143' TERM
  trap 'exit 129' HUP

  wse_info "Starting Ollama at http://$ollama_host (models: $ollama_models)"
  OLLAMA_HOST="$ollama_host" OLLAMA_MODELS="$ollama_models" \
    "$ollama_executable" serve &
  OLLAMA_PID=$!

  for ((attempt = 0; attempt < 60; attempt += 1)); do
    if ! kill -0 "$OLLAMA_PID" 2>/dev/null; then
      wse_error 'Ollama stopped before its API became ready.'
      return 1
    fi
    if curl --fail --silent --show-error --connect-timeout 1 \
      "http://${ollama_host}/api/version" >/dev/null 2>&1; then
      ready=true
      break
    fi
    sleep 1
  done
  if [[ "$ready" != true ]]; then
    wse_error "Ollama API did not become ready at http://$ollama_host."
    return 1
  fi

  wse_info "Pulling requested Ollama model: $model_id"
  if ! OLLAMA_HOST="$ollama_host" OLLAMA_MODELS="$ollama_models" \
    "$ollama_executable" pull "$model_id"; then
    wse_error "Failed to pull requested Ollama model: $model_id."
    return 1
  fi
  wse_success "Ollama OpenAI-compatible API is ready at http://$ollama_host/v1"
  wse_info "Use model $model_id in each API request. Press Ctrl+C to stop."
  wait "$OLLAMA_PID"
}

# Activate the installed vLLM and preserve its selected MPI runtime environment.
wse_serve_vllm() {
  local model_id="$1"
  local activation_helper="${INSTALL_ROOT}/activate-vllm.sh"

  if [[ ! -r "$activation_helper" ]]; then
    wse_error "vLLM activation helper is missing: $activation_helper. Run ./install.sh first."
    return 1
  fi
  source "$activation_helper"
  if ! command -v vllm >/dev/null 2>&1; then
    wse_error 'vLLM is not installed in its project-local environment.'
    return 1
  fi

  wse_info 'Starting vLLM OpenAI-compatible API at http://127.0.0.1:8000/v1'
  exec vllm serve "$model_id" --host 127.0.0.1 --port 8000
}

if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  # Validate the command shape before any runtime or model-store changes.
  if [[ "$#" -eq 1 && ( "$1" == "--help" || "$1" == "help" ) ]]; then
    wse_usage
    exit 0
  fi
  if [[ "$#" -eq 3 && "$1" == "serve" && "$3" != "" ]]; then
    case "$2" in
      vllm)
        wse_serve_vllm "$3"
        ;;
      ollama)
        wse_serve_ollama "$3"
        ;;
      *)
        wse_error "Unsupported server: $2"
        wse_usage >&2
        exit 2
        ;;
    esac
    exit $?
  fi

  wse_error 'Expected a supported serve command and model ID.'
  wse_usage >&2
  exit 2
fi
