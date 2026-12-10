#!/usr/bin/env bash
set -Eeuo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
INSTALL_SCRIPT="${SCRIPT_DIR}/install.sh"

wse_fail() {
  printf 'FAIL: %s\n' "$*" >&2
  exit 1
}

wse_pass() {
  printf 'PASS: %s\n' "$*"
}

[[ -x "${INSTALL_SCRIPT}" ]] || wse_fail "install.sh must be executable"

if help_output="$("${INSTALL_SCRIPT}" --help 2>&1)"; then
  :
else
  wse_fail "--help should exit successfully"
fi

[[ "${help_output}" == *"Usage:"* ]] || wse_fail "--help should display usage"
[[ "${help_output}" == *"--help"* ]] || wse_fail "usage should list --help"
[[ "${help_output}" == *"--check-updates"* ]] || wse_fail "usage should list --check-updates"
[[ "${help_output}" == *"Ubuntu 26.04 LTS"* ]] || wse_fail "usage should identify the supported Ubuntu release"
[[ "${help_output}" == *"WSE_LOG_ROTATION=false"* ]] || wse_fail "usage should document log retention control"
[[ "${help_output}" == *"Existing components are preserved regardless of version"* ]] \
  || wse_fail "usage should explain version-independent reuse"
wse_pass "--help displays usage"

if streamed_help_output="$(bash -s -- --help < "${INSTALL_SCRIPT}" 2>&1)"; then
  :
else
  wse_fail "streamed --help should exit successfully"
fi

[[ "${streamed_help_output}" == *"Usage:"* ]] || wse_fail "streamed --help should display usage"
wse_pass "streamed --help displays usage"

if invalid_output="$("${INSTALL_SCRIPT}" --unknown 2>&1)"; then
  wse_fail "unsupported arguments should fail"
fi

[[ "${invalid_output}" == *"Error:"* ]] || wse_fail "unsupported arguments should report an error"
[[ "${invalid_output}" == *"Usage:"* ]] || wse_fail "unsupported arguments should display usage"
wse_pass "unsupported arguments fail with usage"

if extra_output="$("${INSTALL_SCRIPT}" --help extra 2>&1)"; then
  wse_fail "extra arguments should fail"
fi

[[ "${extra_output}" == *"Error:"* ]] || wse_fail "extra arguments should report an error"
wse_pass "extra arguments fail"

# shellcheck source=./install.sh
source "${INSTALL_SCRIPT}"

[[ "${WSE_ROCM_VERSION}" == "10.1.0" ]] || wse_fail "host ROCm version should stay pinned"
[[ "${WSE_PYTHON_VERSION}" == "3.12.16" ]] || wse_fail "Python version should stay pinned"
wse_pass "host ROCm and Python versions are pinned"

[[ "${WSE_ROCM_PACKAGE_VERSION}" == "10.1.0-3" ]] \
  || wse_fail "host ROCm package release should stay pinned"
[[ "${WSE_ROCM_KEY_FINGERPRINT}" == "D0F004A0025A1145C7807FCD0701EAC4D5E02107" \
  && "${WSE_ROCM_KEY_URL}" == "https://keyserver.ubuntu.com/pks/lookup?op=get&search=0xD0F004A0025A1145C7807FCD0701EAC4D5E02107" ]] \
  || wse_fail "ROCm key retrieval should pin and query the approved primary fingerprint"
[[ "${WSE_ROCM_LEGACY_KEY_FINGERPRINT}" == "CA8BB4727A47B4D09B4EE8969386B48A1A693C5C" ]] \
  || wse_fail "ROCm key migration should recognize only the known legacy fingerprint"
[[ "${WSE_LLAMA_CPP_VERSION}" == "v0.7.0" \
  && "${WSE_LLAMA_CPP_COMMIT}" == "620d2225cc436ab0b001e3200e590e3b286ef9ab" ]] \
  || wse_fail "llama.cpp should stay pinned"
[[ "${WSE_OLLAMA_VERSION}" == "0.40.11" \
  && "${WSE_OLLAMA_BASE_ARCHIVE_NAME}" == "ollama-linux-amd64.tar.zst" \
  && "${WSE_OLLAMA_BASE_ARCHIVE_URL}" == "https://github.com/ollama/ollama/releases/download/v0.40.11/ollama-linux-amd64.tar.zst" \
  && "${WSE_OLLAMA_BASE_SHA256}" == "7bedab90dd122661be78798e9f0edf37fccf0cccf2699d2c58ea1a3afdc04b6d" \
  && "${WSE_OLLAMA_ROCM_ARCHIVE_NAME}" == "ollama-linux-amd64-rocm.tar.zst" \
  && "${WSE_OLLAMA_ROCM_ARCHIVE_URL}" == "https://github.com/ollama/ollama/releases/download/v0.40.11/ollama-linux-amd64-rocm.tar.zst" \
  && "${WSE_OLLAMA_ROCM_SHA256}" == "0e45493c905b781108cdce1986dfcdb629b29c829f326ded12fc4abde1299d8e" ]] \
  || wse_fail "Ollama base and ROCm archives should stay pinned and checksum-verified"
[[ "${WSE_VLLM_VERSION}" == "0.32.0+rocm723" \
  && "${WSE_VLLM_COMMIT}" == "5df63a7203cdb9328d824a27b682e77c7b9928be" ]] \
  || wse_fail "vLLM should stay pinned"
[[ "${WSE_VLLM_OPENMPI_VERSION}" == "4.1.8" \
  && "${WSE_VLLM_OPENMPI_ARCHIVE_NAME}" == "openmpi-4.1.8.tar.bz2" \
  && "${WSE_VLLM_OPENMPI_SHA256}" == "466f68e3132a1dc02710cc2011fafced8336d98359fa2dae4dddcfd5719f12a9" \
  && "${WSE_VLLM_OPENMPI_ARCHIVE_URL}" == "https://download.open-mpi.org/release/open-mpi/v4.1/openmpi-4.1.8.tar.bz2" ]] \
  || wse_fail "vLLM Open MPI source archive should stay pinned and checksum-verified"
[[ "${WSE_COMFYUI_VERSION}" == "v0.43.0" \
  && "${WSE_COMFYUI_COMMIT}" == "426f5eea52a7ece1dd599fff4cb6cd1f352ddd24" ]] \
  || wse_fail "ComfyUI should stay pinned"
[[ "${WSE_SDNEXT_COMMIT}" == "936d0d84b8f72c4467f5b100b3f0970643c0d78d" ]] \
  || wse_fail "SD.Next should stay pinned"
wse_pass "all application release pins and both Ollama archives are checksum-pinned"
wse_pass "vLLM Open MPI source archive is checksum-pinned"

[[ "${WSE_IMAGE_TORCH_VERSION}" == "2.9.1+rocm7.2.1.lw.gitff65f5bc" \
  && "${WSE_IMAGE_TORCHVISION_VERSION}" == "0.24.0+rocm7.2.1.gitb919bd0c" \
  && "${WSE_IMAGE_TRITON_VERSION}" == "3.5.1+rocm7.2.1.gita272dfa8" \
  && "${WSE_IMAGE_TORCHAUDIO_VERSION}" == "2.9.0+rocm7.2.1.gite3c6ee2b" \
  && "${WSE_IMAGE_ROCM_RELEASE}" == "7.2.1" ]] \
  || wse_fail "image-generation PyTorch wheels should stay pinned"
wse_pass "image-generation PyTorch wheels are pinned"

random_log_id="$(wse_random_log_id)"
[[ "${random_log_id}" =~ ^[a-z0-9]{5}$ ]] || wse_fail "log identifiers should be five lowercase alphanumeric characters"
wse_pass "log identifiers use the required format"

test_log_root="$(mktemp -d)"
WSE_LOG_DIR="${test_log_root}/logs"
WSE_LOG_ROTATION=true
wse_initialize_logs || wse_fail "system and operation logs should initialize"
system_output="$(wse_log "✅️INFO" "test" "system diagnostic")"
operation_output="$(wse_log_user "✅️INFO" "test" "operation result")"
[[ "${WSE_SYSTEM_LOG_FILE##*/}" =~ ^sys-[0-9]{8}-[a-z0-9]{5}\.log$ ]] \
  || wse_fail "system log file names should follow the required format"
[[ "${WSE_OPERATION_LOG_FILE##*/}" =~ ^op-[0-9]{8}-[a-z0-9]{5}\.log$ ]] \
  || wse_fail "operation log file names should follow the required format"
[[ "${system_output}" == *"[✅️INFO] [test] system diagnostic"* ]] \
  && grep -Fq "system diagnostic" "${WSE_SYSTEM_LOG_FILE}" \
  || wse_fail "system log records should reach the console and system file"
[[ "${operation_output}" == *"[✅️INFO] [test] operation result"* ]] \
  && grep -Fq "operation result" "${WSE_OPERATION_LOG_FILE}" \
  || wse_fail "operation log records should reach the console and operation file"
if grep -Fq "operation result" "${WSE_SYSTEM_LOG_FILE}" \
  || grep -Fq "system diagnostic" "${WSE_OPERATION_LOG_FILE}"; then
  wse_fail "system and operation logs should remain separated"
fi
wse_pass "system and operation logs use separate files and the required format"
rm -f -- "${WSE_SYSTEM_LOG_FILE}" "${WSE_OPERATION_LOG_FILE}"
rmdir -- "${WSE_LOG_DIR}" "${test_log_root}"
WSE_LOG_DIR=""
WSE_SYSTEM_LOG_FILE=""
WSE_OPERATION_LOG_FILE=""

sleep 60 &
smoke_test_pid=$!
WSE_BACKGROUND_PIDS=("${smoke_test_pid}")
wse_stop_background_process "${smoke_test_pid}" || wse_fail "smoke-test processes should stop cleanly"
[[ "${#WSE_BACKGROUND_PIDS[@]}" -eq 0 ]] || wse_fail "stopped smoke-test PIDs should be removed"
wse_pass "smoke-test process cleanup is bounded and tracked"

success_output="$(
  WSE_ROCM_PREFIX="/opt/rocm" \
  WSE_INSTALL_ROOT="/tmp/wse-test-root/local-ai-setup" \
    WSE_BUILD_DIR="/tmp/wse-test-root/local-ai-setup/build" \
    WSE_OLLAMA_DIR="/tmp/wse-test-root/local-ai-setup/ollama" \
    WSE_VLLM_DIR="/tmp/wse-test-root/local-ai-setup/vllm" \
    WSE_COMFYUI_DIR="/tmp/wse-test-root/local-ai-setup/comfyui" \
    WSE_SDNEXT_DIR="/tmp/wse-test-root/local-ai-setup/sdnext" \
    wse_report_success
)"
[[ "${success_output}" == *"OLLAMA_MODELS=/tmp/wse-test-root/local-ai-setup/ollama/models /tmp/wse-test-root/local-ai-setup/ollama/bin/ollama serve"* ]] \
  || wse_fail "Ollama launch guidance should keep models under the project-local install root"
[[ "${success_output}" == *"source /tmp/wse-test-root/local-ai-setup/activate-vllm.sh, then run vllm serve"* ]] \
  || wse_fail "vLLM launch guidance should use the MPI-aware activation helper"
[[ "${success_output}" == *'LD_LIBRARY_PATH=/opt/rocm/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH} /tmp/wse-test-root/local-ai-setup/comfyui/venv/bin/python /tmp/wse-test-root/local-ai-setup/comfyui/main.py'* ]] \
  || wse_fail "ComfyUI launch guidance should include the active ROCm library path"
[[ "${success_output}" == *'cd /tmp/wse-test-root/local-ai-setup/sdnext && DISABLE_VENV_LIBS=1 LD_LIBRARY_PATH=/opt/rocm/lib:$(realpath ./venv/lib)${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH} ./webui.sh'* ]] \
  || wse_fail "SD.Next launch guidance should preserve ROCm and venv library paths"
wse_pass "launch guidance keeps app data local and includes each runtime environment"

image_rocm_smoke_test_root="$(mktemp -d)"
if ! (
  trap 'rm -rf -- "$image_rocm_smoke_test_root"' EXIT
  WSE_ROCM_PREFIX="${image_rocm_smoke_test_root}/rocm"
  WSE_CACHE_DIR="${image_rocm_smoke_test_root}/cache"
  WSE_COMFYUI_DIR="${image_rocm_smoke_test_root}/comfyui"
  WSE_SDNEXT_DIR="${image_rocm_smoke_test_root}/sdnext"
  WSE_TEMP_DIRS=()
  WSE_NEW_TEMP_PATH=""
  WSE_TEST_ROCM_PREFIX="$WSE_ROCM_PREFIX"
  WSE_TEST_PYTHON="${image_rocm_smoke_test_root}/python"
  WSE_TEST_EXPECTED_SDNEXT_PYTHON="${WSE_SDNEXT_DIR}/venv/bin/python"
  WSE_TEST_EXPECTED_SDNEXT_LIB="${WSE_SDNEXT_DIR}/venv/lib"
  WSE_TEST_PYTHON_LOG="${image_rocm_smoke_test_root}/python.log"
  WSE_TEST_LAUNCH_LOG="${image_rocm_smoke_test_root}/launcher.log"
  WSE_TEST_EMPTY_HELP_OUTPUT=false
  export WSE_TEST_ROCM_PREFIX WSE_TEST_PYTHON WSE_TEST_EXPECTED_SDNEXT_PYTHON
  export WSE_TEST_EXPECTED_SDNEXT_LIB
  export WSE_TEST_PYTHON_LOG WSE_TEST_LAUNCH_LOG
  export WSE_TEST_EMPTY_HELP_OUTPUT
  mkdir -p -- "${WSE_ROCM_PREFIX}/bin" "${WSE_ROCM_PREFIX}/lib" "$WSE_CACHE_DIR" \
    "$WSE_COMFYUI_DIR" "$WSE_SDNEXT_DIR/venv/bin" "$WSE_SDNEXT_DIR/venv/lib"
  printf '%s\n' \
    '#!/usr/bin/env bash' \
    'if [[ "${3:-}" == "vLLM" ]]; then' \
    '  [[ "${LD_LIBRARY_PATH:-}" == "/usr/lib" ]] || exit 44' \
    'else' \
    '  [[ "${LD_LIBRARY_PATH:-}" == "${WSE_TEST_ROCM_PREFIX}/lib:/usr/lib" ]] || exit 41' \
    '  [[ "${HIP_PATH:-}" == "$WSE_TEST_ROCM_PREFIX" && "${ROCM_PATH:-}" == "$WSE_TEST_ROCM_PREFIX" ]] || exit 42' \
    '  [[ "${PATH:-}" == "${WSE_TEST_ROCM_PREFIX}/bin"* ]] || exit 43' \
    'fi' \
    'if [[ "${1:-}" == "main.py" && "${2:-}" == "--help" && "${WSE_TEST_EMPTY_HELP_OUTPUT:-false}" != "true" ]]; then' \
    '  printf "usage: main.py [options]\n"' \
    'fi' \
    'printf "%s\n" "${1:-} ${3:-} ${LD_LIBRARY_PATH}" >> "$WSE_TEST_PYTHON_LOG"' \
    > "$WSE_TEST_PYTHON"
  chmod +x -- "$WSE_TEST_PYTHON"
  printf '%s\n' \
    '#!/usr/bin/env bash' \
    '[[ "${DISABLE_VENV_LIBS:-}" == "1" ]] || exit 51' \
    '[[ "${LD_LIBRARY_PATH:-}" == "${WSE_TEST_ROCM_PREFIX}/lib:${WSE_TEST_EXPECTED_SDNEXT_LIB}:/usr/lib" ]] || exit 52' \
    '[[ "${HIP_PATH:-}" == "$WSE_TEST_ROCM_PREFIX" && "${ROCM_PATH:-}" == "$WSE_TEST_ROCM_PREFIX" ]] || exit 53' \
    '[[ "${PATH:-}" == "${WSE_TEST_ROCM_PREFIX}/bin"* ]] || exit 54' \
    '[[ "${PYTHON:-}" == "$WSE_TEST_EXPECTED_SDNEXT_PYTHON" ]] || exit 55' \
    'printf "SD.Next launcher\n" >> "$WSE_TEST_LAUNCH_LOG"' \
    > "${WSE_SDNEXT_DIR}/webui.sh"
  printf 'print("ComfyUI")\n' > "${WSE_COMFYUI_DIR}/main.py"
  ln -s -- "$WSE_TEST_PYTHON" "$WSE_TEST_EXPECTED_SDNEXT_PYTHON"
  export PATH="/usr/bin:/bin"
  export LD_LIBRARY_PATH="/usr/lib"
  unset HIP_PATH ROCM_PATH || true

  wse_smoke_image_application "ComfyUI" "$WSE_COMFYUI_DIR" "$WSE_TEST_PYTHON" main.py || exit 1
  WSE_TEST_EMPTY_HELP_OUTPUT=true
  export WSE_TEST_EMPTY_HELP_OUTPUT
  if empty_help_output="$(wse_smoke_image_application "ComfyUI" "$WSE_COMFYUI_DIR" "$WSE_TEST_PYTHON" main.py 2>&1)"; then
    exit 1
  fi
  [[ "$empty_help_output" == *"command-line smoke test produced no output"* ]] || exit 1
  WSE_TEST_EMPTY_HELP_OUTPUT=false
  export WSE_TEST_EMPTY_HELP_OUTPUT
  wse_smoke_sdnext_launcher || exit 1
  wse_smoke_python_gpu "$WSE_TEST_PYTHON" "vLLM" || exit 1
  [[ "$(wc -l < "$WSE_TEST_PYTHON_LOG")" -eq 5 \
    && "$(wc -l < "$WSE_TEST_LAUNCH_LOG")" -eq 1 ]] || exit 1
  unset LD_LIBRARY_PATH
  wse_run_with_rocm bash -c \
    '[[ "${LD_LIBRARY_PATH:-}" == "${WSE_TEST_ROCM_PREFIX}/lib" ]]' || exit 1
  wse_cleanup_temp_dirs || exit 1
); then
  wse_fail "ComfyUI and SD.Next should preserve the host ROCm library path without changing global state"
fi
wse_pass "image-generation smoke paths preserve the host ROCm library path while vLLM remains isolated"

wse_test_command_failure() {
  return 7
}

if wse_run_required "expected test failure" wse_test_command_failure >/dev/null 2>&1; then
  wse_fail "a failed required command should fail its stage"
else
  command_status=$?
fi
[[ "${command_status}" -eq 7 ]] || wse_fail "required-command failures should preserve their exit status"
wse_pass "required-command failures remain explicit"

pip_calls=()
wse_run_required() {
  pip_calls+=("$*")
}
parsed_python_versions="$(
  printf '%s\n' '{"installed":[{"version":"3.11.9"},{"version":"3.12.8"},{"version":"3.12.16"},{"version":"3.13.1"}]}' \
    | wse_parse_installed_python_versions
)"
[[ "$parsed_python_versions" == $'3.11.9\n3.12.16\n3.12.8\n3.13.1' ]] \
  || wse_fail "Python manager JSON should yield installed versions"
[[ "$(wse_choose_installed_python_version "$parsed_python_versions")" == "$WSE_PYTHON_VERSION" ]] \
  || wse_fail "Python selection should use only the exact approved pin"
if wse_choose_installed_python_version $'3.11.9\n3.13.1' >/dev/null 2>&1; then
  wse_fail "Python selection should not fall back to another installed version"
fi
wse_pass "managed Python selection requires the exact pinned version"

WSE_PYTHON_MANAGER="proto"
wse_get_installed_python_versions() { printf '%s\n' "3.12.8" "3.15.2"; }
WSE_TEST_PYTHON_IMPLEMENTATION="CPython"
WSE_TEST_PYTHON_MINOR="3.12"
wse_run_managed_python() {
  case "${1:-}" in
    --version)
      printf 'Python %s\n' "$WSE_SELECTED_PYTHON_VERSION"
      ;;
    -c)
      printf '%s\n%s\n' "$WSE_TEST_PYTHON_IMPLEMENTATION" "$WSE_TEST_PYTHON_MINOR"
      ;;
    *)
      wse_fail "managed Python should only run version and ABI checks"
      ;;
  esac
}
wse_install_managed_python
[[ "$WSE_SELECTED_PYTHON_VERSION" == "$WSE_PYTHON_VERSION" \
  && "${pip_calls[*]}" == *"proto install python ${WSE_PYTHON_VERSION}"* ]] \
  || wse_fail "the exact pin should be installed instead of reusing another Python version"
pip_calls=()
wse_get_installed_python_versions() { printf '%s\n' "$WSE_PYTHON_VERSION" "3.15.2"; }
wse_install_managed_python
[[ "$WSE_SELECTED_PYTHON_VERSION" == "$WSE_PYTHON_VERSION" \
  && "${#pip_calls[@]}" -eq 0 ]] \
  || wse_fail "the exact installed Python pin should be reused without reinstalling"
WSE_TEST_PYTHON_IMPLEMENTATION="PyPy"
if wse_require_managed_python_abi "3.12" "test vLLM" >/dev/null 2>&1; then
  wse_fail "non-CPython implementations should fail the required ABI check"
fi
WSE_TEST_PYTHON_IMPLEMENTATION="CPython"
WSE_TEST_PYTHON_MINOR="3.15"
if wse_require_managed_python_abi "3.12" "test vLLM" >/dev/null 2>&1; then
  wse_fail "an incompatible CPython minor version should fail the required ABI check"
fi
WSE_TEST_PYTHON_MINOR="3.12"
wse_require_managed_python_abi "3.12" "test vLLM" \
  || wse_fail "the exact CPython wheel ABI should pass validation"
wse_pass "the pinned manager version is installed when absent and its CPython ABI is validated"

pip_calls=()
wse_run_required() {
  pip_calls+=("$*")
}
wse_abi_checks=()
wse_require_python_minor_version() {
  wse_abi_checks+=("$1:$2:$3")
}
wse_install_image_pytorch "/usr/bin/python3" "/tmp/requirements.txt" "/tmp/constraints.txt" "image test"
[[ "${#pip_calls[@]}" -eq 2 ]] || wse_fail "image environments should install wheels and app requirements"
[[ "${wse_abi_checks[*]}" == "/usr/bin/python3:3.12:image test PyTorch" ]] \
  || wse_fail "image wheels should validate their CPython ABI before installation"
[[ "${pip_calls[0]}" == *"--constraint /tmp/constraints.txt"* \
  && "${pip_calls[0]}" == *"torch-2.9.1%2Brocm7.2.1.lw.gitff65f5bc-cp312"* ]] \
  || wse_fail "AMD wheel installs should use pinned versions and constraints"
[[ "${pip_calls[0]}" != *"--no-deps"* ]] \
  || wse_fail "AMD wheel installs should resolve their required Python dependencies"
[[ "${pip_calls[1]}" == *"-r /tmp/requirements.txt"* \
  && "${pip_calls[1]}" == *"--constraint /tmp/constraints.txt"* ]] \
  || wse_fail "app requirements should be installed with the same PyTorch constraints"
wse_pass "image PyTorch wheels resolve dependencies while preserving exact constraints"

if wse_is_supported_os ubuntu 26.04; then
  :
else
  wse_fail "Ubuntu 26.04 should be supported"
fi

if wse_is_supported_os ubuntu 26.04.1; then
  :
else
  wse_fail "Ubuntu 26.04 point releases should be supported"
fi

if wse_is_supported_os debian 26.04 \
  || wse_is_supported_os ubuntu 24.04 \
  || wse_is_supported_os ubuntu 24.04.5 \
  || wse_is_supported_os ubuntu 22.04 \
  || wse_is_supported_os ubuntu 26.10 \
  || wse_is_supported_os ubuntu 28.04; then
  wse_fail "unsupported operating systems should be rejected"
fi
wse_pass "OS compatibility accepts only Ubuntu 26.04 LTS"
[[ "$WSE_ROCM_REPOSITORY_URL" == "https://stable.repo.amd.com/rocm/core/packages/ubuntu2604/" ]] \
  || wse_fail "host ROCm should use the Ubuntu 26.04 repository"
wse_pass "host ROCm uses the matching Ubuntu 26.04 package repository"

if wse_is_supported_cpu "AMD Ryzen AI Max+ 395 w/ Radeon Graphics"; then
  :
else
  wse_fail "the target Ryzen AI Max+ 395 should be supported"
fi

if wse_is_supported_cpu "AMD RYZEN AI MAX+ 395 w/ Radeon 8060S"; then
  :
else
  wse_fail "the target CPU should be matched regardless of model-name capitalization"
fi

if wse_is_supported_cpu "AMD RYZEN AI MAX+ 3950 w/ Radeon Graphics" \
  || wse_is_supported_cpu "AMD Ryzen AI Max 390"; then
  wse_fail "CPU matching should reject other Ryzen AI Max SKUs"
fi

if wse_is_supported_cpu "AMD Ryzen AI 9 HX 370"; then
  wse_fail "a different AMD CPU should be rejected"
fi
wse_pass "CPU compatibility accepts only Ryzen AI Max+ 395"

if wse_kernel_is_supported "7.0.0-1000-oem" && wse_kernel_is_supported "7.10.0-generic"; then
  :
else
  wse_fail "kernel 7.0 or newer should be supported"
fi

if wse_kernel_is_supported "6.14.0-1018-oem" || wse_kernel_is_supported "not-a-kernel"; then
  wse_fail "kernels below 7.0 and invalid versions should be rejected"
fi
wse_pass "kernel compatibility enforces the ROCm 10.1 minimum"

[[ "$(wse_choose_python_manager true true)" == "proto" ]] || wse_fail "proto should take priority over mise"
[[ "$(wse_choose_python_manager false true)" == "mise" ]] || wse_fail "mise should be selected when proto is unavailable"
if wse_choose_python_manager false false >/dev/null 2>&1; then
  wse_fail "missing Python managers should fail"
fi
wse_pass "Python manager precedence and missing-manager behavior"

wse_path_is_sdnext_safe "/home/user/projects/MyAISetup" || wse_fail "ordinary project paths should be accepted"
if wse_path_is_sdnext_safe "/home/user/my project" || wse_path_is_sdnext_safe "/home/user/.hidden/project"; then
  wse_fail "paths with whitespace or hidden components should be rejected"
fi
wse_pass "SD.Next path constraints are enforced"

idempotency_root="$(mktemp -d)"
idempotency_original_dir="$PWD"
trap 'rm -rf -- "$idempotency_root"' EXIT
cd -- "$idempotency_root"
wse_set_project_paths
mkdir -p \
  "$WSE_LLAMA_CPP_DIR" \
  "${WSE_INSTALL_ROOT}/managed" \
  "${WSE_BUILD_DIR}/llama.cpp/bin" \
  "${WSE_OLLAMA_DIR}/bin" "${WSE_OLLAMA_DIR}/lib/ollama" \
  "${WSE_VLLM_DIR}/venv/bin" \
  "${WSE_COMFYUI_DIR}/venv/bin" \
  "${WSE_SDNEXT_DIR}/venv/bin"
printf 'stub\n' > "${WSE_BUILD_DIR}/llama.cpp/bin/llama-cli"
printf 'stub\n' > "${WSE_OLLAMA_DIR}/bin/ollama"
printf '%s\n' \
  '#!/usr/bin/env bash' \
  'if [[ "${1:-}" == "-c" ]]; then printf "3.12.16\n"; fi' \
  > "${WSE_INSTALL_ROOT}/managed/python"
printf 'stub\n' > "${WSE_VLLM_DIR}/venv/bin/vllm"
: > "${WSE_COMFYUI_DIR}/main.py"
: > "${WSE_COMFYUI_DIR}/venv/bin/python"
printf 'stub\n' > "${WSE_SDNEXT_DIR}/webui.sh"
printf '%s\n' \
  '#!/usr/bin/env bash' \
  'if [[ "${1:-}" == "-c" ]]; then printf "3.12.16\n"; fi' \
  > "${WSE_SDNEXT_DIR}/venv/bin/python"
chmod +x \
  "${WSE_BUILD_DIR}/llama.cpp/bin/llama-cli" \
  "${WSE_OLLAMA_DIR}/bin/ollama" \
  "${WSE_INSTALL_ROOT}/managed/python" "${WSE_VLLM_DIR}/venv/bin/vllm" \
  "${WSE_COMFYUI_DIR}/venv/bin/python" "${WSE_SDNEXT_DIR}/webui.sh" "${WSE_SDNEXT_DIR}/venv/bin/python"
ln -s -- "${WSE_INSTALL_ROOT}/managed/python" "${WSE_VLLM_DIR}/venv/bin/python"
if empty_comfyui_output="$(wse_detect_existing_local_apps 2>&1)"; then
  wse_fail "an empty ComfyUI entrypoint should not be detected as installed"
fi
[[ "$empty_comfyui_output" == *"entrypoint is empty"* ]] \
  || wse_fail "an empty ComfyUI entrypoint should be identified explicitly"
wse_pass "empty ComfyUI entrypoints are rejected before installation"
if empty_python_output="$(wse_validate_virtualenv "${WSE_COMFYUI_DIR}/venv" "ComfyUI" 2>&1)"; then
  wse_fail "an empty ComfyUI interpreter should not pass virtual-environment validation"
fi
[[ "$empty_python_output" == *"virtual environment is incomplete"* ]] \
  || wse_fail "an empty ComfyUI interpreter should be reported as an incomplete environment"
wse_pass "empty Python executables are rejected as incomplete virtual environments"

printf 'print("ComfyUI")\n' > "${WSE_COMFYUI_DIR}/main.py"
if empty_python_output="$(wse_detect_existing_local_apps 2>&1)"; then
  wse_fail "an empty ComfyUI interpreter should not complete application detection"
fi
[[ "$empty_python_output" == *"ComfyUI files do not form a complete installation"* ]] \
  || wse_fail "an empty ComfyUI interpreter should leave the installation classified as partial"
wse_pass "empty ComfyUI interpreters are rejected as partial application state"
printf '%s\n' \
  '#!/usr/bin/env bash' \
  'if [[ "${1:-}" == "-c" ]]; then printf "3.12.16\n"; fi' \
  > "${WSE_COMFYUI_DIR}/venv/bin/python"
chmod +x -- "${WSE_COMFYUI_DIR}/venv/bin/python"
wse_validate_virtualenv "${WSE_COMFYUI_DIR}/venv" "ComfyUI" \
  || wse_fail "a non-empty ComfyUI interpreter at the exact Python pin should validate"
if wse_detect_existing_local_apps; then
  :
else
  wse_fail "complete applications at the current project paths should be detected regardless of version"
fi
[[ "$WSE_EXISTING_LLAMA_CPP" == true \
  && "$WSE_EXISTING_OLLAMA" == true \
  && "$WSE_EXISTING_VLLM" == true \
  && "$WSE_EXISTING_COMFYUI" == true \
  && "$WSE_EXISTING_SDNEXT" == true ]] \
  || wse_fail "all complete current-project applications should be marked for installation skip"
wse_pass "existing local applications are detected by installation markers, not pinned versions"

mv -- "${WSE_VLLM_DIR}/venv/bin/vllm" "${WSE_VLLM_DIR}/venv/bin/vllm.saved"
if vllm_detection_error="$(wse_detect_existing_local_apps 2>&1)"; then
  wse_fail "partial vLLM state should not be treated as installed"
fi
[[ "$vllm_detection_error" == *"Existing vLLM files at ${WSE_VLLM_DIR} do not form a complete installation"* \
  && -d "$WSE_VLLM_DIR" \
  && -x "${WSE_VLLM_DIR}/venv/bin/python" ]] \
  || wse_fail "partial vLLM state should remain unchanged and explain how to retry"
mv -- "${WSE_VLLM_DIR}/venv/bin/vllm.saved" "${WSE_VLLM_DIR}/venv/bin/vllm"
wse_detect_existing_local_apps || wse_fail "complete local applications should remain detectable after restoring the vLLM marker"
wse_pass "partial vLLM state is preserved and provides manual recovery guidance"

mv -- "${WSE_BUILD_DIR}/llama.cpp/bin/llama-cli" "${WSE_BUILD_DIR}/llama.cpp/bin/llama-cli.saved"
if detection_error="$(wse_detect_existing_local_apps 2>&1)"; then
  wse_fail "partial local application state should not be treated as installed"
fi
[[ "$detection_error" == *"complete installation"* ]] \
  || wse_fail "partial local application errors should explain the incomplete state"
mv -- "${WSE_BUILD_DIR}/llama.cpp/bin/llama-cli.saved" "${WSE_BUILD_DIR}/llama.cpp/bin/llama-cli"
wse_detect_existing_local_apps || wse_fail "complete local applications should remain detectable after restoring the marker"
wse_pass "partial application state fails explicitly without being overwritten"

if ! (
  skip_calls=()
  wse_log() { :; }
  wse_log_user() { :; }
  wse_smoke_llama_cpp() { skip_calls+=(llama-smoke); }
  wse_smoke_ollama() { skip_calls+=(ollama-smoke); }
  wse_smoke_vllm() { skip_calls+=(vllm-smoke); }
  wse_validate_virtualenv() { skip_calls+=("$2-validate"); }
  wse_require_python_minor_version() { skip_calls+=("$3-abi"); }
  wse_ensure_vllm_openmpi_runtime() { skip_calls+=(vllm-mpi-runtime); }
  wse_ensure_vllm_activation_helper() { skip_calls+=(vllm-activation-helper); }
  wse_smoke_image_application() { skip_calls+=("$1-smoke"); }
  wse_smoke_sdnext_launcher() { skip_calls+=(SD.Next-smoke); }
  wse_ensure_git_checkout() { wse_fail "an existing application must not fetch or replace its source"; }
  wse_download_ollama_archive() { wse_fail "an existing Ollama install must not download another version"; }
  wse_install_llama_cpp || exit 1
  wse_install_ollama || exit 1
  wse_install_vllm || exit 1
  wse_install_comfyui || exit 1
  wse_install_sdnext || exit 1
  [[ "${skip_calls[*]}" == "llama-smoke ollama-smoke vLLM-validate vLLM-abi vllm-mpi-runtime vllm-activation-helper vllm-smoke ComfyUI-validate ComfyUI-abi ComfyUI-smoke SD.Next-validate SD.Next-abi SD.Next-smoke" ]] || exit 1
); then
  wse_fail "existing application versions should be preserved and smoke-tested without reinstalling"
fi
wse_pass "existing application versions are preserved and smoke-tested without reinstalling"

[[ "$(wse_parse_ollama_api_version '{"version":"0.40.11"}')" == "0.40.11" ]] \
  || wse_fail "Ollama API version parsing should return the exact version"
if wse_parse_ollama_api_version '{"api":"no-version"}' >/dev/null 2>&1; then
  wse_fail "Ollama API responses without a valid JSON version should fail"
fi
wse_pass "Ollama version API validation uses an exact version"

cd -- "$idempotency_original_dir"
WSE_PROJECT_DIR=""
WSE_EXISTING_LLAMA_CPP=false
WSE_EXISTING_OLLAMA=false
WSE_EXISTING_VLLM=false
WSE_EXISTING_COMFYUI=false
WSE_EXISTING_SDNEXT=false
trap - EXIT
rm -rf -- "$idempotency_root"

ollama_install_test_root="$(mktemp -d)"
trap 'rm -rf -- "$ollama_install_test_root"' EXIT
if ! (
  cd -- "$ollama_install_test_root"
  wse_set_project_paths
  mkdir -p -- "$WSE_INSTALL_ROOT" "$WSE_CACHE_DIR"
  WSE_TEMP_DIRS=()
  WSE_NEW_TEMP_PATH=""
  WSE_EXISTING_OLLAMA=false
  ollama_tar_calls=()
  ollama_smoke_calls=0
  WSE_TEST_OLLAMA_OMIT_BINARY=false
  WSE_TEST_OLLAMA_REJECT_CACHE=false
  WSE_TEST_OLLAMA_CHECKSUM_LOG="${ollama_install_test_root}/checksums.log"
  ollama_download_urls=()

  wse_log() {
    if [[ "${1:-}" == "❌️ERROR" ]]; then
      printf '%s\n' "$3" >&2
    fi
    return 0
  }
  wse_run_required() {
    local description="$1"
    local status
    shift

    if "$@"; then
      return 0
    else
      status=$?
    fi
    wse_report_error "$description failed (exit status $status)."
    return "$status"
  }
  curl() {
    local output_path=""
    local url=""
    while (($#)); do
      case "$1" in
        --output) output_path="$2"; shift 2 ;;
        --retry) shift 2 ;;
        --fail|--location|--show-error) shift ;;
        *) url="$1"; shift ;;
      esac
    done
    [[ -n "$output_path" && -n "$url" ]] || return 2
    ollama_download_urls+=("$url")
    printf 'Ollama archive fixture\n' > "$output_path"
  }
  sha256sum() {
    [[ "$1" == "--check" && "$2" == "--status" ]] || {
      printf 'Unexpected SHA-256 invocation: %s\n' "$*" >&2
      return 2
    }
    local checksum_line
    local expected_checksum
    local checked_path
    IFS= read -r checksum_line || return 1
    printf '%s\n' "$checksum_line" >> "$WSE_TEST_OLLAMA_CHECKSUM_LOG"
    expected_checksum="${checksum_line%%  *}"
    checked_path="${checksum_line#*  }"
    if [[ "$WSE_TEST_OLLAMA_REJECT_CACHE" == "true" \
      && "$checked_path" == "${WSE_CACHE_DIR}/ollama-${WSE_OLLAMA_VERSION}-base.tar.zst" ]]; then
      return 1
    fi
    case "$checked_path" in
      *"/${WSE_OLLAMA_BASE_ARCHIVE_NAME}"|\
        "${WSE_CACHE_DIR}/ollama-${WSE_OLLAMA_VERSION}-base.tar.zst")
        [[ "$expected_checksum" == "$WSE_OLLAMA_BASE_SHA256" ]] ;;
      *"/${WSE_OLLAMA_ROCM_ARCHIVE_NAME}"|\
        "${WSE_CACHE_DIR}/ollama-${WSE_OLLAMA_VERSION}-rocm.tar.zst")
        [[ "$expected_checksum" == "$WSE_OLLAMA_ROCM_SHA256" ]] ;;
      *) return 1 ;;
    esac
  }
  tar() {
    [[ "$1" == "--zstd" && "$2" == "-xf" && "$4" == "-C" ]] || return 2
    local archive_path="$3"
    local extraction_directory="$5"
    ollama_tar_calls+=("$archive_path")
    case "$archive_path" in
      "${WSE_CACHE_DIR}/ollama-${WSE_OLLAMA_VERSION}-base.tar.zst")
        mkdir -p -- "${extraction_directory}/lib/ollama"
        if [[ "$WSE_TEST_OLLAMA_OMIT_BINARY" == "false" ]]; then
          mkdir -p -- "${extraction_directory}/bin"
          printf 'Ollama fixture\n' > "${extraction_directory}/bin/ollama"
          chmod +x -- "${extraction_directory}/bin/ollama"
        fi
        ;;
      "${WSE_CACHE_DIR}/ollama-${WSE_OLLAMA_VERSION}-rocm.tar.zst")
        mkdir -p -- "${extraction_directory}/lib/ollama/rocm_v7_2"
        printf 'ROCm fixture\n' > \
          "${extraction_directory}/lib/ollama/rocm_v7_2/libamdhip64.so.7"
        ;;
      *) return 2 ;;
    esac
  }
  wse_smoke_ollama() {
    [[ -x "${WSE_OLLAMA_DIR}/bin/ollama" \
      && -d "${WSE_OLLAMA_DIR}/lib/ollama/rocm_v7_2" ]] || return 1
    ollama_smoke_calls=$((ollama_smoke_calls + 1))
  }

  wse_install_ollama || exit 1
  [[ "${ollama_download_urls[*]}" == "${WSE_OLLAMA_BASE_ARCHIVE_URL} ${WSE_OLLAMA_ROCM_ARCHIVE_URL}" \
    && "${#ollama_tar_calls[@]}" -eq 2 \
    && "${ollama_tar_calls[0]}" == "${WSE_CACHE_DIR}/ollama-${WSE_OLLAMA_VERSION}-base.tar.zst" \
    && "${ollama_tar_calls[1]}" == "${WSE_CACHE_DIR}/ollama-${WSE_OLLAMA_VERSION}-rocm.tar.zst" \
    && -x "${WSE_OLLAMA_DIR}/bin/ollama" \
    && -d "${WSE_OLLAMA_DIR}/lib/ollama/rocm_v7_2" \
    && "$ollama_smoke_calls" -eq 1 ]] || exit 1

  WSE_TEST_OLLAMA_OMIT_BINARY=true
  WSE_OLLAMA_DIR="${WSE_INSTALL_ROOT}/ollama-incomplete"
  ollama_tar_calls=()
  if wse_install_ollama >/dev/null 2>&1; then
    exit 1
  fi
  [[ ! -e "$WSE_OLLAMA_DIR" && "${#ollama_download_urls[@]}" -eq 2 ]] || exit 1

  WSE_TEST_OLLAMA_REJECT_CACHE=true
  cached_base_archive="${WSE_CACHE_DIR}/ollama-${WSE_OLLAMA_VERSION}-base.tar.zst"
  cached_base_contents="$(<"$cached_base_archive")"
  if wse_download_ollama_archive base >/dev/null 2>&1; then
    exit 1
  fi
  [[ "$(<"$cached_base_archive")" == "$cached_base_contents" \
    && "${#ollama_download_urls[@]}" -eq 2 ]] || exit 1
  wse_cleanup_temp_dirs
); then
  wse_fail "Ollama should combine its pinned base and ROCm archives before publishing a complete app-local install"
fi
trap - EXIT
rm -rf -- "$ollama_install_test_root"
wse_pass "Ollama base and ROCm archives are composed before installation"

vllm_mpi_test_root="$(mktemp -d)"
trap 'rm -rf -- "$vllm_mpi_test_root"' EXIT
if ! (
  cd -- "$vllm_mpi_test_root"
  wse_set_project_paths
  mkdir -p -- "$WSE_INSTALL_ROOT" "$WSE_CACHE_DIR"
  WSE_TEMP_DIRS=()
  WSE_NEW_TEMP_PATH=""
  WSE_VLLM_MPI_MODE=""
  WSE_TEST_OPENMPI_HOST_AVAILABLE=true
  WSE_TEST_OPENMPI_REJECT_CACHE=false
  WSE_TEST_OPENMPI_CONFIGURE_ARGS="${vllm_mpi_test_root}/configure-args.log"
  WSE_TEST_OPENMPI_CHECKSUM_LOG="${vllm_mpi_test_root}/checksums.log"
  WSE_TEST_OPENMPI_HOST_PROBE_LOG="${vllm_mpi_test_root}/host-probes.log"
  WSE_TEST_OPENMPI_MAKE_LOG="${vllm_mpi_test_root}/make.log"
  export WSE_TEST_OPENMPI_CONFIGURE_ARGS WSE_TEST_OPENMPI_CHECKSUM_LOG
  export WSE_TEST_OPENMPI_HOST_PROBE_LOG WSE_TEST_OPENMPI_MAKE_LOG
  openmpi_download_urls=()
  unset OPAL_PREFIX || true

  wse_log() {
    if [[ "${1:-}" == "❌️ERROR" ]]; then
      printf '%s\n' "${3:-}" >&2
    fi
    return 0
  }
  wse_run_required() {
    local description="$1"
    local status
    shift

    if "$@"; then
      return 0
    else
      status=$?
    fi
    wse_report_error "$description failed (exit status $status)."
    return "$status"
  }
  python3() {
    [[ "${1:-}" == "-c" ]] || return 2
    if [[ "${2:-}" == "import ctypes" ]]; then
      return 0
    fi
    if [[ -n "${OPAL_PREFIX:-}" ]]; then
      [[ "${OPAL_PREFIX}" == "${WSE_VLLM_MPI_DIR}" \
        || "${OPAL_PREFIX}" == *"${WSE_VLLM_MPI_DIR}" ]] || return 1
      [[ "${LD_LIBRARY_PATH:-}" == "${OPAL_PREFIX}/lib"* \
        && "${PATH:-}" == "${OPAL_PREFIX}/bin"* ]] || return 1
      return 0
    fi
    [[ "${2:-}" == *"libmpi_cxx.so.40"* ]] || return 2
    printf 'host probe\n' >> "$WSE_TEST_OPENMPI_HOST_PROBE_LOG"
    if [[ "${WSE_TEST_OPENMPI_HOST_AVAILABLE}" == "true" ]]; then
      return 0
    fi
    printf 'OSError: libmpi_cxx.so.40 is unavailable\n' >&2
    return 1
  }

  existing_runtime="$WSE_VLLM_MPI_DIR"
  mkdir -p -- "${existing_runtime}/bin" "${existing_runtime}/lib"
  printf '%s\n' '#!/usr/bin/env bash' 'printf "%s\n" "Open MPI v4.1.5"' \
    > "${existing_runtime}/bin/ompi_info"
  chmod +x -- "${existing_runtime}/bin/ompi_info"
  printf 'compatible MPI library fixture\n' > "${existing_runtime}/lib/libmpi_cxx.so.40"
  if wse_ensure_vllm_openmpi_runtime; then
    :
  else
    exit 1
  fi
  [[ "${WSE_VLLM_MPI_MODE}" == "local" && ! -e "$WSE_TEST_OPENMPI_HOST_PROBE_LOG" ]] || exit 1
  wse_pass "a complete compatible local MPI runtime is reused before probing the host"

  rm -- "${existing_runtime}/lib/libmpi_cxx.so.40"
  printf 'user-owned partial runtime state\n' > "${existing_runtime}/preserve-me"
  WSE_TEST_OPENMPI_HOST_AVAILABLE=true
  if wse_ensure_vllm_openmpi_runtime >/dev/null 2>&1; then
    exit 1
  fi
  [[ -f "${existing_runtime}/preserve-me" \
    && ! -e "${existing_runtime}/lib/libmpi_cxx.so.40" \
    && ! -e "$WSE_TEST_OPENMPI_HOST_PROBE_LOG" ]] || exit 1
  wse_pass "an incomplete local MPI runtime fails without probing or modifying it"

  rm -rf -- "$existing_runtime"
  if wse_ensure_vllm_openmpi_runtime; then
    :
  else
    exit 1
  fi
  [[ "${WSE_VLLM_MPI_MODE}" == "host" \
    && ! -e "$existing_runtime" \
    && "$(wc -l < "$WSE_TEST_OPENMPI_HOST_PROBE_LOG")" -eq 1 ]] || {
      printf 'Host selection state: mode=%s target_exists=%s probes=%s\n' \
        "${WSE_VLLM_MPI_MODE}" "$([[ -e "$existing_runtime" ]] && printf true || printf false)" \
        "$([[ -f "$WSE_TEST_OPENMPI_HOST_PROBE_LOG" ]] && wc -l < "$WSE_TEST_OPENMPI_HOST_PROBE_LOG" || printf 0)" >&2
      exit 1
    }
  wse_pass "a loadable host MPI binding is reused without creating a local runtime"

  WSE_TEST_OPENMPI_HOST_AVAILABLE=false
  : > "$WSE_TEST_OPENMPI_HOST_PROBE_LOG"
  curl() {
    local output_path=""
    local url=""
    while (($#)); do
      case "$1" in
        --output) output_path="$2"; shift 2 ;;
        --retry) shift 2 ;;
        --fail|--location|--show-error) shift ;;
        *) url="$1"; shift ;;
      esac
    done
    [[ -n "$output_path" && -n "$url" ]] || return 2
    openmpi_download_urls+=("$url")
    printf 'Open MPI source fixture\n' > "$output_path"
    [[ -f "$output_path" ]] || {
      printf 'Open MPI test download did not create its output file.\n' >&2
      return 1
    }
  }
  sha256sum() {
    [[ "$1" == "--check" && "$2" == "--status" ]] || return 2
    local checksum_line
    local expected_checksum
    local checked_path
    IFS= read -r checksum_line || return 1
    expected_checksum="${checksum_line%%  *}"
    checked_path="${checksum_line#*  }"
    printf '%s\n' "$checked_path" >> "$WSE_TEST_OPENMPI_CHECKSUM_LOG"
    [[ "$expected_checksum" == "$WSE_VLLM_OPENMPI_SHA256" ]] || {
      printf 'Unexpected Open MPI checksum: %s\n' "$expected_checksum" >&2
      return 1
    }
    if [[ "$WSE_TEST_OPENMPI_REJECT_CACHE" == "true" \
      && "$checked_path" == "${WSE_CACHE_DIR}/${WSE_VLLM_OPENMPI_ARCHIVE_NAME}" ]]; then
      return 1
    fi
    [[ -f "$checked_path" && ! -L "$checked_path" ]] || {
      printf 'Open MPI checksum target is not a regular file: %s\n' "$checked_path" >&2
      return 1
    }
  }
  tar() {
    [[ "$1" == "-xjf" && "$3" == "-C" ]] || return 2
    [[ "$2" == "${WSE_CACHE_DIR}/${WSE_VLLM_OPENMPI_ARCHIVE_NAME}" ]] || return 2
    local source_root="${4}/openmpi-${WSE_VLLM_OPENMPI_VERSION}"
    mkdir -p -- "$source_root"
    printf '%s\n' \
      '#!/usr/bin/env bash' \
      'printf "%s\n" "$@" > "$WSE_TEST_OPENMPI_CONFIGURE_ARGS"' \
      > "${source_root}/configure"
    chmod +x -- "${source_root}/configure"
  }
  make() {
    printf '%s\n' "$*" >> "$WSE_TEST_OPENMPI_MAKE_LOG"
    if [[ "$1" == "-j4" ]]; then
      return 0
    fi
    if [[ "$1" == "install" && "$2" == DESTDIR=* ]]; then
      local destdir="${2#DESTDIR=}"
      local staged_prefix="${destdir}${WSE_VLLM_MPI_DIR}"
      mkdir -p -- "${staged_prefix}/bin" "${staged_prefix}/lib"
      printf '%s\n' '#!/usr/bin/env bash' 'printf "%s\n" "Open MPI v4.1.8"' \
        > "${staged_prefix}/bin/ompi_info"
      chmod +x -- "${staged_prefix}/bin/ompi_info"
      printf 'built MPI library fixture\n' > "${staged_prefix}/lib/libmpi_cxx.so.40"
      return 0
    fi
    return 2
  }

  if wse_ensure_vllm_openmpi_runtime; then
    :
  else
    exit 1
  fi
  [[ "${WSE_VLLM_MPI_MODE}" == "local" \
    && "${openmpi_download_urls[*]}" == "$WSE_VLLM_OPENMPI_ARCHIVE_URL" \
    && "$(wc -l < "$WSE_TEST_OPENMPI_CHECKSUM_LOG")" -eq 1 \
    && -x "${existing_runtime}/bin/ompi_info" \
    && -s "${existing_runtime}/lib/libmpi_cxx.so.40" \
    && "$(wc -l < "$WSE_TEST_OPENMPI_HOST_PROBE_LOG")" -eq 1 ]] || {
      printf 'Local fallback state: mode=%s downloads=%s checksums=%s runtime=%s probes=%s\n' \
        "${WSE_VLLM_MPI_MODE}" "${#openmpi_download_urls[@]}" \
        "$([[ -f "$WSE_TEST_OPENMPI_CHECKSUM_LOG" ]] && wc -l < "$WSE_TEST_OPENMPI_CHECKSUM_LOG" || printf 0)" \
        "$([[ -x "${existing_runtime}/bin/ompi_info" ]] && printf complete || printf incomplete)" \
        "$([[ -f "$WSE_TEST_OPENMPI_HOST_PROBE_LOG" ]] && wc -l < "$WSE_TEST_OPENMPI_HOST_PROBE_LOG" || printf 0)" >&2
      exit 1
    }
  grep -Fq -- "--enable-mpi-cxx" "$WSE_TEST_OPENMPI_CONFIGURE_ARGS" || exit 1
  grep -Fq -- "--disable-mpi-fortran" "$WSE_TEST_OPENMPI_CONFIGURE_ARGS" || exit 1
  grep -Fq -- "--with-pmix=internal" "$WSE_TEST_OPENMPI_CONFIGURE_ARGS" || exit 1
  grep -Fq -- "--with-hwloc=internal" "$WSE_TEST_OPENMPI_CONFIGURE_ARGS" || exit 1
  grep -Fq -- "--with-libevent=internal" "$WSE_TEST_OPENMPI_CONFIGURE_ARGS" || exit 1
  grep -Fq -- "-j4" "$WSE_TEST_OPENMPI_MAKE_LOG" || exit 1
  grep -Fq -- "install DESTDIR=" "$WSE_TEST_OPENMPI_MAKE_LOG" || exit 1

  curl_count="${#openmpi_download_urls[@]}"
  wse_download_vllm_openmpi_archive || exit 1
  [[ "${#openmpi_download_urls[@]}" -eq "$curl_count" \
    && "$(wc -l < "$WSE_TEST_OPENMPI_CHECKSUM_LOG")" -eq 2 \
    && "$WSE_NEW_TEMP_PATH" == "${WSE_CACHE_DIR}/${WSE_VLLM_OPENMPI_ARCHIVE_NAME}" ]] || exit 1
  cached_openmpi_archive="${WSE_CACHE_DIR}/${WSE_VLLM_OPENMPI_ARCHIVE_NAME}"
  cached_openmpi_contents="$(<"$cached_openmpi_archive")"
  WSE_TEST_OPENMPI_REJECT_CACHE=true
  if wse_download_vllm_openmpi_archive >/dev/null 2>&1; then
    exit 1
  fi
  [[ "$(<"$cached_openmpi_archive")" == "$cached_openmpi_contents" ]] || exit 1
  WSE_TEST_OPENMPI_REJECT_CACHE=false
  mv -- "$cached_openmpi_archive" "${cached_openmpi_archive}.saved"
  ln -s -- "${cached_openmpi_archive}.saved" "$cached_openmpi_archive"
  if wse_download_vllm_openmpi_archive >/dev/null 2>&1; then
    exit 1
  fi
  [[ -L "$cached_openmpi_archive" && -f "${cached_openmpi_archive}.saved" ]] || exit 1
  rm -- "$cached_openmpi_archive"
  mv -- "${cached_openmpi_archive}.saved" "$cached_openmpi_archive"
  wse_pass "Open MPI download verifies its checksum and preserves invalid or symlinked cache state"

  WSE_VLLM_MPI_MODE="local"
  WSE_VLLM_DIR="${WSE_INSTALL_ROOT}/vllm"
  WSE_TEST_OPENMPI_EXPECTED_PREFIX="$WSE_VLLM_MPI_DIR"
  wse_run_required() {
    local description="$1"
    shift
    [[ "$description" == "vLLM module import" \
      && "$OPAL_PREFIX" == "$WSE_TEST_OPENMPI_EXPECTED_PREFIX" \
      && "$LD_LIBRARY_PATH" == "${WSE_TEST_OPENMPI_EXPECTED_PREFIX}/lib"* \
      && "$PATH" == "${WSE_TEST_OPENMPI_EXPECTED_PREFIX}/bin"* \
      && "$1" == "${WSE_VLLM_DIR}/venv/bin/python" ]]
  }
  wse_smoke_python_gpu() {
    [[ "$OPAL_PREFIX" == "$WSE_TEST_OPENMPI_EXPECTED_PREFIX" \
      && "$LD_LIBRARY_PATH" == "${WSE_TEST_OPENMPI_EXPECTED_PREFIX}/lib"* \
      && "$PATH" == "${WSE_TEST_OPENMPI_EXPECTED_PREFIX}/bin"* \
      && "$2" == "vLLM" ]]
  }
  wse_smoke_vllm || exit 1
  wse_pass "vLLM import and GPU smoke checks inherit the selected local MPI environment"

  wse_run_required() {
    local description="$1"
    local status
    shift

    if "$@"; then
      return 0
    else
      status=$?
    fi
    wse_report_error "$description failed (exit status $status)."
    return "$status"
  }
  mkdir -p -- "${WSE_VLLM_DIR}/venv/bin"
  printf '%s\n' \
    '#!/usr/bin/env bash' \
    "export VIRTUAL_ENV=$(printf '%q' "${WSE_VLLM_DIR}/venv")" \
    'export PATH="$VIRTUAL_ENV/bin:$PATH"' \
    > "${WSE_VLLM_DIR}/venv/bin/activate"
  if wse_ensure_vllm_activation_helper; then
    :
  else
    exit 1
  fi
  (
    unset OPAL_PREFIX || true
    export LD_LIBRARY_PATH="/usr/lib"
    export PATH="/usr/bin:/bin"
    source "$WSE_VLLM_ENV_HELPER"
    [[ "$VIRTUAL_ENV" == "${WSE_VLLM_DIR}/venv" \
      && "$OPAL_PREFIX" == "$WSE_TEST_OPENMPI_EXPECTED_PREFIX" \
      && "$LD_LIBRARY_PATH" == "${WSE_TEST_OPENMPI_EXPECTED_PREFIX}/lib:/usr/lib" \
      && "$PATH" == "${WSE_TEST_OPENMPI_EXPECTED_PREFIX}/bin:${WSE_VLLM_DIR}/venv/bin:/usr/bin:/bin" ]]
  ) || exit 1
  if bash "$WSE_VLLM_ENV_HELPER" >/dev/null 2>&1; then
    exit 1
  fi
  helper_contents="$(<"$WSE_VLLM_ENV_HELPER")"
  wse_ensure_vllm_activation_helper || exit 1
  [[ "$(<"$WSE_VLLM_ENV_HELPER")" == "$helper_contents" ]] || exit 1
  printf 'user-owned helper fixture\n' > "$WSE_VLLM_ENV_HELPER"
  if wse_ensure_vllm_activation_helper >/dev/null 2>&1; then
    exit 1
  fi
  [[ "$(<"$WSE_VLLM_ENV_HELPER")" == "user-owned helper fixture" ]] || exit 1
  wse_pass "vLLM activation helper activates its venv and local MPI without overwriting user state"

  openmpi_temp_paths=("${WSE_TEMP_DIRS[@]}")
  wse_cleanup_temp_dirs
  for temporary_path in "${openmpi_temp_paths[@]}"; do
    [[ ! -e "$temporary_path" ]] || exit 1
  done
); then
  wse_fail "vLLM MPI runtime selection, build, smoke environment, and activation behavior should be safe and reproducible"
fi
trap - EXIT
rm -rf -- "$vllm_mpi_test_root"
wse_pass "vLLM MPI runtime is selected, validated, staged, and exposed without replacing existing state"

WSE_TEST_DPKG_STATE=$'amdrocm10.1-gfx1151\t10.2.0-1\tinstalled'
wse_get_installed_package_state() { printf '%s' "$WSE_TEST_DPKG_STATE"; }
[[ " ${WSE_OS_PACKAGES[*]} " == *" libncurses-dev "* ]] \
  || wse_fail "Ubuntu 26.04 ncurses headers should use the available libncurses-dev package"
[[ " ${WSE_OS_PACKAGES[*]} " != *" libncursesw5-dev "* ]] \
  || wse_fail "Ubuntu 26.04 must not require the unavailable libncursesw5-dev package"
WSE_TEST_DPKG_STATE=$'cmake\t3.30.0\tinstalled\ncurl\t8.5.0\tinstalled'
wse_load_installed_package_state || wse_fail "installed OS package state should be readable"
[[ "${WSE_DPKG_PACKAGE_STATUS[cmake]:-}" == "installed" \
  && "${WSE_DPKG_PACKAGE_VERSION[cmake]:-}" == "3.30.0" \
  && "${#WSE_MISSING_OS_PACKAGES[@]}" -eq $((${#WSE_OS_PACKAGES[@]} - 2)) ]] \
  || wse_fail "only missing OS dependencies should be scheduled for installation"
for package in "${WSE_OS_PACKAGES[@]}"; do
  WSE_DPKG_PACKAGE_STATUS["$package"]="installed"
  WSE_DPKG_PACKAGE_VERSION["$package"]="1.0"
done
[[ "$(wse_format_os_package_versions)" == *"cmake=1.0"* \
  && "$(wse_format_os_package_versions)" == *"python3-venv=1.0"* ]] \
  || wse_fail "installed OS package versions should be reportable"
WSE_TEST_DPKG_STATE=$'amdrocm10.1-gfx1151\t10.2.0-1\tinstalled'
wse_load_installed_package_state || wse_fail "host ROCm package state should be readable"
[[ "$(wse_format_host_rocm_package_versions)" == "amdrocm10.1-gfx1151=10.2.0-1" ]] \
  || wse_fail "the existing host ROCm version should be reported from package state"
if wse_host_rocm_is_present "$WSE_TEST_DPKG_STATE" ""; then
  :
else
  wse_fail "any existing host ROCm version should be detected and preserved"
fi
if wse_host_rocm_is_present "" ""; then
  wse_fail "an absent host ROCm runtime should not be marked installed"
fi

host_rocm_root="$(mktemp -d)"
mkdir -p "${host_rocm_root}/rocm-10.2.0/bin"
touch "${host_rocm_root}/rocm-10.2.0/bin/rocminfo"
chmod +x "${host_rocm_root}/rocm-10.2.0/bin/rocminfo"
wse_detect_rocm_path() { printf '%s' "${WSE_TEST_ROCM_PREFIX}"; }
WSE_TEST_ROCM_PREFIX="${host_rocm_root}/rocm-10.2.0"
WSE_DPKG_PACKAGE_STATE="$WSE_TEST_DPKG_STATE"
wse_check_existing_host_rocm || wse_fail "an installed non-pinned ROCm version should be preserved"
[[ "$WSE_HOST_ROCM_PRESENT" == true && "$WSE_ROCM_PREFIX" == "$WSE_TEST_ROCM_PREFIX" ]] \
  || wse_fail "the detected host ROCm version and prefix should be retained"
WSE_TEST_ROCM_PREFIX=""
WSE_DPKG_PACKAGE_STATE="$WSE_TEST_DPKG_STATE"
if wse_check_existing_host_rocm >/dev/null 2>&1; then
  wse_fail "a registered but incomplete ROCm state should fail explicitly"
fi
WSE_DPKG_PACKAGE_STATE=""
if wse_check_existing_host_rocm; then
  :
else
  wse_fail "an absent host ROCm runtime should be accepted"
fi
[[ "$WSE_HOST_ROCM_PRESENT" == false ]] || wse_fail "an absent host ROCm runtime should not be marked installed"
rm -rf -- "$host_rocm_root"
wse_pass "existing host ROCm versions are preserved and incomplete states fail"

rocm_key_test_root="$(mktemp -d)"
rocm_key_previous_temp_path="$WSE_NEW_TEMP_PATH"
trap 'rm -rf -- "$rocm_key_test_root"' EXIT
WSE_NEW_TEMP_PATH="$rocm_key_test_root"
WSE_TEST_GPG_CURRENT_LISTING="pub::::
fpr:::::::::${WSE_ROCM_KEY_FINGERPRINT}:
sub::::
fpr:::::::::C367239A86C9B62AF49C921EFA296B056C5BB456:"
WSE_TEST_GPG_LEGACY_LISTING="pub::::
fpr:::::::::${WSE_ROCM_LEGACY_KEY_FINGERPRINT}:"
WSE_TEST_GPG_UNKNOWN_LISTING="pub::::
fpr:::::::::0123456789ABCDEF0123456789ABCDEF01234567:"
WSE_TEST_GPG_MULTIPLE_LISTING="pub::::
fpr:::::::::${WSE_ROCM_KEY_FINGERPRINT}:
pub::::
fpr:::::::::${WSE_ROCM_LEGACY_KEY_FINGERPRINT}:"
printf 'staged current key\n' > "$rocm_key_test_root/staged.gpg"
cp -- "$rocm_key_test_root/staged.gpg" "$rocm_key_test_root/exact.gpg"
printf 'current key in another encoding\n' > "$rocm_key_test_root/current.gpg"
printf 'legacy key\n' > "$rocm_key_test_root/legacy.gpg"
printf 'unknown key\n' > "$rocm_key_test_root/unknown.gpg"
printf 'multiple keys\n' > "$rocm_key_test_root/multiple.gpg"
touch \
  "$rocm_key_test_root/current.asc" \
  "$rocm_key_test_root/legacy.asc" \
  "$rocm_key_test_root/unknown.asc" \
  "$rocm_key_test_root/multiple.asc" \
  "$rocm_key_test_root/failed.asc"
printf 'deb [arch=amd64 signed-by=/etc/apt/keyrings/wse-rocm.gpg] %s stable main\n' \
  "$WSE_ROCM_REPOSITORY_URL" > "$rocm_key_test_root/expected.list"
cp -- "$rocm_key_test_root/expected.list" "$rocm_key_test_root/installed.list"
printf 'unrelated APT source\n' > "$rocm_key_test_root/unrelated.list"

gpg() {
  local key_file=""
  local argument
  for argument in "$@"; do
    key_file="$argument"
  done
  case "$key_file" in
    "$rocm_key_test_root/current.asc"|"$rocm_key_test_root/current.gpg")
      printf '%s\n' "$WSE_TEST_GPG_CURRENT_LISTING"
      ;;
    "$rocm_key_test_root/legacy.asc"|"$rocm_key_test_root/legacy.gpg")
      printf '%s\n' "$WSE_TEST_GPG_LEGACY_LISTING"
      ;;
    "$rocm_key_test_root/unknown.asc"|"$rocm_key_test_root/unknown.gpg")
      printf '%s\n' "$WSE_TEST_GPG_UNKNOWN_LISTING"
      ;;
    "$rocm_key_test_root/multiple.asc"|"$rocm_key_test_root/multiple.gpg")
      printf '%s\n' "$WSE_TEST_GPG_MULTIPLE_LISTING"
      ;;
    "$rocm_key_test_root/failed.asc")
      return 2
      ;;
    *)
      return 2
      ;;
  esac
}

[[ "$(wse_gpg_primary_fingerprint "$rocm_key_test_root/current.asc")" == "$WSE_ROCM_KEY_FINGERPRINT" ]] \
  || wse_fail "ROCm key inspection should extract the primary fingerprint, not a signing subkey"
wse_verify_rocm_signing_key "$rocm_key_test_root/current.asc" >/dev/null 2>&1 \
  || wse_fail "the pinned ROCm primary key should pass verification"
if wse_verify_rocm_signing_key "$rocm_key_test_root/legacy.asc" >/dev/null 2>&1 \
  || wse_verify_rocm_signing_key "$rocm_key_test_root/unknown.asc" >/dev/null 2>&1 \
  || wse_verify_rocm_signing_key "$rocm_key_test_root/multiple.asc" >/dev/null 2>&1 \
  || wse_verify_rocm_signing_key "$rocm_key_test_root/failed.asc" >/dev/null 2>&1; then
  wse_fail "wrong, ambiguous, or unreadable ROCm keys should fail verification"
fi

[[ "$(wse_rocm_keyring_action "$rocm_key_test_root/staged.gpg" \
  "$rocm_key_test_root/missing.gpg" "$rocm_key_test_root/expected.list" \
  "$rocm_key_test_root/missing.list")" == "install" ]] \
  || wse_fail "a missing ROCm keyring should be installed"
[[ "$(wse_rocm_keyring_action "$rocm_key_test_root/staged.gpg" \
  "$rocm_key_test_root/exact.gpg" "$rocm_key_test_root/expected.list" \
  "$rocm_key_test_root/installed.list")" == "keep" ]] \
  || wse_fail "an unchanged ROCm keyring should be preserved"
[[ "$(wse_rocm_keyring_action "$rocm_key_test_root/staged.gpg" \
  "$rocm_key_test_root/current.gpg" "$rocm_key_test_root/expected.list" \
  "$rocm_key_test_root/installed.list")" == "keep" ]] \
  || wse_fail "a keyring with the approved current fingerprint should be preserved"
[[ "$(wse_rocm_keyring_action "$rocm_key_test_root/staged.gpg" \
  "$rocm_key_test_root/legacy.gpg" "$rocm_key_test_root/expected.list" \
  "$rocm_key_test_root/installed.list")" == "replace" ]] \
  || wse_fail "the known legacy keyring should migrate with its matching APT source"
if wse_rocm_keyring_action "$rocm_key_test_root/staged.gpg" \
    "$rocm_key_test_root/legacy.gpg" "$rocm_key_test_root/expected.list" \
    "$rocm_key_test_root/unrelated.list" >/dev/null 2>&1 \
  || wse_rocm_keyring_action "$rocm_key_test_root/staged.gpg" \
    "$rocm_key_test_root/legacy.gpg" "$rocm_key_test_root/expected.list" \
    "$rocm_key_test_root/missing.list" >/dev/null 2>&1 \
  || wse_rocm_keyring_action "$rocm_key_test_root/staged.gpg" \
    "$rocm_key_test_root/unknown.gpg" "$rocm_key_test_root/expected.list" \
    "$rocm_key_test_root/installed.list" >/dev/null 2>&1 \
  || wse_rocm_keyring_action "$rocm_key_test_root/staged.gpg" \
    "$rocm_key_test_root/multiple.gpg" "$rocm_key_test_root/expected.list" \
    "$rocm_key_test_root/installed.list" >/dev/null 2>&1; then
  wse_fail "unknown keys and mismatched or missing legacy source state should fail closed"
fi
unset -f gpg
WSE_NEW_TEMP_PATH="$rocm_key_previous_temp_path"
rm -rf -- "$rocm_key_test_root"
trap - EXIT
wse_pass "ROCm signing keys are pinned, verified, and safely migrated"

WSE_TEST_OS_ID="ubuntu"
WSE_TEST_OS_VERSION="26.04.1"
WSE_TEST_KERNEL="6.14.0-1018-oem"
WSE_TEST_CPU="AMD RYZEN AI MAX+ 395 w/ Radeon 8060S"
WSE_TEST_UID="1000"
WSE_TEST_GPU_ACCESS=true
WSE_TEST_COMMANDS=(sudo apt-get dpkg dpkg-query curl)
WSE_TEST_HOST_STATE_CHECKS=0

wse_get_os_id() { printf '%s' "${WSE_TEST_OS_ID}"; }
wse_get_os_version() { printf '%s' "${WSE_TEST_OS_VERSION}"; }
wse_get_kernel_release() { printf '%s' "${WSE_TEST_KERNEL}"; }
wse_get_cpu_model() { printf '%s' "${WSE_TEST_CPU}"; }
wse_current_uid() { printf '%s' "${WSE_TEST_UID}"; }
wse_has_gpu_access() { [[ "${WSE_TEST_GPU_ACCESS}" == true ]]; }
wse_command_available() {
  case " ${WSE_TEST_COMMANDS[*]} " in
    *" $1 "*) return 0 ;;
    *) return 1 ;;
  esac
}
wse_detect_python_manager() { printf 'proto'; }
wse_check_existing_host_rocm() {
  WSE_TEST_HOST_STATE_CHECKS=$((WSE_TEST_HOST_STATE_CHECKS + 1))
  return 0
}
wse_log() { printf '%s\n' "$3" >&2; }

if preflight_error="$(wse_preflight 2>&1)"; then
  wse_fail "preflight should reject the unsupported running kernel"
fi
[[ "${preflight_error}" == *"7.0"* ]] || wse_fail "kernel preflight should explain the minimum version: ${preflight_error}"
[[ "${WSE_TEST_HOST_STATE_CHECKS}" -eq 0 ]] || wse_fail "kernel preflight should stop before later checks"
wse_pass "unsupported kernel fails preflight before installation checks"

WSE_TEST_KERNEL="7.0.0-1000-oem"
WSE_TEST_OS_ID="debian"
if wse_preflight >/dev/null 2>&1; then
  wse_fail "preflight should reject unsupported operating systems"
fi
[[ "${WSE_TEST_HOST_STATE_CHECKS}" -eq 0 ]] || wse_fail "OS preflight should stop before later checks"

WSE_TEST_OS_ID="ubuntu"
WSE_TEST_OS_VERSION="26.10"
if wse_preflight >/dev/null 2>&1; then
  wse_fail "preflight should reject an unvalidated interim Ubuntu release"
fi
[[ "${WSE_TEST_HOST_STATE_CHECKS}" -eq 0 ]] || wse_fail "unvalidated Ubuntu releases should fail before later checks"

WSE_TEST_OS_VERSION="28.04"
if wse_preflight >/dev/null 2>&1; then
  wse_fail "preflight should reject an unvalidated future Ubuntu LTS release"
fi
[[ "${WSE_TEST_HOST_STATE_CHECKS}" -eq 0 ]] || wse_fail "future Ubuntu LTS releases should fail before later checks"

WSE_TEST_OS_VERSION="26.04.1"
WSE_TEST_CPU="AMD Ryzen AI 9 HX 370"
if wse_preflight >/dev/null 2>&1; then
  wse_fail "preflight should reject an unsupported CPU"
fi
[[ "${WSE_TEST_HOST_STATE_CHECKS}" -eq 0 ]] || wse_fail "CPU preflight should stop before later checks"

WSE_TEST_CPU="AMD RYZEN AI MAX+ 395 w/ Radeon 8060S"
WSE_TEST_GPU_ACCESS=false
if wse_preflight >/dev/null 2>&1; then
  wse_fail "preflight should reject inaccessible GPU devices"
fi
[[ "${WSE_TEST_HOST_STATE_CHECKS}" -eq 0 ]] || wse_fail "GPU preflight should stop before later checks"

WSE_TEST_GPU_ACCESS=true
WSE_TEST_UID="0"
if wse_preflight >/dev/null 2>&1; then
  wse_fail "preflight should reject root execution to preserve user ownership"
fi
[[ "${WSE_TEST_HOST_STATE_CHECKS}" -eq 0 ]] || wse_fail "root preflight should stop before later checks"

WSE_TEST_UID="1000"
if wse_preflight; then
  :
else
  wse_fail "a supported preflight environment should pass"
fi
[[ "${WSE_PYTHON_MANAGER}" == "proto" ]] || wse_fail "preflight should retain the selected Python manager"
wse_pass "supported preflight environment is accepted"

WSE_TEST_COMMANDS=(dpkg-query curl)
WSE_TEST_HOST_STATE_CHECKS=0
wse_load_installed_package_state() {
  WSE_MISSING_OS_PACKAGES=()
  WSE_DPKG_PACKAGE_STATE=""
}
wse_check_existing_host_rocm() {
  WSE_TEST_HOST_STATE_CHECKS=$((WSE_TEST_HOST_STATE_CHECKS + 1))
  WSE_HOST_ROCM_PRESENT=true
  WSE_ROCM_PREFIX="/opt/rocm-10.2.0"
}
if wse_preflight; then
  :
else
  wse_fail "preflight should not require apt-get or sudo when system components are present"
fi
[[ "${WSE_TEST_HOST_STATE_CHECKS}" -eq 1 ]] || wse_fail "reuse preflight should inspect host ROCm once"
wse_pass "preflight does not require sudo when system components are reused"

stage_calls=()
wse_preflight() {
  stage_calls+=(preflight)
  WSE_MISSING_OS_PACKAGES=(cmake)
  WSE_HOST_ROCM_PRESENT=false
}
wse_validate_existing_installations() { stage_calls+=(existing); }
wse_acquire_sudo() { stage_calls+=(sudo); }
wse_install_host_dependencies() { stage_calls+=(host); }
wse_verify_host_rocm() { stage_calls+=(rocm); }
wse_install_managed_python() { stage_calls+=(python); }
wse_install_llama_cpp() { stage_calls+=(llama); }
wse_install_ollama() { stage_calls+=(ollama); }
wse_install_vllm() { stage_calls+=(vllm); }
wse_install_comfyui() { stage_calls+=(comfyui); }
wse_install_sdnext() { stage_calls+=(sdnext); }
wse_report_success() { stage_calls+=(success); }

if wse_run_install_stages; then
  :
else
  wse_fail "all successful installation stages should complete"
fi
[[ "${stage_calls[*]}" == "preflight existing sudo host rocm python llama ollama vllm comfyui sdnext success" ]] \
  || wse_fail "installation stages should run in the validated order"
wse_pass "installation stages run in order"

stage_calls=()
wse_preflight() {
  stage_calls+=(preflight)
  WSE_MISSING_OS_PACKAGES=()
  WSE_HOST_ROCM_PRESENT=true
}
if wse_run_install_stages; then
  :
else
  wse_fail "already-installed host dependencies should not require sudo"
fi
[[ "${stage_calls[*]}" == "preflight existing host rocm python llama ollama vllm comfyui sdnext success" ]] \
  || wse_fail "sudo should be skipped when all system components are already installed"
wse_pass "sudo is skipped when installed system components are reused"

stage_calls=()
wse_preflight() {
  stage_calls+=(preflight)
  WSE_MISSING_OS_PACKAGES=(cmake)
  WSE_HOST_ROCM_PRESENT=false
}
wse_install_vllm() {
  stage_calls+=(vllm)
  return 1
}
if wse_run_install_stages; then
  wse_fail "a failed required app installation should fail the overall workflow"
fi
[[ "${stage_calls[*]}" == "preflight existing sudo host rocm python llama ollama vllm" ]] \
  || wse_fail "a failed required app should stop later installations"
wse_pass "a failed required app stops the workflow"

install_calls=0
wse_install_all() {
  install_calls=$((install_calls + 1))
}

wse_main
[[ "${install_calls}" -eq 1 ]] || wse_fail "no arguments should dispatch to the installer"
wse_pass "no-argument dispatch reaches the installer entry point"

WSE_TEST_COMMANDS+=(apt-get dpkg dpkg-query python3)
WSE_TEST_METADATA_MODE="success"
wse_preflight() { wse_fail "update discovery must not run installer preflight"; }
wse_install_all() { wse_fail "update discovery must not start installation"; }
wse_detect_python_manager() { wse_fail "update discovery must not require a Python manager"; }
update_check_original_dir="$PWD"
update_check_root="$(mktemp -d)"
cd -- "$update_check_root"
trap 'cd -- "$update_check_original_dir"; rm -rf -- "$update_check_root"' EXIT
wse_set_project_paths || wse_fail "the temporary update-check project paths should resolve"
WSE_TEST_INSTALLED_PACKAGE_STATE=""
WSE_TEST_ROCM_PREFIX=""
wse_get_installed_package_state() { printf '%s\n' "$WSE_TEST_INSTALLED_PACKAGE_STATE"; }
wse_detect_rocm_path() { printf '%s' "$WSE_TEST_ROCM_PREFIX"; }
WSE_TEST_COMMANDS+=(proto)
proto() { printf '%s\n' '{"installed":[]}'; }

curl() {
  local request_url="${@: -1}"

  if [[ "${WSE_TEST_METADATA_MODE}" == "fail-vllm" \
    && "${request_url}" == *"/repos/vllm-project/vllm/releases/latest" ]]; then
    printf 'Mock HTTP failure.\n' >&2
    return 22
  fi
  if [[ "${WSE_TEST_METADATA_MODE}" == "fail-rocm" \
    && "${request_url}" == *"/Packages.gz" ]]; then
    printf 'Mock AMD repository failure.\n' >&2
    return 22
  fi

  case "${request_url}" in
    *"/dists/stable/InRelease")
      printf '%s\n' 'Date: Wed, 30 Sep 2026 22:57:36 +0000'
      ;;
    *"/Packages.gz")
      python3 -c 'import gzip,sys; sys.stdout.buffer.write(gzip.compress(sys.stdin.buffer.read()))' <<'PACKAGES'
Package: amdrocm10.1-gfx1151
Version: 10.1.0-3
Architecture: amd64
SHA256: cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc

Package: amdrocm10.1-gfx1151
Version: 10.2.0-1
Architecture: amd64
SHA256: dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd

Package: amdrocm-core-dev10.1-gfx1151
Version: 10.1.0-3
Architecture: amd64
SHA256: eeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeeee

Package: amdrocm-core-dev10.1-gfx1151
Version: 10.2.0-1
Architecture: amd64
SHA256: ffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffff
PACKAGES
      ;;
    "https://www.python.org/ftp/python/")
      printf '%s\n' \
        '<a href="3.12.15/">3.12.15/</a> 30-Sep-2026 22:33' \
        '<a href="3.12.16/">3.12.16/</a> 25-Oct-2026 19:24'
      ;;
    "https://repo.radeon.com/rocm/manylinux/rocm-rel-7.2.1/")
      printf '%s\n' \
        '<a href="torch-2.9.1%2Brocm7.2.1.lw.gitold-cp312-cp312-linux_x86_64.whl">torch old</a> 20-Oct-2026 08:00' \
        '<a href="torch-2.10.0%2Brocm7.2.1.lw.gitnew-cp312-cp312-linux_x86_64.whl">torch new</a> 06-Mar-2026 08:29' \
        '<a href="torchvision-0.24.0%2Brocm7.2.1.gitold-cp312-cp312-linux_x86_64.whl">torchvision old</a> 20-Oct-2026 08:00' \
        '<a href="torchvision-0.25.0%2Brocm7.2.1.gitnew-cp312-cp312-linux_x86_64.whl">torchvision new</a> 06-Mar-2026 09:00' \
        '<a href="triton-3.5.1%2Brocm7.2.1.gitold-cp312-cp312-linux_x86_64.whl">triton old</a> 20-Oct-2026 08:00' \
        '<a href="triton-3.6.0%2Brocm7.2.1.gitnew-cp312-cp312-linux_x86_64.whl">triton new</a> 06-Mar-2026 09:30' \
        '<a href="torchaudio-2.9.0%2Brocm7.2.1.gitold-cp312-cp312-linux_x86_64.whl">torchaudio old</a> 20-Oct-2026 08:00' \
        '<a href="torchaudio-2.10.0%2Brocm7.2.1.gitnew-cp312-cp312-linux_x86_64.whl">torchaudio new</a> 06-Mar-2026 10:00'
      ;;
    *"/repos/ggml-org/llama.cpp/releases/latest")
      if [[ "${WSE_TEST_METADATA_MODE}" == "missing-llama" ]]; then
        printf '%s\n' '{"message":"Not Found"}'
      else
        printf '%s\n' '{"tag_name":"v0.9.0","published_at":"2026-10-28T00:00:00Z","assets":[]}'
      fi
      ;;
    *"/repos/ollama/ollama/releases/latest")
      case "${WSE_TEST_METADATA_MODE}" in
        missing-ollama-asset)
          printf '%s\n' '{"tag_name":"v0.41.0","published_at":"2026-10-28T00:00:00Z","assets":[]}'
          ;;
        missing-ollama-digest)
          printf '%s\n' '{"tag_name":"v0.41.0","published_at":"2026-10-28T00:00:00Z","assets":[{"name":"ollama-linux-amd64-rocm.tar.zst"}]}'
          ;;
        malformed-ollama-digest)
          printf '%s\n' '{"tag_name":"v0.41.0","published_at":"2026-10-28T00:00:00Z","assets":[{"name":"ollama-linux-amd64-rocm.tar.zst","digest":"sha256:not-a-digest"}]}'
          ;;
        *)
          printf '%s\n' '{"tag_name":"v0.41.0","published_at":"2026-10-28T00:00:00Z","assets":[{"name":"ollama-linux-amd64-rocm.tar.zst","digest":"sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"}]}'
          ;;
      esac
      ;;
    *"/repos/vllm-project/vllm/releases/latest")
      printf '%s\n' '{"tag_name":"v0.33.0","published_at":"2026-10-28T00:00:00Z","assets":[]}'
      ;;
    *"/repos/Comfy-Org/ComfyUI/releases/latest")
      printf '%s\n' '{"tag_name":"v0.44.0","published_at":"2026-10-28T00:00:00Z","assets":[]}'
      ;;
    *"/repos/vladmandic/automatic/commits?per_page=1")
      printf '%s\n' '[{"sha":"bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb","commit":{"committer":{"date":"2026-10-28T01:02:03Z"}}}]'
      ;;
    *)
      printf 'Unexpected metadata URL: %s\n' "${request_url}" >&2
      return 2
      ;;
  esac
}

if update_output="$(wse_main --check-updates 2>/dev/null)"; then
  :
else
  wse_fail "--check-updates should succeed when every metadata source responds"
fi
[[ "${update_output}" == $'Component | Installed | Pinned | Candidate | Compatibility\n'* ]] \
  || wse_fail "update report should start with the five requested columns"
[[ "$(awk 'END { print NR }' <<< "$update_output")" -eq 9 ]] \
  || wse_fail "update report should contain one header and eight component rows only"
if ! awk -F'|' 'NF != 5 { exit 1 }' <<< "$update_output"; then
  wse_fail "every update report row should contain exactly five columns"
fi
[[ "${update_output}" == *"ROCm | Not Installed | 10.1.0-3 | 10.2.0-1 | NOT VALIDATED"* ]] \
  || wse_fail "ROCm should distinguish an absent installation from its pin and candidate"
[[ "${update_output}" == *"Python | Not Installed | 3.12.16 | 3.12.16 | NOT VALIDATED (integrity UNKNOWN)"* ]] \
  || wse_fail "Python should distinguish an absent managed version from its pin and candidate"
[[ "${update_output}" == *"Image PyTorch | Not Installed | torch=2.9.1+rocm7.2.1.lw; torchvision=0.24.0+rocm7.2.1; triton=3.5.1+rocm7.2.1; torchaudio=2.9.0+rocm7.2.1 | torch=2.10.0+rocm7.2.1.lw; torchvision=0.25.0+rocm7.2.1; triton=3.6.0+rocm7.2.1; torchaudio=2.10.0+rocm7.2.1 | NOT VALIDATED (integrity UNKNOWN)"* ]] \
  || wse_fail "PyTorch should report absence and keep pinned package versions hash-free"
[[ "${update_output}" == *"llama.cpp | Not Installed | v0.7.0 | v0.9.0 | NOT VALIDATED (integrity UNKNOWN)"* \
  && "${update_output}" == *"Ollama | Not Installed | 0.40.11 | v0.41.0 | NOT VALIDATED"* \
  && "${update_output}" == *"vLLM | Not Installed | 0.32.0+rocm723 | v0.33.0 | NOT VALIDATED (integrity UNKNOWN)"* \
  && "${update_output}" == *"ComfyUI | Not Installed | v0.43.0 | v0.44.0 | NOT VALIDATED (integrity UNKNOWN)"* ]] \
  || wse_fail "application rows should show installation state before pin, candidate, and compatibility"
[[ "${update_output}" == *"SD.Next | Not Installed | approved revision | new branch revision | MANUAL REVIEW"* ]] \
  || wse_fail "SD.Next should describe its candidate without exposing commit identifiers"
for omitted_field in "source=" "date=" "integrity=" "sha256:" "commit " "git-commit-sha"; do
  [[ "${update_output}" != *"${omitted_field}"* ]] \
    || wse_fail "update report should not include ${omitted_field}"
done
if grep -Eq '([[:xdigit:]]{40}|[[:xdigit:]]{64})' <<< "$update_output"; then
  wse_fail "update report should not expose raw commit or checksum hashes"
fi
wse_pass "--check-updates prints component, installed version, pin, candidate, and compatibility"

WSE_TEST_INSTALLED_PACKAGE_STATE=$'amdrocm10.2-gfx1151:amd64\t10.2.0-1\tinstalled'
WSE_TEST_ROCM_PREFIX="/opt/rocm-10.2"
WSE_TEST_COMMANDS+=(proto)
proto() {
  [[ "$*" == "versions python --installed --json" ]] \
    || wse_fail "installed Python inspection should query only the selected manager"
  printf '%s\n' '{"installed":[{"version":"3.11.9"},{"version":"3.12.16"}]}'
}
wse_command_available proto || wse_fail "the mock proto manager should be available to update discovery"
[[ "$(wse_query_installed_python_versions proto)" == $'3.11.9\n3.12.16' ]] \
  || wse_fail "the manager parser should return the installed versions"
wse_inspect_installed_python
[[ "${WSE_UPDATE_INSTALLED_VERSION[Python]}" == "3.11.9, 3.12.16" ]] \
  || wse_fail "the optional Python probe should collect manager versions (got ${WSE_UPDATE_INSTALLED_VERSION[Python]:-unset}; commands: ${WSE_TEST_COMMANDS[*]})"
if installed_versions_output="$(wse_main --check-updates 2>&1)"; then
  :
else
  wse_fail "readable installed host and manager versions should keep update discovery successful"
fi
[[ "${installed_versions_output}" == *"ROCm | 10.2.0-1 | 10.1.0-3 | 10.2.0-1 | NOT VALIDATED"* ]] \
  || wse_fail "ROCm should show the installed package version separately from its pin"
[[ "${installed_versions_output}" == *"Python | 3.11.9, 3.12.16 | 3.12.16 | 3.12.16 | NOT VALIDATED"* ]] \
  || wse_fail "Python should report all installed versions from the selected manager: ${installed_versions_output}"
wse_pass "installed ROCm and managed Python versions are reported independently of pins"

WSE_TEST_COMMANDS=(apt-get dpkg python3 curl proto)
if uninspectable_output="$(wse_main --check-updates 2>&1)"; then
  wse_fail "an unavailable installed-package query should make installed state incomplete"
fi
[[ "${uninspectable_output}" == *"ROCm | UNKNOWN | 10.1.0-3 | 10.2.0-1 | NOT VALIDATED"* ]] \
  || wse_fail "an unavailable package query should report ROCm as unknown, not absent"
WSE_TEST_COMMANDS+=(dpkg-query)
wse_pass "unavailable installed package inspection is reported as unknown"

proto() { return 7; }
if manager_failure_output="$(wse_main --check-updates 2>&1)"; then
  wse_fail "a failed optional Python-manager query should make installed state incomplete"
fi
[[ "${manager_failure_output}" == *"Python | UNKNOWN | 3.12.16 | 3.12.16 | NOT VALIDATED"* ]] \
  || wse_fail "a failed manager query should report Python as unknown, not absent"
proto() {
  printf '%s\n' '{"installed":[{"version":"3.11.9"},{"version":"3.12.16"}]}'
}
wse_pass "failed optional Python-manager inspection is reported as unknown"

WSE_TEST_COMMANDS=(apt-get dpkg dpkg-query python3 curl)
if no_manager_output="$(wse_main --check-updates 2>&1)"; then
  wse_fail "a missing Python manager should make installed Python state incomplete"
fi
[[ "${no_manager_output}" == *"Python | UNKNOWN | 3.12.16 | 3.12.16 | NOT VALIDATED (integrity UNKNOWN)"* ]] \
  || wse_fail "a missing Python manager should be reported as unknown, not absent"
[[ "${no_manager_output}" == *"Installed version for Python is unknown"* ]] \
  || wse_fail "a missing Python manager should explain the unknown installed state"
WSE_TEST_COMMANDS=(apt-get dpkg dpkg-query python3 curl proto)
wse_pass "a missing Python manager is reported as unknown without installing a manager"

[[ "$(wse_extract_display_version 'llama.cpp version: 0.8.1 (commit 0123456789abcdef)')" == "0.8.1" ]] \
  || wse_fail "application version extraction should omit commit identifiers"
[[ "$(wse_clean_display_version '2.9.1+rocm7.2.1.lw.gitdeadbeef')" == "2.9.1+rocm7.2.1.lw" ]] \
  || wse_fail "PyTorch versions should omit embedded build hashes"
if wse_clean_display_version "2.9.1+deadbeef" >/dev/null; then
  wse_fail "unlabelled hash-like version metadata should not be displayed"
fi
wse_pass "installed version labels omit commit and build hashes"

WSE_TEST_METADATA_MODE="fail-rocm"
if unknown_output="$(wse_main --check-updates 2>&1)"; then
  wse_fail "a failed AMD package index request should make the update check incomplete"
fi
[[ "${unknown_output}" == *"ROCm | 10.2.0-1 | 10.1.0-3 | UNKNOWN | UNKNOWN"* ]] \
  || wse_fail "a failed AMD package index request should be reported as unknown"
wse_pass "failed AMD runtime metadata is reported as unknown"

WSE_TEST_METADATA_MODE="fail-vllm"
if unknown_output="$(wse_main --check-updates 2>&1)"; then
  wse_fail "a failed metadata request should make the update check incomplete"
fi
[[ "${unknown_output}" == *"vLLM | Not Installed | 0.32.0+rocm723 | UNKNOWN | UNKNOWN"* ]] \
  || wse_fail "a failed metadata request should be reported as unknown"
wse_pass "failed upstream metadata is reported as unknown"

WSE_TEST_METADATA_MODE="missing-llama"
if unknown_output="$(wse_main --check-updates 2>&1)"; then
  wse_fail "incomplete metadata should make the update check incomplete"
fi
[[ "${unknown_output}" == *"llama.cpp | Not Installed | v0.7.0 | UNKNOWN | UNKNOWN"* ]] \
  || wse_fail "incomplete upstream metadata should be reported as unknown"
wse_pass "incomplete upstream metadata is reported as unknown"

WSE_TEST_METADATA_MODE="missing-ollama-digest"
if update_output="$(wse_main --check-updates 2>&1)"; then
  :
else
  wse_fail "a candidate asset without a published digest should keep check mode successful"
fi
[[ "${update_output}" == *"Ollama | Not Installed | 0.40.11 | v0.41.0 | NOT VALIDATED (integrity UNKNOWN)"* ]] \
  || wse_fail "a missing candidate digest should be UNKNOWN integrity"
[[ "${update_output}" == *"integrity UNKNOWN"* && "${update_output}" != *"sha256:"* \
  && "${update_output}" != *"integrity="* ]] \
  || wse_fail "a missing candidate digest should explain UNKNOWN integrity without displaying digest details"
wse_pass "a missing candidate digest is UNKNOWN integrity with a diagnostic and no digest display"

WSE_TEST_METADATA_MODE="missing-ollama-asset"
if update_output="$(wse_main --check-updates 2>/dev/null)"; then
  :
else
  wse_fail "a release without the expected asset should keep check mode successful"
fi
[[ "${update_output}" == *"Ollama | Not Installed | 0.40.11 | v0.41.0 | NOT VALIDATED (integrity UNKNOWN)"* ]] \
  || wse_fail "a release without the expected asset should report candidate integrity as UNKNOWN"
wse_pass "a release without the expected asset reports candidate integrity as UNKNOWN"

WSE_TEST_METADATA_MODE="malformed-ollama-digest"
if malformed_digest_output="$(wse_main --check-updates 2>&1)"; then
  wse_fail "a malformed candidate digest should be a discovery failure"
fi
[[ "${malformed_digest_output}" == *"Ollama | Not Installed | 0.40.11 | UNKNOWN | UNKNOWN"* ]] \
  || wse_fail "a malformed candidate digest should be reported as an unknown candidate"
wse_pass "a malformed candidate digest is a discovery failure"

WSE_TEST_METADATA_MODE="success"
WSE_TEST_INSTALLED_PACKAGE_STATE=""
WSE_TEST_ROCM_PREFIX=""
WSE_TEST_GIT_HEAD_MODE=pinned
WSE_TEST_MISSING_PYTORCH_PACKAGE=""
mkdir -p -- "${WSE_COMFYUI_DIR}/venv/bin" "${WSE_SDNEXT_DIR}/venv/bin"
printf 'print("ComfyUI")\n' > "${WSE_COMFYUI_DIR}/main.py"
printf 'stub\n' > "${WSE_COMFYUI_DIR}/venv/bin/python"
printf 'stub\n' > "${WSE_SDNEXT_DIR}/webui.sh"
printf 'stub\n' > "${WSE_SDNEXT_DIR}/venv/bin/python"
chmod +x -- \
  "${WSE_COMFYUI_DIR}/venv/bin/python" \
  "${WSE_SDNEXT_DIR}/webui.sh" "${WSE_SDNEXT_DIR}/venv/bin/python"
WSE_TEST_GIT_CALL_LOG="${update_check_root}/git-calls.log"
: > "${WSE_TEST_GIT_CALL_LOG}"
git() {
  printf '%s\n' "$*" >> "${WSE_TEST_GIT_CALL_LOG}"
  if (($# == 4)) && [[ "$1" == "-C" && "$3" == "rev-parse" && "$4" == "--show-prefix" ]]; then
    case "$2" in
      "$WSE_LLAMA_CPP_DIR"|"$WSE_COMFYUI_DIR"|"$WSE_SDNEXT_DIR") printf '' ;;
      *) command git "$@" ;;
    esac
  elif (($# == 4)) && [[ "$1" == "-C" && "$3" == "rev-parse" && "$4" == "HEAD" ]]; then
    local head_commit
    [[ "${WSE_TEST_GIT_HEAD_MODE}" != failure ]] || return 1
    case "$2" in
      "$WSE_LLAMA_CPP_DIR") head_commit="$WSE_LLAMA_CPP_COMMIT" ;;
      "$WSE_COMFYUI_DIR") head_commit="$WSE_COMFYUI_COMMIT" ;;
      "$WSE_SDNEXT_DIR") head_commit="$WSE_SDNEXT_COMMIT" ;;
      *) return 1 ;;
    esac
    if [[ "${WSE_TEST_GIT_HEAD_MODE}" == mismatch ]]; then
      head_commit="$(printf '%040d' 0)"
    fi
    printf '%s\n' "$head_commit"
  else
    command git "$@"
  fi
}
wse_get_python_package_version() {
  local python_binary="$1"
  local package="$2"

  if [[ "$python_binary" == "${WSE_COMFYUI_DIR}/venv/bin/python" ]]; then
    if [[ "$package" == "$WSE_TEST_MISSING_PYTORCH_PACKAGE" ]]; then
      printf '__missing__\n'
      return 0
    fi
    case "$package" in
      torch) printf '2.9.1+rocm7.2.1.lw.gitdeadbeef\n' ;;
      torchvision) printf '0.24.0+rocm7.2.1.gitdeadbeef\n' ;;
      triton) printf '3.5.1+rocm7.2.1.gita272dfa8\n' ;;
      torchaudio) printf '2.9.0+rocm7.2.1.gite3c6ee2b\n' ;;
      *) return 1 ;;
    esac
  elif [[ "$python_binary" == "${WSE_SDNEXT_DIR}/venv/bin/python" ]]; then
    case "$package" in
      torch) printf '2.10.0+rocm7.2.1.lw.gitdeadbeef\n' ;;
      torchvision) printf '0.25.0+rocm7.2.1.gitdeadbeef\n' ;;
      triton) printf '3.6.0+rocm7.2.1.gita272dfa8\n' ;;
      torchaudio) printf '2.10.0+rocm7.2.1.gite3c6ee2b\n' ;;
      *) return 1 ;;
    esac
  else
    return 1
  fi
}
mkdir -p -- "$WSE_LLAMA_CPP_DIR" "${WSE_BUILD_DIR}/llama.cpp/bin"
printf 'stub\n' > "${WSE_BUILD_DIR}/llama.cpp/bin/llama-cli"
chmod +x -- "${WSE_BUILD_DIR}/llama.cpp/bin/llama-cli"
if installed_app_output="$(wse_main --check-updates 2>&1)"; then
  :
else
  wse_fail "complete project-local application and PyTorch states should be reportable"
fi
[[ "${installed_app_output}" == *"llama.cpp | v0.7.0 | v0.7.0 | v0.9.0 | NOT VALIDATED (integrity UNKNOWN)"* ]] \
  || wse_fail "llama.cpp HEAD at the approved commit should show the approved tag: ${installed_app_output}"
[[ "${installed_app_output}" == *"ComfyUI | v0.43.0 | v0.43.0 | v0.44.0 | NOT VALIDATED (integrity UNKNOWN)"* ]] \
  || wse_fail "ComfyUI HEAD at the approved commit should show the approved tag: ${installed_app_output}"
[[ "${installed_app_output}" == *"SD.Next | approved revision | approved revision | new branch revision | MANUAL REVIEW"* ]] \
  || wse_fail "SD.Next HEAD at the approved commit should show approved revision without exposing commit IDs"
[[ "${installed_app_output}" == *"Image PyTorch | ComfyUI=torch=2.9.1+rocm7.2.1.lw; torchvision=0.24.0+rocm7.2.1; triton=3.5.1+rocm7.2.1; torchaudio=2.9.0+rocm7.2.1; SD.Next=torch=2.10.0+rocm7.2.1.lw; torchvision=0.25.0+rocm7.2.1; triton=3.6.0+rocm7.2.1; torchaudio=2.10.0+rocm7.2.1 |"* ]] \
  || wse_fail "image PyTorch should keep differing app-local versions distinct and remove build hashes"
[[ "${installed_app_output}" != *".git"* && "${installed_app_output}" != *"deadbeef"* ]] \
  || wse_fail "the human-facing installed report should not expose PyTorch build hashes"
for pinned_commit in "$WSE_LLAMA_CPP_COMMIT" "$WSE_COMFYUI_COMMIT" "$WSE_SDNEXT_COMMIT"; do
  [[ "${installed_app_output}" != *"${pinned_commit}"* ]] \
    || wse_fail "the installed-state report should not expose approved commit identifiers"
done
if grep -q -- 'describe' "${WSE_TEST_GIT_CALL_LOG}"; then
  wse_fail "installed-state discovery must not run git describe"
fi
grep -q -- '-C .* rev-parse HEAD' "${WSE_TEST_GIT_CALL_LOG}" \
  || wse_fail "installed-state discovery should derive labels from local git HEAD"
wse_pass "installed llama.cpp, ComfyUI, SD.Next, and PyTorch states are labelled from HEAD without hashes"

: > "${WSE_COMFYUI_DIR}/main.py"
if empty_comfyui_report="$(wse_main --check-updates 2>&1)"; then
  wse_fail "an empty ComfyUI entrypoint should make installed-state reporting incomplete"
fi
[[ "$empty_comfyui_report" == *"entrypoint is empty"* ]] \
  || wse_fail "installed-state reporting should diagnose an empty ComfyUI entrypoint"
printf 'print("ComfyUI")\n' > "${WSE_COMFYUI_DIR}/main.py"
wse_pass "update discovery rejects an empty ComfyUI entrypoint"

nested_git_root="${update_check_root}/parent-repository"
nested_app_dir="${nested_git_root}/local-ai-setup/comfyui"
mkdir -p -- "$nested_app_dir"
command git -C "$nested_git_root" init --quiet
command git -C "$nested_git_root" \
  -c user.name="Installer Test" \
  -c user.email="installer-test@example.invalid" \
  commit --allow-empty --quiet -m "test parent repository"
nested_parent_commit="$(command git -C "$nested_git_root" rev-parse HEAD)"
if ! (
  unset -f git
  WSE_APP_LABEL="UNKNOWN"
  WSE_APP_LABEL_REASON=""
  wse_resolve_git_app_label "$nested_app_dir" "$nested_parent_commit" "v0.43.0"
  [[ "$WSE_APP_LABEL" == "UNKNOWN" \
    && "$WSE_APP_LABEL_REASON" == *"not the application repository root"* ]]
); then
  wse_fail "a parent project's Git HEAD must not be used as the app's installed label"
fi
if nested_checkout_error="$(
  unset -f git
  wse_validate_git_checkout "$nested_app_dir" "$nested_parent_commit" "ComfyUI" 2>&1
)"; then
  wse_fail "a directory nested in the parent project must not validate as a ComfyUI checkout"
fi
[[ "$nested_checkout_error" == *"inside another Git repository"* && -d "$nested_app_dir" ]] \
  || wse_fail "a nested Git path should fail without changing the app directory"
wse_pass "Git checkout validation and labels require the application repository root"


WSE_TEST_MISSING_PYTORCH_PACKAGE="torchaudio"
if partial_torch_output="$(wse_main --check-updates 2>&1)"; then
  wse_fail "a partial app-local PyTorch package set should make installed state incomplete"
fi
[[ "${partial_torch_output}" == *"Image PyTorch | ComfyUI=UNKNOWN; SD.Next=torch=2.10.0+rocm7.2.1.lw;"* ]] \
  || wse_fail "a partial PyTorch package set should be unknown without hiding the other app environment"
WSE_TEST_MISSING_PYTORCH_PACKAGE=""
wse_pass "partial image PyTorch state is reported as unknown per environment"

WSE_TEST_GIT_HEAD_MODE=mismatch
if mismatch_app_output="$(wse_main --check-updates 2>&1)"; then
  wse_fail "a HEAD that differs from the approved commit should make installed state incomplete"
fi
[[ "${mismatch_app_output}" == *"llama.cpp | UNKNOWN | v0.7.0 | v0.9.0 | NOT VALIDATED (integrity UNKNOWN)"* \
  && "${mismatch_app_output}" == *"ComfyUI | UNKNOWN | v0.43.0 | v0.44.0 | NOT VALIDATED (integrity UNKNOWN)"* \
  && "${mismatch_app_output}" == *"SD.Next | UNKNOWN | approved revision | new branch revision | MANUAL REVIEW"* ]] \
  || wse_fail "a HEAD that differs from the approved commit should be UNKNOWN: ${mismatch_app_output}"
[[ "${mismatch_app_output}" != *"${WSE_COMFYUI_COMMIT}"* \
  && "${mismatch_app_output}" != *"$(printf '%040d' 0)"* ]] \
  || wse_fail "a commit mismatch diagnostic should not expose any commit identifier"
wse_pass "a local HEAD that differs from the approved commit is UNKNOWN without exposing commits"

WSE_TEST_GIT_HEAD_MODE=failure
if unreadable_head_output="$(wse_main --check-updates 2>&1)"; then
  wse_fail "an unreadable local HEAD should make installed state incomplete"
fi
[[ "${unreadable_head_output}" == *"ComfyUI | UNKNOWN | v0.43.0 | v0.44.0 | NOT VALIDATED (integrity UNKNOWN)"* ]] \
  || wse_fail "an unreadable local HEAD should be UNKNOWN, not a commit ID or Not Installed"
[[ "${unreadable_head_output}" != *"deadbeef"* \
  && ! "${unreadable_head_output}" =~ [[:xdigit:]]{40} ]] \
  || wse_fail "unreadable HEAD output should not expose a build or commit hash"
WSE_TEST_GIT_HEAD_MODE=pinned
wse_pass "an unreadable local HEAD is reported as UNKNOWN without displaying hashes"


mkdir -p -- "$WSE_OLLAMA_DIR"
if partial_app_output="$(wse_main --check-updates 2>&1)"; then
  wse_fail "a partial local application should make installed-state reporting incomplete"
fi
[[ "${partial_app_output}" == *"Ollama | UNKNOWN | 0.40.11 | v0.41.0 | NOT VALIDATED"* ]] \
  || wse_fail "partial application state should be UNKNOWN rather than Not Installed"
wse_pass "partial application state is never misreported as absent"

mv -- "$WSE_INSTALL_ROOT" "${update_check_root}/external-install"
ln -s -- "${update_check_root}/external-install" "$WSE_INSTALL_ROOT"
if wse_get_local_app_report_state "ComfyUI" >/dev/null 2>&1 \
  || wse_get_image_pytorch_environment_version "ComfyUI" "$WSE_COMFYUI_DIR" >/dev/null 2>&1; then
  wse_fail "update discovery should not follow a symlinked local install root"
fi
rm -- "$WSE_INSTALL_ROOT"
mv -- "${update_check_root}/external-install" "$WSE_INSTALL_ROOT"
wse_pass "installed-state inspection does not follow a project install-root symlink"

cd -- "$update_check_original_dir"
rm -rf -- "$update_check_root"
trap - EXIT
