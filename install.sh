#!/usr/bin/env bash
# Local AI setup installer for Ubuntu 26.04 LTS on AMD Ryzen AI Max+ 395.
#
# Usage:
#   ./install.sh
#   ./install.sh --help
#   ./install.sh --check-updates
#   cd /path/to/target-project
#   curl -fsSL https://raw.githubusercontent.com/mkgask/MyAISetup/main/install.sh | bash
#   curl -fsSL https://raw.githubusercontent.com/mkgask/MyAISetup/main/install.sh | bash -s -- --check-updates
#
# Run the curl command from the project directory intended for local app installs.
# With no arguments, the complete one-shot installation is run.
# Existing components are preserved regardless of version; applicable checks still run.
# --check-updates reports installed state and upstream metadata; it never installs or approves candidates.
set -Eeuo pipefail

readonly WSE_ROCM_VERSION="10.1.0"
readonly WSE_ROCM_PACKAGE_VERSION="10.1.0-3"
readonly WSE_ROCM_RUNTIME_PACKAGE="amdrocm10.1-gfx1151"
readonly WSE_ROCM_DEV_PACKAGE="amdrocm-core-dev10.1-gfx1151"
readonly WSE_ROCM_KEY_FINGERPRINT="D0F004A0025A1145C7807FCD0701EAC4D5E02107"
readonly WSE_ROCM_LEGACY_KEY_FINGERPRINT="CA8BB4727A47B4D09B4EE8969386B48A1A693C5C"
readonly WSE_ROCM_KEY_URL="https://keyserver.ubuntu.com/pks/lookup?op=get&search=0x${WSE_ROCM_KEY_FINGERPRINT}"
readonly WSE_ROCM_REPOSITORY_URL="https://stable.repo.amd.com/rocm/core/packages/ubuntu2604/"
readonly WSE_ROCM_INRELEASE_URL="${WSE_ROCM_REPOSITORY_URL}dists/stable/InRelease"
readonly WSE_ROCM_PACKAGES_URL="${WSE_ROCM_REPOSITORY_URL}dists/stable/main/binary-amd64/Packages.gz"
readonly WSE_PYTHON_VERSION="3.12.16"
readonly WSE_PYTHON_RELEASE_INDEX_URL="https://www.python.org/ftp/python/"
readonly WSE_LLAMA_CPP_VERSION="v0.7.0"
readonly WSE_LLAMA_CPP_COMMIT="620d2225cc436ab0b001e3200e590e3b286ef9ab"
readonly WSE_OLLAMA_VERSION="0.40.11"
readonly WSE_OLLAMA_BASE_ARCHIVE_NAME="ollama-linux-amd64.tar.zst"
readonly WSE_OLLAMA_BASE_SHA256="7bedab90dd122661be78798e9f0edf37fccf0cccf2699d2c58ea1a3afdc04b6d"
readonly WSE_OLLAMA_BASE_ARCHIVE_URL="https://github.com/ollama/ollama/releases/download/v${WSE_OLLAMA_VERSION}/${WSE_OLLAMA_BASE_ARCHIVE_NAME}"
readonly WSE_OLLAMA_ROCM_ARCHIVE_NAME="ollama-linux-amd64-rocm.tar.zst"
readonly WSE_OLLAMA_ROCM_SHA256="0e45493c905b781108cdce1986dfcdb629b29c829f326ded12fc4abde1299d8e"
readonly WSE_OLLAMA_ROCM_ARCHIVE_URL="https://github.com/ollama/ollama/releases/download/v${WSE_OLLAMA_VERSION}/${WSE_OLLAMA_ROCM_ARCHIVE_NAME}"
readonly WSE_VLLM_VERSION="0.32.0+rocm723"
readonly WSE_VLLM_COMMIT="5df63a7203cdb9328d824a27b682e77c7b9928be"
readonly WSE_VLLM_TORCH_VERSION="2.13.0+git733fca1"
readonly WSE_VLLM_TRITON_VERSION="3.8.0+git669b31ac"
readonly WSE_VLLM_TORCHVISION_VERSION="0.28.0+8fb8771"
readonly WSE_VLLM_OPENMPI_VERSION="4.1.8"
readonly WSE_VLLM_OPENMPI_ARCHIVE_NAME="openmpi-${WSE_VLLM_OPENMPI_VERSION}.tar.bz2"
readonly WSE_VLLM_OPENMPI_SHA256="466f68e3132a1dc02710cc2011fafced8336d98359fa2dae4dddcfd5719f12a9"
readonly WSE_VLLM_OPENMPI_ARCHIVE_URL="https://download.open-mpi.org/release/open-mpi/v4.1/${WSE_VLLM_OPENMPI_ARCHIVE_NAME}"
readonly WSE_COMFYUI_VERSION="v0.43.0"
readonly WSE_COMFYUI_COMMIT="426f5eea52a7ece1dd599fff4cb6cd1f352ddd24"
readonly WSE_SDNEXT_COMMIT="936d0d84b8f72c4467f5b100b3f0970643c0d78d"
readonly WSE_IMAGE_TORCH_VERSION="2.9.1+rocm7.2.1.lw.gitff65f5bc"
readonly WSE_IMAGE_TORCHVISION_VERSION="0.24.0+rocm7.2.1.gitb919bd0c"
readonly WSE_IMAGE_TRITON_VERSION="3.5.1+rocm7.2.1.gita272dfa8"
readonly WSE_IMAGE_TORCHAUDIO_VERSION="2.9.0+rocm7.2.1.gite3c6ee2b"
readonly WSE_IMAGE_ROCM_RELEASE="7.2.1"
readonly WSE_IMAGE_WHEEL_INDEX_URL="https://repo.radeon.com/rocm/manylinux/rocm-rel-${WSE_IMAGE_ROCM_RELEASE}/"
readonly WSE_VLLM_WHEEL_INDEX="https://wheels.vllm.ai/rocm/5df63a7203cdb9328d824a27b682e77c7b9928be/rocm723"
readonly WSE_LLAMA_CPP_REPOSITORY="https://github.com/ggml-org/llama.cpp.git"
readonly WSE_COMFYUI_REPOSITORY="https://github.com/Comfy-Org/ComfyUI.git"
readonly WSE_SDNEXT_REPOSITORY="https://github.com/vladmandic/automatic.git"
readonly -a WSE_OS_PACKAGES=(
  ca-certificates
  cmake
  curl
  git
  gnupg
  build-essential
  libbz2-dev
  libexpat1-dev
  libffi-dev
  libgdbm-dev
  liblzma-dev
  libncurses-dev
  libnuma-dev
  libreadline-dev
  libsqlite3-dev
  libssl-dev
  ninja-build
  pkg-config
  python3
  python3-venv
  tk-dev
  uuid-dev
  zlib1g-dev
  zstd
)

WSE_PROJECT_DIR=""
WSE_INSTALL_ROOT=""
WSE_CACHE_DIR=""
WSE_BUILD_DIR=""
WSE_LOG_DIR=""
WSE_LLAMA_CPP_DIR=""
WSE_OLLAMA_DIR=""
WSE_VLLM_DIR=""
WSE_VLLM_MPI_PARENT=""
WSE_VLLM_MPI_DIR=""
WSE_VLLM_MPI_MODE=""
WSE_VLLM_ENV_HELPER=""
WSE_COMFYUI_DIR=""
WSE_SDNEXT_DIR=""
WSE_PYTHON_MANAGER=""
WSE_SELECTED_PYTHON_VERSION=""
WSE_PREFLIGHT_KERNEL=""
WSE_DPKG_PACKAGE_STATE=""
WSE_HOST_ROCM_PRESENT=false
WSE_ROCM_PREFIX=""
WSE_SYSTEM_LOG_FILE=""
WSE_OPERATION_LOG_FILE=""
WSE_NEW_TEMP_PATH=""
WSE_LOG_ROTATION="${WSE_LOG_ROTATION:-true}"
declare -a WSE_TEMP_DIRS=()
declare -a WSE_BACKGROUND_PIDS=()
declare -a WSE_MISSING_OS_PACKAGES=()
declare -A WSE_DPKG_PACKAGE_STATUS=()
declare -A WSE_DPKG_PACKAGE_VERSION=()
declare -A WSE_UPDATE_INSTALLED_VERSION=()
WSE_EXISTING_LLAMA_CPP=false
WSE_EXISTING_OLLAMA=false
WSE_EXISTING_VLLM=false
WSE_EXISTING_COMFYUI=false
WSE_EXISTING_SDNEXT=false

# Print the supported no-argument and help-only command forms.
wse_print_usage() {
  cat <<'USAGE'
Usage: install.sh [--help|--check-updates]

With no arguments, run the complete local AI setup in the current project directory.
Existing components are preserved regardless of version; applicable checks still run.
  --help            Display this usage information.
  --check-updates Report installed versions, pins, upstream candidates, and compatibility.

Installation targets Ubuntu 26.04 LTS on AMD Ryzen AI Max+ 395 only. Update discovery
does not inspect or require the target CPU, GPU, or kernel.
Update discovery requires curl and system Python 3, but does not run hardware preflight,
require sudo or a Python manager, install candidates, or modify approved pins.
Installed-state inspection is limited to the configured system and project-local targets;
uninspectable or unidentified installed versions are reported as UNKNOWN.
It also uses dpkg to compare versions from AMD's Debian package metadata.

Environment:
  WSE_LOG_ROTATION=false  Disable automatic log retention cleanup.
USAGE
}

# Keep console and file records consistent with the project logging contract.
wse_write_log_record() {
  local channel="$1"
  local level="$2"
  local module="$3"
  local message="$4"
  local timestamp
  local record
  local destination=""

  timestamp="$(date '+%Y-%m-%d %H:%M:%S%z')" || return 1
  record="[$timestamp] [$level] [$module] $message"

  case "$level" in
    "❌️ERROR"|"⚠️WARNING") printf '%s\n' "$record" >&2 ;;
    *) printf '%s\n' "$record" ;;
  esac

  case "$channel" in
    system) destination="$WSE_SYSTEM_LOG_FILE" ;;
    operation) destination="$WSE_OPERATION_LOG_FILE" ;;
    *)
      printf 'Error: unsupported log channel: %s\n' "$channel" >&2
      return 1
      ;;
  esac

  if [[ -n "$destination" ]] && ! printf '%s\n' "$record" >> "$destination"; then
    printf 'Error: unable to write log file: %s\n' "$destination" >&2
    return 1
  fi
}

# Send diagnostics to the console and the system log, never the operation log.
wse_log() {
  wse_write_log_record system "$1" "$2" "$3"
}

# Record only user-visible operation outcomes in the operation log.
wse_log_user() {
  wse_write_log_record operation "$1" "$2" "$3"
}

# Give expected failures a visible diagnostic in both the console and system log.
wse_report_error() {
  wse_log "❌️ERROR" "installer" "$1"
}

# Generate a five-character lowercase alphanumeric identifier without external RNGs.
wse_random_log_id() {
  local bytes
  local byte
  local alphabet="0123456789abcdefghijklmnopqrstuvwxyz"
  local identifier=""
  local -a octets=()

  bytes="$(od -An -N5 -tu1 /dev/urandom)" || return 1
  read -r -a octets <<< "$bytes"
  for byte in "${octets[@]}"; do
    identifier+="${alphabet:$((byte % 36)):1}"
  done
  [[ "${#identifier}" -eq 5 ]] || return 1
  printf '%s' "$identifier"
}

# Create a unique dated file for a single log channel.
wse_create_log_file() {
  local prefix="$1"
  local attempt
  local candidate
  local identifier

  for ((attempt = 0; attempt < 20; attempt += 1)); do
    identifier="$(wse_random_log_id)" || return 1
    candidate="${WSE_LOG_DIR}/${prefix}-$(date '+%Y%m%d')-${identifier}.log"
    if (umask 077; set -o noclobber; : > "$candidate") 2>/dev/null; then
      printf '%s' "$candidate"
      return 0
    fi
  done

  printf 'Error: unable to allocate a unique %s log file.\n' "$prefix" >&2
  return 1
}

# Retain at most 1,024 current log files and remove files older than 30 days.
wse_prune_logs() {
  local count

  find "$WSE_LOG_DIR" -maxdepth 1 -type f \
    -regextype posix-extended \
    -regex '.*/(sys|op)-[0-9]{8}-[a-z0-9]{5}\.log' \
    -mtime +30 -delete || return 1

  count="$(find "$WSE_LOG_DIR" -maxdepth 1 -type f \
    -regextype posix-extended \
    -regex '.*/(sys|op)-[0-9]{8}-[a-z0-9]{5}\.log' \
    -printf '.' | wc -c)" || return 1
  if ((count > 1024)); then
    find "$WSE_LOG_DIR" -maxdepth 1 -type f \
      -regextype posix-extended \
      -regex '.*/(sys|op)-[0-9]{8}-[a-z0-9]{5}\.log' \
      -printf '%T@ %p\n' \
      | sort -rn \
      | awk 'NR > 1024 { sub(/^[^ ]+ /, ""); print }' \
      | while IFS= read -r old_log; do
          [[ -n "$old_log" ]] || continue
          rm -f -- "$old_log" || exit 1
        done || return 1
  fi
}

# Initialize log files only after the invoking project path has passed validation.
wse_initialize_logs() {
  if [[ "$WSE_LOG_ROTATION" != "true" && "$WSE_LOG_ROTATION" != "false" ]]; then
    wse_report_error "WSE_LOG_ROTATION must be true or false."
    return 1
  fi
  mkdir -p -- "$WSE_LOG_DIR" || {
    wse_report_error "Unable to create the log directory: $WSE_LOG_DIR"
    return 1
  }
  if [[ "$WSE_LOG_ROTATION" == "true" ]] && ! wse_prune_logs; then
    wse_report_error "Unable to apply log retention in: $WSE_LOG_DIR"
    return 1
  fi

  WSE_SYSTEM_LOG_FILE="$(wse_create_log_file sys)" || {
    wse_report_error "Unable to initialize the system log."
    return 1
  }
  WSE_OPERATION_LOG_FILE="$(wse_create_log_file op)" || {
    wse_report_error "Unable to initialize the operation log."
    return 1
  }
  if [[ "$WSE_LOG_ROTATION" == "true" ]] && ! wse_prune_logs; then
    wse_report_error "Unable to enforce the log-count limit in: $WSE_LOG_DIR"
    return 1
  fi
}

# Resolve all generated files beneath the current physical project directory.
wse_set_project_paths() {
  WSE_PROJECT_DIR="$(pwd -P)" || return 1
  WSE_INSTALL_ROOT="${WSE_PROJECT_DIR}/local-ai-setup"
  WSE_CACHE_DIR="${WSE_INSTALL_ROOT}/cache"
  WSE_BUILD_DIR="${WSE_INSTALL_ROOT}/build"
  WSE_LOG_DIR="${WSE_INSTALL_ROOT}/logs"
  WSE_LLAMA_CPP_DIR="${WSE_INSTALL_ROOT}/llama.cpp"
  WSE_OLLAMA_DIR="${WSE_INSTALL_ROOT}/ollama"
  WSE_VLLM_DIR="${WSE_INSTALL_ROOT}/vllm"
  WSE_VLLM_MPI_PARENT="${WSE_INSTALL_ROOT}/runtimes"
  WSE_VLLM_MPI_DIR="${WSE_VLLM_MPI_PARENT}/vllm-openmpi"
  WSE_VLLM_ENV_HELPER="${WSE_INSTALL_ROOT}/activate-vllm.sh"
  WSE_COMFYUI_DIR="${WSE_INSTALL_ROOT}/comfyui"
  WSE_SDNEXT_DIR="${WSE_INSTALL_ROOT}/sdnext"
}

# Reject project paths SD.Next cannot reliably launch from.
wse_path_is_sdnext_safe() {
  local project_path="${1:-}"
  local component
  local -a components=()

  [[ "$project_path" == /* ]] || return 1
  [[ ! "$project_path" =~ [[:space:]] ]] || return 1
  IFS='/' read -r -a components <<< "$project_path"
  for component in "${components[@]}"; do
    if [[ -n "$component" && "$component" == .* && "$component" != "." && "$component" != ".." ]]; then
      return 1
    fi
  done
  return 0
}

# Restrict host identification to the selected APU instead of assuming every AMD GPU is equivalent.
wse_is_supported_cpu() {
  local cpu_model="${1:-}"
  cpu_model="${cpu_model,,}"
  [[ "$cpu_model" =~ ryzen[[:space:]]+ai[[:space:]]+max\+[[:space:]]+395([^[:digit:]]|$) ]]
}

# Accept Ubuntu 26.04 point releases while rejecting unvalidated Ubuntu releases.
wse_is_supported_os() {
  local os_id="${1:-}"
  local os_version="${2:-}"
  [[ "$os_id" == "ubuntu" && "$os_version" =~ ^26\.04([.]|$) ]]
}

# Compare numeric kernel components so suffixes such as -oem do not affect the minimum check.
wse_kernel_is_supported() {
  local kernel_release="${1:-}"
  local major

  if [[ ! "$kernel_release" =~ ^([0-9]+)\.([0-9]+)([.]|[-+~]|$) ]]; then
    return 1
  fi
  major=$((10#${BASH_REMATCH[1]}))
  ((major >= 7))
}

# Select the preferred already-installed Python version manager without installing one.
wse_choose_python_manager() {
  local proto_available="${1:-false}"
  local mise_available="${2:-false}"

  if [[ "$proto_available" == "true" ]]; then
    printf 'proto'
    return 0
  fi
  if [[ "$mise_available" == "true" ]]; then
    printf 'mise'
    return 0
  fi
  printf 'Error: install proto or mise before running this installer.\n' >&2
  return 1
}

# Detect proto before mise to keep manager selection deterministic.
wse_detect_python_manager() {
  local proto_available=false
  local mise_available=false

  command -v proto >/dev/null 2>&1 && proto_available=true
  command -v mise >/dev/null 2>&1 && mise_available=true
  wse_choose_python_manager "$proto_available" "$mise_available"
}

# Read the OS identifier without assuming a graphical environment.
wse_get_os_id() {
  local os_id
  os_id="$(. /etc/os-release && printf '%s' "${ID:-}")" || return 1
  printf '%s' "$os_id"
}

# Read the distribution version from the standard operating-system metadata.
wse_get_os_version() {
  local os_version
  os_version="$(. /etc/os-release && printf '%s' "${VERSION_ID:-}")" || return 1
  printf '%s' "$os_version"
}

# Return the active kernel release for the preflight-only kernel gate.
wse_get_kernel_release() {
  uname -r
}

# Identify the exact APU model from the CPU information exported by Linux.
wse_get_cpu_model() {
  awk -F: '/^[[:space:]]*model name[[:space:]]*:/ { sub(/^[[:space:]]+/, "", $2); print $2; exit }' /proc/cpuinfo
}

# Check whether the invoking user can access both ROCm device interfaces.
wse_has_gpu_access() {
  local render_node

  [[ -c /dev/kfd && -r /dev/kfd && -w /dev/kfd ]] || return 1
  for render_node in /dev/dri/renderD*; do
    [[ -e "$render_node" ]] || continue
    if [[ -r "$render_node" && -w "$render_node" ]]; then
      return 0
    fi
  done
  return 1
}

# Return the current UID through a helper that unit tests can safely replace.
wse_current_uid() {
  id -u
}

# Check a single executable without changing PATH or installing a prerequisite.
wse_command_available() {
  command -v -- "${1:-}" >/dev/null 2>&1
}

# Resolve a versioned ROCm installation path without accepting multiple installations.
wse_detect_rocm_path() {
  local candidate
  local resolved
  local found=""

  if [[ -e /opt/rocm || -L /opt/rocm ]]; then
    found="$(readlink -f /opt/rocm)" || return 1
  fi
  for candidate in /opt/rocm-*; do
    [[ -e "$candidate" || -L "$candidate" ]] || continue
    resolved="$(readlink -f "$candidate")" || return 1
    if [[ -z "$found" ]]; then
      found="$resolved"
    elif [[ "$found" != "$resolved" ]]; then
      printf '__multiple_rocm_paths__'
      return 0
    fi
  done
  printf '%s' "$found"
}

# Read the installed package database once so component checks share the same state.
wse_get_installed_package_state() {
  dpkg-query -W -f='${binary:Package}\t${Version}\t${db:Status-Status}\n'
}

wse_load_installed_package_state() {
  local package_state
  local package_name
  local package_version
  local package_status
  local package

  package_state="$(wse_get_installed_package_state)" || {
    wse_report_error "Unable to inspect installed Debian packages."
    return 1
  }
  WSE_DPKG_PACKAGE_STATE="$package_state"
  WSE_DPKG_PACKAGE_STATUS=()
  WSE_DPKG_PACKAGE_VERSION=()
  while IFS=$'\t' read -r package_name package_version package_status; do
    [[ -n "$package_name" ]] || continue
    package_name="${package_name%%:*}"
    WSE_DPKG_PACKAGE_STATUS["$package_name"]="$package_status"
    if [[ "$package_status" == "installed" ]]; then
      WSE_DPKG_PACKAGE_VERSION["$package_name"]="$package_version"
    fi
  done <<< "$package_state"

  WSE_MISSING_OS_PACKAGES=()
  for package in "${WSE_OS_PACKAGES[@]}"; do
    if [[ "${WSE_DPKG_PACKAGE_STATUS[$package]:-}" != "installed" ]]; then
      WSE_MISSING_OS_PACKAGES+=("$package")
    fi
  done
}

wse_format_os_package_versions() {
  local package
  local version
  local summary=""

  for package in "${WSE_OS_PACKAGES[@]}"; do
    if [[ "${WSE_DPKG_PACKAGE_STATUS[$package]:-}" != "installed" ]]; then
      wse_report_error "Required OS package is not installed: $package"
      return 1
    fi
    version="${WSE_DPKG_PACKAGE_VERSION[$package]:-UNKNOWN}"
    if [[ -n "$summary" ]]; then
      summary+=", "
    fi
    summary+="${package}=${version}"
  done
  printf '%s' "$summary"
}

# Detect any registered ROCm installation without treating a different version as absent.
wse_host_rocm_is_present() {
  local package_state="$1"
  local rocm_path="$2"
  local package_name
  local package_version
  local package_status

  if [[ -n "$rocm_path" && "$rocm_path" != "__multiple_rocm_paths__" ]]; then
    return 0
  fi
  while IFS=$'\t' read -r package_name package_version package_status; do
    [[ "$package_status" == "installed" ]] || continue
    package_name="${package_name%%:*}"
    case "$package_name" in
      rocm|rocm-*|amdrocm*|hip*|libamdhip*|libhsa-runtime64*|rocminfo*)
        return 0
        ;;
    esac
  done <<< "$package_state"
  return 1
}

wse_format_host_rocm_package_versions() {
  local package_name
  local package_version
  local summary=""

  for package_name in "${!WSE_DPKG_PACKAGE_STATUS[@]}"; do
    [[ "${WSE_DPKG_PACKAGE_STATUS[$package_name]}" == "installed" ]] || continue
    case "$package_name" in
      amdrocm*-gfx1151)
        package_version="${WSE_DPKG_PACKAGE_VERSION[$package_name]:-UNKNOWN}"
        if [[ -n "$summary" ]]; then
          summary+=", "
        fi
        summary+="${package_name}=${package_version}"
        ;;
    esac
  done
  printf '%s' "$summary"
}

# Preserve any existing host ROCm version and defer compatibility to runtime discovery.
wse_check_existing_host_rocm() {
  local rocm_path
  local rocm_package_versions

  rocm_path="$(wse_detect_rocm_path)" || {
    wse_report_error "Unable to inspect the installed ROCm prefixes."
    return 1
  }
  if [[ "$rocm_path" == "__multiple_rocm_paths__" ]]; then
    wse_report_error "Multiple ROCm prefixes are installed; refusing to change or guess between them."
    return 1
  fi
  WSE_ROCM_PREFIX="$rocm_path"
  WSE_HOST_ROCM_PRESENT=false
  if wse_host_rocm_is_present "$WSE_DPKG_PACKAGE_STATE" "$rocm_path"; then
    if [[ -z "$rocm_path" || ! -x "${rocm_path}/bin/rocminfo" ]]; then
      wse_report_error "An incomplete ROCm installation was detected; it was left unchanged."
      return 1
    fi
    WSE_HOST_ROCM_PRESENT=true
    rocm_package_versions="$(wse_format_host_rocm_package_versions)" || return $?
    if [[ -z "$rocm_package_versions" ]]; then
      rocm_package_versions="ROCm package versions unavailable"
    fi
    wse_log "✅️INFO" "host" "Existing ROCm installation detected at ${rocm_path} (${rocm_package_versions}); preserving its version." || return $?
  fi
}

# System package changes are needed only for missing OS packages or an absent host ROCm runtime.
wse_system_install_required() {
  ((${#WSE_MISSING_OS_PACKAGES[@]} > 0)) || [[ "$WSE_HOST_ROCM_PRESENT" != "true" ]]
}

# Validate all host prerequisites before any sudo or package-manager operation.
wse_preflight() {
  local os_id
  local os_version
  local kernel_release
  local cpu_model
  local uid
  local manager
  local required_command

  [[ -n "$WSE_PROJECT_DIR" ]] || wse_set_project_paths || return 1
  if ! wse_path_is_sdnext_safe "$WSE_PROJECT_DIR"; then
    wse_report_error "The project path must be absolute and contain no whitespace or hidden path components (SD.Next requirement)."
    return 1
  fi
  if [[ ! -d "$WSE_PROJECT_DIR" || ! -w "$WSE_PROJECT_DIR" ]]; then
    wse_report_error "The project directory must exist and be writable: $WSE_PROJECT_DIR"
    return 1
  fi

  uid="$(wse_current_uid)" || {
    wse_report_error "Unable to determine the invoking user."
    return 1
  }
  if [[ "$uid" == "0" ]]; then
    wse_report_error "Run install.sh as a normal user; sudo is used only for OS and host ROCm dependencies."
    return 1
  fi

  os_id="$(wse_get_os_id)" || {
    wse_report_error "Unable to determine the operating system."
    return 1
  }
  os_version="$(wse_get_os_version)" || {
    wse_report_error "Unable to determine the operating-system version."
    return 1
  }
  if ! wse_is_supported_os "$os_id" "$os_version"; then
    wse_report_error "Unsupported operating system: ${os_id} ${os_version}; Ubuntu 26.04 LTS is required."
    return 1
  fi

  cpu_model="$(wse_get_cpu_model)" || {
    wse_report_error "Unable to determine the CPU model."
    return 1
  }
  if ! wse_is_supported_cpu "$cpu_model"; then
    wse_report_error "Unsupported CPU: ${cpu_model:-unknown}; AMD Ryzen AI Max+ 395 is required."
    return 1
  fi

  kernel_release="$(wse_get_kernel_release)" || {
    wse_report_error "Unable to determine the running kernel."
    return 1
  }
  if ! wse_kernel_is_supported "$kernel_release"; then
    wse_report_error "Running kernel ${kernel_release:-unknown} is unsupported; ROCm 10.1 requires kernel 7.0 or newer. No kernel changes or reboot will be attempted."
    return 1
  fi
  WSE_PREFLIGHT_KERNEL="$kernel_release"

  if ! wse_has_gpu_access; then
    wse_report_error "The invoking user needs read/write access to /dev/kfd and a /dev/dri/renderD* device."
    return 1
  fi

  manager="$(wse_detect_python_manager)" || {
    wse_report_error "Install proto or mise before running this installer; neither manager is installed automatically."
    return 1
  }
  WSE_PYTHON_MANAGER="$manager"

  for required_command in dpkg-query curl; do
    if ! wse_command_available "$required_command"; then
      wse_report_error "Required command is unavailable: $required_command"
      return 1
    fi
  done

  wse_load_installed_package_state || return $?
  wse_check_existing_host_rocm || return $?
  if wse_system_install_required; then
    if ! wse_command_available apt-get; then
      wse_report_error "Required command is unavailable for missing system dependencies: apt-get"
      return 1
    fi
    if [[ "$uid" != "0" ]] && ! wse_command_available sudo; then
      wse_report_error "Required command is unavailable for missing system dependencies: sudo"
      return 1
    fi
  fi
}

# Run a command and report its failed stage without hiding its original output.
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

# Obtain the user's sudo credential once; all later privileged actions remain scoped.
wse_acquire_sudo() {
  if [[ "$(wse_current_uid)" == "0" ]]; then
    return 0
  fi
  if ! sudo -v; then
    wse_report_error "Sudo authentication failed; no system packages were installed."
    return 1
  fi
}

# Dispatch privileged commands without using eval or a root shell.
wse_sudo() {
  if [[ "$(wse_current_uid)" == "0" ]]; then
    "$@"
  else
    sudo "$@"
  fi
}

# Create a temporary directory under the project cache for later bounded cleanup.
wse_make_temp_dir() {
  local prefix="${1:-work}"
  local directory

  directory="$(mktemp -d "${WSE_CACHE_DIR}/${prefix}.XXXXXXXX")" || return 1
  WSE_TEMP_DIRS+=("$directory")
  WSE_NEW_TEMP_PATH="$directory"
}

# Create a temporary Open MPI build directory beside its final prefix for same-filesystem publishing.
wse_make_vllm_openmpi_stage_dir() {
  local directory

  wse_validate_local_directory "$WSE_VLLM_MPI_PARENT" "vLLM MPI runtime root" false || return $?
  if [[ -d "$WSE_VLLM_MPI_PARENT" \
    && ( ! -r "$WSE_VLLM_MPI_PARENT" || ! -x "$WSE_VLLM_MPI_PARENT" || ! -w "$WSE_VLLM_MPI_PARENT" ) ]]; then
    wse_report_error "Existing vLLM MPI runtime root is not readable, searchable, and writable: $WSE_VLLM_MPI_PARENT"
    return 1
  fi
  mkdir -p -- "$WSE_VLLM_MPI_PARENT" || {
    wse_report_error "Unable to create the vLLM MPI runtime root: $WSE_VLLM_MPI_PARENT"
    return 1
  }
  directory="$(mktemp -d "${WSE_VLLM_MPI_PARENT}/.vllm-openmpi-stage.XXXXXXXX")" || return 1
  WSE_TEMP_DIRS+=("$directory")
  WSE_NEW_TEMP_PATH="$directory"
}

# Remove only temporary directories created and recorded by this installer.
wse_cleanup_temp_dirs() {
  local directory

  for directory in "${WSE_TEMP_DIRS[@]}"; do
    case "$directory" in
      "${WSE_CACHE_DIR}/"*) ;;
      "${WSE_VLLM_MPI_PARENT}/.vllm-openmpi-stage."*) ;;
      *) continue ;;
    esac
    if [[ -d "$directory" ]]; then
      rm -rf -- "$directory" || printf 'Warning: unable to remove temporary directory: %s\n' "$directory" >&2
    fi
  done
  WSE_TEMP_DIRS=()
}

# Stop a smoke-test server by its exact PID and accept only expected signal exits.
wse_stop_background_process() {
  local process_id="$1"
  local status=0
  local attempt
  local index

  if kill -0 "$process_id" 2>/dev/null; then
    if ! kill -TERM "$process_id" 2>/dev/null && kill -0 "$process_id" 2>/dev/null; then
      wse_report_error "Unable to stop smoke-test process $process_id."
      return 1
    fi
    for ((attempt = 0; attempt < 50; attempt += 1)); do
      kill -0 "$process_id" 2>/dev/null || break
      sleep 0.1
    done
    if kill -0 "$process_id" 2>/dev/null \
      && ! kill -KILL "$process_id" 2>/dev/null \
      && kill -0 "$process_id" 2>/dev/null; then
      wse_report_error "Unable to force-stop smoke-test process $process_id."
      return 1
    fi
  fi
  if wait "$process_id"; then
    status=0
  else
    status=$?
  fi
  if ((status != 0 && status != 128 + 15 && status != 128 + 9 && status != 128 + 2)); then
    wse_report_error "Smoke-test process $process_id exited unexpectedly (status $status)."
    return "$status"
  fi

  for index in "${!WSE_BACKGROUND_PIDS[@]}"; do
    if [[ "${WSE_BACKGROUND_PIDS[$index]}" == "$process_id" ]]; then
      unset "WSE_BACKGROUND_PIDS[$index]"
    fi
  done
}

# Ensure no installer-owned temporary process survives a failed or interrupted run.
wse_cleanup() {
  local process_id

  trap - EXIT
  for process_id in "${WSE_BACKGROUND_PIDS[@]}"; do
    if ! wse_stop_background_process "$process_id"; then
      printf 'Warning: unable to clean up smoke-test process %s\n' "$process_id" >&2
    fi
  done
  WSE_BACKGROUND_PIDS=()
  wse_cleanup_temp_dirs
}

# Refuse to reuse a Git checkout at a different revision or with modified tracked files.
wse_validate_git_checkout() {
  local directory="$1"
  local expected_commit="$2"
  local label="$3"
  local actual_commit
  local git_prefix

  if [[ -L "$directory" ]]; then
    wse_report_error "Existing $label path is a symlink and was left unchanged: $directory"
    return 1
  fi
  [[ -e "$directory" ]] || return 0
  if [[ ! -d "$directory" ]] \
    || ! git -C "$directory" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    wse_report_error "Existing $label path is not a Git checkout: $directory"
    return 1
  fi
  git_prefix="$(git -C "$directory" rev-parse --show-prefix)" || {
    wse_report_error "Unable to inspect the Git root for the existing $label checkout: $directory"
    return 1
  }
  if [[ -n "$git_prefix" ]]; then
    wse_report_error "Existing $label path is inside another Git repository and was left unchanged: $directory"
    return 1
  fi
  actual_commit="$(git -C "$directory" rev-parse HEAD)" || {
    wse_report_error "Unable to inspect the existing $label checkout: $directory"
    return 1
  }
  if [[ "$actual_commit" != "$expected_commit" ]]; then
    wse_report_error "Existing $label checkout is at $actual_commit, not the pinned $expected_commit; it was left unchanged."
    return 1
  fi
  if ! git -C "$directory" diff --quiet || ! git -C "$directory" diff --cached --quiet; then
    wse_report_error "Existing $label checkout has modified tracked files; it was left unchanged."
    return 1
  fi
}

# Reject symlinked or non-directory install paths that could escape the project root.
wse_validate_local_directory() {
  local directory="$1"
  local label="$2"
  local require_writable="${3:-true}"

  if [[ -L "$directory" ]]; then
    wse_report_error "Existing $label path is a symlink and was left unchanged: $directory"
    return 1
  fi
  if [[ -e "$directory" && ! -d "$directory" ]]; then
    wse_report_error "Existing $label path is not a directory: $directory"
    return 1
  fi
  if [[ "$require_writable" == "true" && -d "$directory" && ! -w "$directory" ]]; then
    wse_report_error "Existing $label directory is not writable: $directory"
    return 1
  fi
  return 0
}

# Reject symlinked application entrypoints instead of following paths outside the project.
wse_validate_local_file() {
  local file_path="$1"
  local label="$2"

  if [[ -L "$file_path" ]]; then
    wse_report_error "Existing $label entrypoint is a symlink and was left unchanged: $file_path"
    return 1
  fi
  if [[ -e "$file_path" && ! -f "$file_path" ]]; then
    wse_report_error "Existing $label entrypoint is not a regular file: $file_path"
    return 1
  fi
  if [[ -e "$file_path" && ! -s "$file_path" ]]; then
    wse_report_error "Existing $label entrypoint is empty and was left unchanged. Move the application directory aside manually before retrying: $file_path"
    return 1
  fi
  return 0
}

# Detect complete local installations without imposing the installer's pinned versions.
wse_detect_existing_local_apps() {
  local llama_build_directory="${WSE_BUILD_DIR}/llama.cpp"
  local llama_cli="${llama_build_directory}/bin/llama-cli"
  local ollama_binary="${WSE_OLLAMA_DIR}/bin/ollama"
  local vllm_python="${WSE_VLLM_DIR}/venv/bin/python"
  local vllm_executable="${WSE_VLLM_DIR}/venv/bin/vllm"
  local comfyui_python="${WSE_COMFYUI_DIR}/venv/bin/python"
  local comfyui_entrypoint="${WSE_COMFYUI_DIR}/main.py"
  local sdnext_python="${WSE_SDNEXT_DIR}/venv/bin/python"
  local sdnext_entrypoint="${WSE_SDNEXT_DIR}/webui.sh"

  WSE_EXISTING_LLAMA_CPP=false
  WSE_EXISTING_OLLAMA=false
  WSE_EXISTING_VLLM=false
  WSE_EXISTING_COMFYUI=false
  WSE_EXISTING_SDNEXT=false

  wse_validate_local_directory "$WSE_LLAMA_CPP_DIR" "llama.cpp source" false || return $?
  wse_validate_local_directory "$llama_build_directory" "llama.cpp build" false || return $?
  wse_validate_local_directory "${llama_build_directory}/bin" "llama.cpp executable directory" false || return $?
  wse_validate_local_directory "$WSE_OLLAMA_DIR" "Ollama" false || return $?
  wse_validate_local_directory "${WSE_OLLAMA_DIR}/bin" "Ollama executable directory" false || return $?
  wse_validate_local_directory "$WSE_VLLM_DIR" "vLLM" false || return $?
  wse_validate_local_directory "${WSE_VLLM_DIR}/venv" "vLLM virtual environment" false || return $?
  wse_validate_local_directory "${WSE_VLLM_DIR}/venv/bin" "vLLM executable directory" false || return $?
  wse_validate_local_directory "$WSE_COMFYUI_DIR" "ComfyUI" false || return $?
  wse_validate_local_directory "${WSE_COMFYUI_DIR}/venv" "ComfyUI virtual environment" false || return $?
  wse_validate_local_directory "${WSE_COMFYUI_DIR}/venv/bin" "ComfyUI executable directory" false || return $?
  wse_validate_local_directory "$WSE_SDNEXT_DIR" "SD.Next" false || return $?
  wse_validate_local_directory "${WSE_SDNEXT_DIR}/venv" "SD.Next virtual environment" false || return $?
  wse_validate_local_directory "${WSE_SDNEXT_DIR}/venv/bin" "SD.Next executable directory" false || return $?
  wse_validate_local_file "$llama_cli" "llama.cpp" || return $?
  wse_validate_local_file "$ollama_binary" "Ollama" || return $?
  wse_validate_local_file "$vllm_executable" "vLLM" || return $?
  wse_validate_local_file "$comfyui_entrypoint" "ComfyUI" || return $?
  wse_validate_local_file "$sdnext_entrypoint" "SD.Next" || return $?
  wse_validate_local_directory "${WSE_OLLAMA_DIR}/lib/ollama" "Ollama runtime libraries" false || return $?

  if [[ -e "$WSE_LLAMA_CPP_DIR" || -e "$llama_build_directory" || -e "$llama_cli" ]]; then
    if [[ -d "$WSE_LLAMA_CPP_DIR" && -d "$llama_build_directory" && -x "$llama_cli" ]]; then
      WSE_EXISTING_LLAMA_CPP=true
    else
      wse_report_error "Existing llama.cpp files do not form a complete installation; they were left unchanged."
      return 1
    fi
  fi
  if [[ -e "$WSE_OLLAMA_DIR" || -e "$ollama_binary" ]]; then
    if [[ -x "$ollama_binary" && -d "${WSE_OLLAMA_DIR}/lib/ollama" ]]; then
      WSE_EXISTING_OLLAMA=true
    else
      wse_report_error "Existing Ollama files do not form a complete installation; they were left unchanged."
      return 1
    fi
  fi
  if [[ -e "$WSE_VLLM_DIR" || -e "$vllm_python" || -e "$vllm_executable" ]]; then
    if [[ -x "$vllm_python" && -s "$vllm_python" && -x "$vllm_executable" ]]; then
      WSE_EXISTING_VLLM=true
    else
      wse_report_error "Existing vLLM files at $WSE_VLLM_DIR do not form a complete installation; they were left unchanged. Move the directory aside manually before retrying."
      return 1
    fi
  fi
  if [[ -e "$WSE_COMFYUI_DIR" || -e "$comfyui_python" || -e "$comfyui_entrypoint" ]]; then
    if [[ -x "$comfyui_python" && -s "$comfyui_python" \
      && -s "$comfyui_entrypoint" ]]; then
      WSE_EXISTING_COMFYUI=true
    else
      wse_report_error "Existing ComfyUI files do not form a complete installation; they were left unchanged. Move the directory aside manually before retrying."
      return 1
    fi
  fi
  if [[ -e "$WSE_SDNEXT_DIR" || -e "$sdnext_python" || -e "$sdnext_entrypoint" ]]; then
    if [[ -x "$sdnext_python" && -s "$sdnext_python" \
      && -x "$sdnext_entrypoint" ]]; then
      WSE_EXISTING_SDNEXT=true
    else
      wse_report_error "Existing SD.Next files do not form a complete installation; they were left unchanged."
      return 1
    fi
  fi
}

# Read an installed Python package version while distinguishing absence from inspection errors.
wse_get_python_package_version() {
  local python_binary="$1"
  local package_name="$2"

  "$python_binary" -c '
import importlib.metadata
import sys

try:
    print(importlib.metadata.version(sys.argv[1]))
except importlib.metadata.PackageNotFoundError:
    print("__missing__")
' "$package_name"
}

# Reject incompatible packages in a reusable app-local virtual environment.
wse_validate_python_package_pin() {
  local python_binary="$1"
  local package_name="$2"
  local expected_version="$3"
  local label="$4"
  local actual_version

  actual_version="$(wse_get_python_package_version "$python_binary" "$package_name")" || {
    wse_report_error "Unable to inspect $package_name in the existing $label environment."
    return 1
  }
  if [[ "$actual_version" != "__missing__" && "$actual_version" != "$expected_version" ]]; then
    wse_report_error "Existing $label package $package_name is $actual_version, not the pinned $expected_version."
    return 1
  fi
}

# Require a virtual environment to be intact and use the selected managed Python version.
wse_validate_virtualenv() {
  local venv_directory="$1"
  local label="$2"
  local python_version
  local expected_python_version="${WSE_SELECTED_PYTHON_VERSION:-$WSE_PYTHON_VERSION}"

  [[ -e "$venv_directory" || -L "$venv_directory" ]] || return 0
  if [[ -L "$venv_directory" || ! -d "$venv_directory" \
    || ! -x "$venv_directory/bin/python" || ! -s "$venv_directory/bin/python" ]]; then
    wse_report_error "Existing $label virtual environment is incomplete: $venv_directory"
    return 1
  fi
  python_version="$("$venv_directory/bin/python" -c 'import platform; print(platform.python_version())')" || {
    wse_report_error "Unable to inspect Python in the existing $label environment."
    return 1
  }
  if [[ "$python_version" != "$expected_python_version" ]]; then
    wse_report_error "Existing $label environment uses Python $python_version, not $expected_python_version; it was left unchanged."
    return 1
  fi
}

# Validate install paths and identify complete reusable applications before system changes.
wse_validate_existing_installations() {
  [[ -n "$WSE_PROJECT_DIR" ]] || wse_set_project_paths || return 1

  wse_validate_local_directory "$WSE_INSTALL_ROOT" "local install root" || return $?
  wse_validate_local_directory "$WSE_CACHE_DIR" "cache" || return $?
  wse_validate_local_directory "$WSE_BUILD_DIR" "build" || return $?
  wse_detect_existing_local_apps
}

# Read exactly one primary fingerprint without consulting the user's GnuPG keyring.
wse_gpg_primary_fingerprint() {
  local key_file="$1"
  local gpg_home
  local listing

  [[ -n "$WSE_NEW_TEMP_PATH" && -r "$key_file" ]] || return 1
  gpg_home="${WSE_NEW_TEMP_PATH}/gnupg"
  mkdir -p -- "$gpg_home" || return $?
  chmod 0700 -- "$gpg_home" || return $?
  listing="$(gpg --no-options --batch --homedir "$gpg_home" \
    --show-keys --with-colons --fingerprint "$key_file")" || return $?
  printf '%s\n' "$listing" | awk -F: '
    $1 == "pub" {
      primary_key_count++
      in_primary_key = 1
      next
    }
    $1 == "sub" {
      in_primary_key = 0
      next
    }
    $1 == "fpr" && in_primary_key {
      fingerprint_count++
      print $10
      in_primary_key = 0
    }
    END {
      if (primary_key_count != 1 || fingerprint_count != 1) {
        exit 1
      }
    }
  '
}

# Verify the staged AMD key against the approved primary-key fingerprint.
wse_verify_rocm_signing_key() {
  local key_file="$1"
  local fingerprint

  fingerprint="$(wse_gpg_primary_fingerprint "$key_file")" || {
    wse_report_error "Unable to inspect the ROCm repository signing key."
    return 1
  }
  if [[ "$fingerprint" != "$WSE_ROCM_KEY_FINGERPRINT" ]]; then
    wse_report_error "Unexpected ROCm signing-key fingerprint; expected ${WSE_ROCM_KEY_FINGERPRINT}, received ${fingerprint:-none}. The installed keyring was left unchanged."
    return 1
  fi
}

# Select an action only for absent, current, or known legacy keyring state.
wse_rocm_keyring_action() {
  local staged_key="$1"
  local installed_key="$2"
  local expected_source="$3"
  local installed_source="$4"
  local fingerprint

  [[ ! -L "$installed_key" ]] || return 1
  if [[ ! -e "$installed_key" ]]; then
    printf 'install'
    return 0
  fi
  if cmp -s -- "$staged_key" "$installed_key"; then
    printf 'keep'
    return 0
  fi

  fingerprint="$(wse_gpg_primary_fingerprint "$installed_key")" || return $?
  case "$fingerprint" in
    "$WSE_ROCM_KEY_FINGERPRINT")
      printf 'keep'
      ;;
    "$WSE_ROCM_LEGACY_KEY_FINGERPRINT")
      if [[ -L "$installed_source" || ! -f "$installed_source" || ! -f "$expected_source" ]] \
        || ! cmp -s -- "$expected_source" "$installed_source"; then
        return 1
      fi
      printf 'replace'
      ;;
    *)
      return 1
      ;;
  esac
}

# Install only missing OS tools and install the pinned ROCm host packages only when ROCm is absent.
wse_install_host_dependencies() {
  local key_temp
  local source_temp
  local keyring_path="/etc/apt/keyrings/wse-rocm.gpg"
  local source_path="/etc/apt/sources.list.d/wse-rocm-core.list"
  local source_line
  local keyring_action
  local source_exists=false
  local missing_package_summary
  local installed_os_versions

  mkdir -p -- "$WSE_CACHE_DIR" "$WSE_BUILD_DIR" || {
    wse_report_error "Unable to create local install directories."
    return 1
  }
  if ((${#WSE_MISSING_OS_PACKAGES[@]} > 0)); then
    printf -v missing_package_summary '%s ' "${WSE_MISSING_OS_PACKAGES[@]}"
    wse_log "✅️INFO" "host" "Installing missing OS build dependencies: ${missing_package_summary% }." || return $?
    wse_run_required "OS package index update" \
      wse_sudo env DEBIAN_FRONTEND=noninteractive apt-get update || return $?
    wse_run_required "Missing OS build dependency installation" \
      wse_sudo env DEBIAN_FRONTEND=noninteractive apt-get \
        --no-install-recommends --no-upgrade --no-remove -y install "${WSE_MISSING_OS_PACKAGES[@]}" || return $?
    wse_load_installed_package_state || return $?
    if ((${#WSE_MISSING_OS_PACKAGES[@]} > 0)); then
      printf -v missing_package_summary '%s ' "${WSE_MISSING_OS_PACKAGES[@]}"
      wse_report_error "Required OS dependencies remain missing after installation: ${missing_package_summary% }."
      return 1
    fi
  fi
  installed_os_versions="$(wse_format_os_package_versions)" || return $?
  wse_log "✅️INFO" "host" "Required OS dependency versions: ${installed_os_versions}." || return $?

  if [[ "$WSE_HOST_ROCM_PRESENT" == "true" ]]; then
    wse_log "✅️INFO" "host" "Preserving the existing ROCm installation at ${WSE_ROCM_PREFIX}; skipping ROCm package changes." || return $?
    return 0
  fi

  wse_make_temp_dir rocm-repository || {
    wse_report_error "Unable to create ROCm repository staging directory."
    return 1
  }
  key_temp="${WSE_NEW_TEMP_PATH}/rocm.gpg"
  source_temp="${WSE_NEW_TEMP_PATH}/rocm.list"
  source_line="deb [arch=amd64 signed-by=${keyring_path}] ${WSE_ROCM_REPOSITORY_URL} stable main"

  wse_run_required "ROCm repository signing-key download" \
    curl --fail --location --retry 3 --show-error --output "${WSE_NEW_TEMP_PATH}/rocm.asc" "$WSE_ROCM_KEY_URL" || return $?
  wse_verify_rocm_signing_key "${WSE_NEW_TEMP_PATH}/rocm.asc" || return $?
  wse_run_required "ROCm signing-key conversion" \
    gpg --batch --dearmor --output "$key_temp" "${WSE_NEW_TEMP_PATH}/rocm.asc" || return $?
  wse_verify_rocm_signing_key "$key_temp" || return $?
  printf '%s\n' "$source_line" > "$source_temp" || {
    wse_report_error "Unable to prepare the ROCm APT source definition."
    return 1
  }

  if wse_sudo test -L /etc/apt/keyrings; then
    wse_report_error "/etc/apt/keyrings is a symlink; the ROCm keyring was not installed."
    return 1
  fi
  if wse_sudo test -L "$keyring_path"; then
    wse_report_error "An unrelated keyring symlink exists at $keyring_path; it was left unchanged."
    return 1
  fi
  if wse_sudo test -L "$source_path"; then
    wse_report_error "An unrelated APT source symlink exists at $source_path; it was left unchanged."
    return 1
  fi
  if wse_sudo test -e "$source_path"; then
    source_exists=true
    if ! wse_sudo cmp -s "$source_temp" "$source_path"; then
      wse_report_error "An unrelated APT source already exists at $source_path; it was left unchanged."
      return 1
    fi
  fi
  if ! keyring_action="$(wse_rocm_keyring_action \
    "$key_temp" "$keyring_path" "$source_temp" "$source_path")"; then
    wse_report_error "The ROCm keyring at $keyring_path is unknown or its legacy source state does not match; it was left unchanged."
    return 1
  fi
  wse_run_required "APT keyring directory creation" \
    wse_sudo install -d -m 0755 /etc/apt/keyrings || return $?
  if [[ "$keyring_action" == "install" || "$keyring_action" == "replace" ]]; then
    wse_run_required "ROCm signing-key installation" \
      wse_sudo install -m 0644 "$key_temp" "$keyring_path" || return $?
  fi
  if [[ "$source_exists" == "false" ]]; then
    wse_run_required "ROCm APT source installation" \
      wse_sudo install -m 0644 "$source_temp" "$source_path" || return $?
  fi

  wse_run_required "ROCm package index update" \
    wse_sudo env DEBIAN_FRONTEND=noninteractive apt-get update || return $?
  wse_log "✅️INFO" "host" "Installing ROCm ${WSE_ROCM_VERSION} for gfx1151." || return $?
  wse_run_required "Pinned ROCm package installation" \
    wse_sudo env DEBIAN_FRONTEND=noninteractive apt-get \
      --no-install-recommends --no-upgrade --no-remove -y install \
      "${WSE_ROCM_RUNTIME_PACKAGE}=${WSE_ROCM_PACKAGE_VERSION}" \
      "${WSE_ROCM_DEV_PACKAGE}=${WSE_ROCM_PACKAGE_VERSION}" || return $?
  wse_load_installed_package_state || return $?
  WSE_ROCM_PREFIX="$(wse_detect_rocm_path)" || {
    wse_report_error "Unable to resolve the installed ROCm prefix after package installation."
    return 1
  }
  if [[ "$WSE_ROCM_PREFIX" == "__multiple_rocm_paths__" || -z "$WSE_ROCM_PREFIX" ]]; then
    wse_report_error "The installed ROCm prefix could not be resolved unambiguously."
    return 1
  fi
  WSE_HOST_ROCM_PRESENT=true
}

# Add the ROCm installation to a single command environment without changing global shell state.
wse_run_with_rocm() {
  local rocm_prefix="${WSE_ROCM_PREFIX:-/opt/rocm}"

  PATH="${rocm_prefix}/bin:${PATH:-}" \
    LD_LIBRARY_PATH="${rocm_prefix}/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}" \
    HIP_PATH="$rocm_prefix" \
    ROCM_PATH="$rocm_prefix" \
    "$@"
}

# Verify the selected ROCm prefix, active kernel, and actual gfx1151 device discovery.
wse_verify_host_rocm() {
  local rocm_path
  local rocminfo_output

  rocm_path="$WSE_ROCM_PREFIX"
  if [[ -z "$rocm_path" ]]; then
    rocm_path="$(wse_detect_rocm_path)" || {
      wse_report_error "Unable to resolve the installed ROCm prefix."
      return 1
    }
  fi
  if [[ "$rocm_path" == "__multiple_rocm_paths__" || -z "$rocm_path" ]]; then
    wse_report_error "No unambiguous ROCm installation is available for runtime validation."
    return 1
  fi
  WSE_ROCM_PREFIX="$rocm_path"
  if [[ "$(wse_get_kernel_release)" != "$WSE_PREFLIGHT_KERNEL" ]]; then
    wse_report_error "The running kernel changed during installation; the installer does not switch or reboot kernels."
    return 1
  fi
  if [[ ! -x "${rocm_path}/bin/rocminfo" ]]; then
    wse_report_error "ROCm rocminfo is missing from ${rocm_path}/bin."
    return 1
  fi
  if ! rocminfo_output="$(wse_run_with_rocm "${rocm_path}/bin/rocminfo" 2>&1)"; then
    wse_report_error "ROCm device discovery failed."
    printf '%s\n' "$rocminfo_output" >&2
    return 1
  fi
  if ! grep -qi 'gfx1151' <<< "$rocminfo_output"; then
    wse_report_error "ROCm did not discover the expected gfx1151 GPU."
    printf '%s\n' "$rocminfo_output" >&2
    return 1
  fi
  wse_log "✅️INFO" "host" "ROCm at ${rocm_path} discovered the gfx1151 device." || return $?
}

# Parse installed Python versions from either supported manager's JSON output.
wse_parse_installed_python_versions() {
  python3 -c '
import json
import re
import sys

try:
    data = json.load(sys.stdin)
except (json.JSONDecodeError, UnicodeDecodeError) as error:
    print(f"Unable to parse Python manager version metadata: {error}", file=sys.stderr)
    raise SystemExit(1)

versions = set()
pattern = re.compile(r"^\d+\.\d+\.\d+(?:[a-zA-Z0-9.+-]*)?$")

def visit(value):
    if isinstance(value, dict):
        for item in value.values():
            visit(item)
    elif isinstance(value, list):
        for item in value:
            visit(item)
    elif isinstance(value, str) and pattern.fullmatch(value):
        versions.add(value)

visit(data)
for version in sorted(versions):
    print(version)
'
}

wse_query_installed_python_versions() {
  local manager="$1"
  local manager_output

  case "$manager" in
    proto)
      manager_output="$(proto versions python --installed --json)" || {
        wse_report_error "Unable to inspect Python versions installed through proto."
        return 1
      }
      ;;
    mise)
      manager_output="$(mise ls --installed --json python)" || {
        wse_report_error "Unable to inspect Python versions installed through mise."
        return 1
      }
      ;;
    *)
      wse_report_error "No supported Python manager is selected."
      return 1
      ;;
  esac
  printf '%s\n' "$manager_output" | wse_parse_installed_python_versions
}

wse_get_installed_python_versions() {
  wse_query_installed_python_versions "${1:-$WSE_PYTHON_MANAGER}"
}

# Select only the approved Python pin; other installed versions never substitute for it.
wse_choose_installed_python_version() {
  local installed_versions="$1"
  local installed_version

  while IFS= read -r installed_version; do
    if [[ "$installed_version" == "$WSE_PYTHON_VERSION" ]]; then
      printf '%s\n' "$WSE_PYTHON_VERSION"
      return 0
    fi
  done <<< "$installed_versions"
  return 1
}

# Run Python using the selected version manager and interpreter version.
wse_run_managed_python() {
  local python_version="${WSE_SELECTED_PYTHON_VERSION:-$WSE_PYTHON_VERSION}"

  case "$WSE_PYTHON_MANAGER" in
    proto)
      proto run python "$python_version" -- "$@"
      ;;
    mise)
      mise exec "python@${python_version}" -- python "$@"
      ;;
    *)
      wse_report_error "No supported Python manager is selected."
      return 1
      ;;
  esac
}

# Validate the CPython minor ABI required by the installer's wheels.
wse_require_python_abi() {
  local expected_minor="$1"
  local label="$2"
  local implementation
  local actual_minor
  local runtime_details
  local -a runtime_components=()
  shift 2

  runtime_details="$("$@" -c 'import platform, sys; print(platform.python_implementation()); print(f"{sys.version_info.major}.{sys.version_info.minor}")')" || {
    wse_report_error "Unable to inspect the Python ABI for $label."
    return 1
  }
  mapfile -t runtime_components <<< "$runtime_details"
  implementation="${runtime_components[0]:-unknown}"
  actual_minor="${runtime_components[1]:-unknown}"
  if [[ "${#runtime_components[@]}" -ne 2 \
    || "$implementation" != "CPython" \
    || "$actual_minor" != "$expected_minor" ]]; then
    wse_report_error "$label requires CPython ${expected_minor}.x wheels, but its interpreter uses ${implementation} ${actual_minor}; no ABI-specific packages were installed."
    return 1
  fi
}

wse_require_managed_python_abi() {
  local expected_minor="$1"
  local label="$2"

  wse_require_python_abi "$expected_minor" "$label" wse_run_managed_python
}

# Reuse the exact approved managed Python version or install it when absent.
wse_install_managed_python() {
  local installed_versions
  local is_existing=false
  local python_output
  installed_versions="$(wse_get_installed_python_versions)" || return $?
  installed_versions="$(wse_get_installed_python_versions)" || return $?
  if WSE_SELECTED_PYTHON_VERSION="$(wse_choose_installed_python_version "$installed_versions")"; then
    is_existing=true
  else
    WSE_SELECTED_PYTHON_VERSION="$WSE_PYTHON_VERSION"
    case "$WSE_PYTHON_MANAGER" in
      proto)
        wse_run_required "Python ${WSE_PYTHON_VERSION} installation via proto" \
          proto install python "$WSE_PYTHON_VERSION" || return $?
        ;;
      mise)
        wse_run_required "Python ${WSE_PYTHON_VERSION} installation via mise" \
          mise install "python@${WSE_PYTHON_VERSION}" || return $?
        ;;
      *)
        wse_report_error "No supported Python manager is selected."
        return 1
        ;;
    esac
  fi

  python_output="$(wse_run_managed_python --version 2>&1)" || {
    wse_report_error "The selected Python manager could not run Python ${WSE_SELECTED_PYTHON_VERSION}."
    printf '%s\n' "$python_output" >&2
    return 1
  }
  if [[ "$python_output" != "Python ${WSE_SELECTED_PYTHON_VERSION}" ]]; then
    wse_report_error "The Python manager returned an unexpected interpreter: $python_output"
    return 1
  fi
  wse_require_managed_python_abi "${WSE_PYTHON_VERSION%.*}" "Managed Python" || return $?
  if [[ "$is_existing" == "true" ]]; then
    wse_log "✅️INFO" "python" "Existing managed Python ${WSE_SELECTED_PYTHON_VERSION} detected; preserving its version." || return $?
  else
    wse_log "✅️INFO" "python" "Python ${WSE_SELECTED_PYTHON_VERSION} was installed and is ready." || return $?
  fi
}

# Reject Python ABIs that cannot use the installer's CPython-specific wheels.
wse_require_python_minor_version() {
  local python_binary="$1"
  local expected_minor="$2"
  local label="$3"

  wse_require_python_abi "$expected_minor" "$label" "$python_binary"
}

# Create or reuse an app-local virtual environment without replacing a different Python.
wse_create_virtualenv() {
  local venv_directory="$1"

  if [[ -e "$venv_directory" || -L "$venv_directory" ]]; then
    wse_validate_virtualenv "$venv_directory" "application" || return $?
    return 0
  fi
  mkdir -p -- "$(dirname -- "$venv_directory")" || {
    wse_report_error "Unable to create the application directory for $venv_directory."
    return 1
  }
  wse_run_required "Virtual environment creation at $venv_directory" \
    wse_run_managed_python -m venv "$venv_directory" || return $?
  wse_validate_virtualenv "$venv_directory" "application"
}

# Clone and pin an upstream source tree without changing an existing checkout.
wse_ensure_git_checkout() {
  local directory="$1"
  local repository="$2"
  local commit="$3"
  local label="$4"
  local staging_directory
  local checkout_directory
  local checked_out_commit

  if [[ -e "$directory" || -L "$directory" ]]; then
    wse_validate_git_checkout "$directory" "$commit" "$label" || return $?
    return 0
  fi
  mkdir -p -- "$(dirname -- "$directory")" || {
    wse_report_error "Unable to create the parent directory for $label."
    return 1
  }
  wse_make_temp_dir "${label//[^a-zA-Z0-9]/-}" || {
    wse_report_error "Unable to create a staging directory for $label."
    return 1
  }
  staging_directory="$WSE_NEW_TEMP_PATH"
  checkout_directory="${staging_directory}/checkout"
  wse_run_required "$label source initialization" git init --quiet "$checkout_directory" || return $?
  wse_run_required "$label upstream registration" git -C "$checkout_directory" remote add origin "$repository" || return $?
  wse_run_required "$label pinned source download" \
    git -C "$checkout_directory" fetch --quiet --depth 1 --no-tags origin "$commit" || return $?
  wse_run_required "$label pinned checkout" \
    git -C "$checkout_directory" checkout --quiet --detach FETCH_HEAD || return $?
  checked_out_commit="$(git -C "$checkout_directory" rev-parse HEAD)" || {
    wse_report_error "Unable to verify the $label checkout."
    return 1
  }
  if [[ "$checked_out_commit" != "$commit" ]]; then
    wse_report_error "$label source resolved to unexpected commit $checked_out_commit."
    return 1
  fi
  if [[ -e "$directory" || -L "$directory" ]]; then
    wse_report_error "$label install path appeared during installation; it was left unchanged."
    return 1
  fi
  wse_run_required "$label installation" mv -- "$checkout_directory" "$directory" || return $?
}

# Write exact PyTorch constraints for both image-generation environments.
wse_write_image_constraints() {
  local destination="$1"

  printf '%s\n' \
    "torch==${WSE_IMAGE_TORCH_VERSION}" \
    "torchvision==${WSE_IMAGE_TORCHVISION_VERSION}" \
    "triton==${WSE_IMAGE_TRITON_VERSION}" \
    "torchaudio==${WSE_IMAGE_TORCHAUDIO_VERSION}" > "$destination" || {
      wse_report_error "Unable to write PyTorch constraints for image generation."
      return 1
    }
}

# Install AMD's exact ROCm 7.2.1 wheels before resolving the app's other requirements.
wse_install_image_pytorch() {
  local python_binary="$1"
  local requirements_file="$2"
  local constraints_file="$3"
  local label="$4"
  local -a wheel_urls=(
    "${WSE_IMAGE_WHEEL_INDEX_URL}torch-${WSE_IMAGE_TORCH_VERSION/+/%2B}-cp312-cp312-linux_x86_64.whl"
    "${WSE_IMAGE_WHEEL_INDEX_URL}torchvision-${WSE_IMAGE_TORCHVISION_VERSION/+/%2B}-cp312-cp312-linux_x86_64.whl"
    "${WSE_IMAGE_WHEEL_INDEX_URL}triton-${WSE_IMAGE_TRITON_VERSION/+/%2B}-cp312-cp312-linux_x86_64.whl"
    "${WSE_IMAGE_WHEEL_INDEX_URL}torchaudio-${WSE_IMAGE_TORCHAUDIO_VERSION/+/%2B}-cp312-cp312-linux_x86_64.whl"
  )

  wse_require_python_minor_version "$python_binary" "3.12" "$label PyTorch" || return $?
  wse_run_required "$label pinned AMD PyTorch wheel installation" \
    "$python_binary" -m pip install --constraint "$constraints_file" "${wheel_urls[@]}" || return $?
  wse_run_required "$label pinned requirements installation" \
    "$python_binary" -m pip install --constraint "$constraints_file" -r "$requirements_file" || return $?
}

# Verify that the selected PyTorch package can execute a real operation on the AMD GPU.
wse_smoke_python_gpu() {
  local python_binary="$1"
  local label="$2"

  "$python_binary" -c '
import sys
import torch

label = sys.argv[1]
if torch.version.hip is None:
    raise SystemExit(f"{label}: PyTorch is not a ROCm build")
if not torch.cuda.is_available():
    raise SystemExit(f"{label}: ROCm GPU is not available")
device = torch.device("cuda:0")
left = torch.ones((8, 8), device=device)
result = left @ left
torch.cuda.synchronize()
if result.sum().item() != 512:
    raise SystemExit(f"{label}: GPU matrix operation returned an unexpected result")
print(f"{label}: PyTorch {torch.__version__}, ROCm {torch.version.hip}, {torch.cuda.get_device_name(0)}")
' "$label"
}

# Resolve a git checkout's label from local HEAD only; commit identifiers never leave this function.
wse_resolve_git_app_label() {
  local app_directory="$1"
  local approved_commit="$2"
  local approved_label="$3"
  local head_commit
  local git_prefix

  if ! git_prefix="$(git -C "$app_directory" rev-parse --show-prefix 2>/dev/null)"; then
    WSE_APP_LABEL_REASON="the local source revision could not be read"
    return 0
  fi
  if [[ -n "$git_prefix" ]]; then
    WSE_APP_LABEL_REASON="the application directory is not the application repository root"
    return 0
  fi
  if ! head_commit="$(git -C "$app_directory" rev-parse HEAD 2>/dev/null)"; then
    WSE_APP_LABEL_REASON="the local source revision could not be read"
    return 0
  fi
  if [[ "$head_commit" == "$approved_commit" ]]; then
    WSE_APP_LABEL="$approved_label"
  else
    WSE_APP_LABEL_REASON="the local source revision differs from the approved revision"
  fi
}

# Set WSE_APP_LABEL to a release label, "approved revision", or UNKNOWN (with WSE_APP_LABEL_REASON).
wse_resolve_local_app_label() {
  local application="$1"
  local version_output
  local package_version
  local label

  WSE_APP_LABEL="UNKNOWN"
  WSE_APP_LABEL_REASON="the installed release version could not be read"
  case "$application" in
    "llama.cpp")
      wse_resolve_git_app_label "$WSE_LLAMA_CPP_DIR" "$WSE_LLAMA_CPP_COMMIT" "$WSE_LLAMA_CPP_VERSION"
      ;;
    ComfyUI)
      wse_resolve_git_app_label "$WSE_COMFYUI_DIR" "$WSE_COMFYUI_COMMIT" "$WSE_COMFYUI_VERSION"
      ;;
    SD.Next)
      wse_resolve_git_app_label "$WSE_SDNEXT_DIR" "$WSE_SDNEXT_COMMIT" "approved revision"
      ;;
    Ollama)
      if version_output="$("${WSE_OLLAMA_DIR}/bin/ollama" --version 2>/dev/null)" \
        && label="$(wse_extract_display_version "$version_output")"; then
        WSE_APP_LABEL="$label"
      fi
      ;;
    vLLM)
      if package_version="$(wse_get_python_package_version "${WSE_VLLM_DIR}/venv/bin/python" vllm 2>/dev/null)" \
        && [[ "$package_version" != "__missing__" ]] \
        && label="$(wse_clean_display_version "$package_version")"; then
        WSE_APP_LABEL="$label"
      fi
      ;;
  esac
}

# Report an existing application's installed label before reusing it; this never changes the install result.
wse_report_existing_application() {
  local application="$1"
  local log_module="$2"

  wse_resolve_local_app_label "$application"
  wse_log "✅️INFO" "$log_module" "Existing ${application} installation detected (version: ${WSE_APP_LABEL}); preserving it and skipping installation." || return $?
}

# Verify the vLLM module imports and its PyTorch runtime executes on the AMD GPU.
wse_smoke_vllm() {
  local python_binary="${WSE_VLLM_DIR}/venv/bin/python"

  wse_with_vllm_mpi_runtime wse_run_required "vLLM module import" \
    "$python_binary" -c 'import vllm; print(vllm.__version__)' || return $?
  wse_with_vllm_mpi_runtime wse_smoke_python_gpu "$python_binary" "vLLM"
}

# Verify llama.cpp's HIP build exposes the expected AMD device without loading a model.
wse_smoke_llama_cpp() {
  local executable="$1"
  local device_output

  if ! device_output="$(wse_run_with_rocm "$executable" --list-devices 2>&1)"; then
    wse_report_error "llama.cpp device enumeration failed."
    printf '%s\n' "$device_output" >&2
    return 1
  fi
  if ! grep -Eiq 'HIP|gfx1151|AMD' <<< "$device_output"; then
    wse_report_error "llama.cpp did not enumerate an AMD HIP device."
    printf '%s\n' "$device_output" >&2
    return 1
  fi
  wse_log "✅️INFO" "llama.cpp" "The pinned HIP build enumerated an AMD device without downloading a model." || return $?
}

# Build the pinned llama.cpp checkout for gfx1151 and validate its no-model GPU path.
wse_install_llama_cpp() {
  local build_directory="${WSE_BUILD_DIR}/llama.cpp"
  local llama_cli="${build_directory}/bin/llama-cli"

  if [[ "$WSE_EXISTING_LLAMA_CPP" == "true" ]]; then
    wse_report_existing_application "llama.cpp" "llama.cpp" || return $?
    wse_smoke_llama_cpp "$llama_cli"
    return $?
  fi
  wse_log "✅️INFO" "llama.cpp" "Preparing ${WSE_LLAMA_CPP_VERSION}." || return $?
  wse_ensure_git_checkout "$WSE_LLAMA_CPP_DIR" "$WSE_LLAMA_CPP_REPOSITORY" \
    "$WSE_LLAMA_CPP_COMMIT" "llama.cpp" || return $?
  if [[ ! -x "$llama_cli" ]]; then
    wse_run_required "llama.cpp HIP CMake configuration" \
      wse_run_with_rocm cmake -S "$WSE_LLAMA_CPP_DIR" -B "$build_directory" -G Ninja \
      -DGGML_HIP=ON -DAMDGPU_TARGETS=gfx1151 -DCMAKE_PREFIX_PATH="$WSE_ROCM_PREFIX" || return $?
    wse_run_required "llama.cpp HIP build" \
      wse_run_with_rocm cmake --build "$build_directory" --target llama-cli --parallel 4 || return $?
  fi
  if [[ ! -x "$llama_cli" ]]; then
    wse_report_error "llama.cpp did not produce the expected llama-cli executable."
    return 1
  fi
  wse_smoke_llama_cpp "$llama_cli"
}

# Download a pinned Ollama archive, reusing it only after verifying its checksum.
wse_download_ollama_archive() {
  local archive_kind="${1:-}"
  local archive_name
  local expected_sha256
  local archive_url
  local archive_path
  local staging_directory

  case "$archive_kind" in
    base)
      archive_name="$WSE_OLLAMA_BASE_ARCHIVE_NAME"
      expected_sha256="$WSE_OLLAMA_BASE_SHA256"
      archive_url="$WSE_OLLAMA_BASE_ARCHIVE_URL"
      ;;
    rocm)
      archive_name="$WSE_OLLAMA_ROCM_ARCHIVE_NAME"
      expected_sha256="$WSE_OLLAMA_ROCM_SHA256"
      archive_url="$WSE_OLLAMA_ROCM_ARCHIVE_URL"
      ;;
    *)
      wse_report_error "Unsupported Ollama archive type: ${archive_kind:-<empty>}."
      return 1
      ;;
  esac
  archive_path="${WSE_CACHE_DIR}/ollama-${WSE_OLLAMA_VERSION}-${archive_kind}.tar.zst"

  if [[ -L "$archive_path" ]]; then
    wse_report_error "Cached Ollama archive path is a symlink; it was left unchanged: $archive_path"
    return 1
  fi
  if [[ -e "$archive_path" ]]; then
    if ! printf '%s  %s\n' "$expected_sha256" "$archive_path" | sha256sum --check --status; then
      wse_report_error "Cached Ollama ${archive_kind} archive has an invalid SHA-256; it was left unchanged: $archive_path"
      return 1
    fi
    WSE_NEW_TEMP_PATH="$archive_path"
    return 0
  fi
  wse_make_temp_dir ollama-download || {
    wse_report_error "Unable to create an Ollama download staging directory."
    return 1
  }
  staging_directory="$WSE_NEW_TEMP_PATH"
  wse_run_required "Ollama ${WSE_OLLAMA_VERSION} ${archive_kind} archive download" \
    curl --fail --location --retry 3 --show-error --output "${staging_directory}/${archive_name}" \
      "$archive_url" || return $?
  if ! printf '%s  %s\n' "$expected_sha256" "${staging_directory}/${archive_name}" \
    | sha256sum --check --status; then
    wse_report_error "Downloaded Ollama ${archive_kind} archive failed SHA-256 validation."
    return 1
  fi
  if [[ -e "$archive_path" ]]; then
    wse_report_error "Ollama ${archive_kind} archive cache path appeared during download; it was left unchanged."
    return 1
  fi
  wse_run_required "Verified Ollama ${archive_kind} archive caching" \
    mv -- "${staging_directory}/${archive_name}" "$archive_path" || return $?
  WSE_NEW_TEMP_PATH="$archive_path"
}

# Download the pinned Open MPI source archive and reuse it only after checksum verification.
wse_download_vllm_openmpi_archive() {
  local archive_path="${WSE_CACHE_DIR}/${WSE_VLLM_OPENMPI_ARCHIVE_NAME}"
  local staging_directory

  if [[ -L "$archive_path" ]]; then
    wse_report_error "Cached Open MPI archive path is a symlink; it was left unchanged: $archive_path"
    return 1
  fi
  if [[ -e "$archive_path" ]]; then
    if ! printf '%s  %s\n' "$WSE_VLLM_OPENMPI_SHA256" "$archive_path" | sha256sum --check --status; then
      wse_report_error "Cached Open MPI source archive has an invalid SHA-256; it was left unchanged: $archive_path"
      return 1
    fi
    WSE_NEW_TEMP_PATH="$archive_path"
    return 0
  fi

  wse_make_temp_dir vllm-openmpi-download || {
    wse_report_error "Unable to create an Open MPI download staging directory."
    return 1
  }
  staging_directory="$WSE_NEW_TEMP_PATH"
  wse_run_required "Open MPI ${WSE_VLLM_OPENMPI_VERSION} source archive download" \
    curl --fail --location --retry 3 --show-error \
      --output "${staging_directory}/${WSE_VLLM_OPENMPI_ARCHIVE_NAME}" \
      "$WSE_VLLM_OPENMPI_ARCHIVE_URL" || return $?
  if ! printf '%s  %s\n' "$WSE_VLLM_OPENMPI_SHA256" \
    "${staging_directory}/${WSE_VLLM_OPENMPI_ARCHIVE_NAME}" | sha256sum --check --status; then
    wse_report_error "Downloaded Open MPI source archive failed SHA-256 validation."
    return 1
  fi
  if [[ -e "$archive_path" || -L "$archive_path" ]]; then
    wse_report_error "Open MPI archive cache path appeared during download; it was left unchanged."
    return 1
  fi
  wse_run_required "Verified Open MPI source archive caching" \
    mv -- "${staging_directory}/${WSE_VLLM_OPENMPI_ARCHIVE_NAME}" "$archive_path" || return $?
  WSE_NEW_TEMP_PATH="$archive_path"
}

# Run a command with an isolated Open MPI prefix and its dynamic-loader environment.
wse_run_with_openmpi_prefix() {
  local prefix="$1"
  shift

  (
    export OPAL_PREFIX="$prefix"
    export LD_LIBRARY_PATH="${prefix}/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
    export PATH="${prefix}/bin:${PATH:-}"
    "$@"
  )
}

# Run vLLM operations with the selected project-local runtime when the host binding is absent.
wse_with_vllm_mpi_runtime() {
  case "$WSE_VLLM_MPI_MODE" in
    local)
      wse_run_with_openmpi_prefix "$WSE_VLLM_MPI_DIR" "$@"
      ;;
    host)
      "$@"
      ;;
    *)
      wse_report_error "The vLLM MPI runtime was not selected before its smoke test."
      return 1
      ;;
  esac
}

# Verify the Open MPI 4 C++ binding and runtime tools at a candidate prefix.
wse_validate_vllm_openmpi_runtime() {
  local prefix="$1"
  local label="$2"
  local version_output
  local status

  wse_validate_local_directory "$prefix" "$label" false || return $?
  if [[ ! -r "$prefix" || ! -x "$prefix" ]]; then
    wse_report_error "Existing $label directory cannot be inspected: $prefix"
    return 1
  fi
  if [[ ! -x "${prefix}/bin/ompi_info" || ! -s "${prefix}/lib/libmpi_cxx.so.40" ]]; then
    wse_report_error "Existing $label is incomplete; it was left unchanged: $prefix"
    return 1
  fi
  if version_output="$(wse_run_with_openmpi_prefix "$prefix" "${prefix}/bin/ompi_info" --version 2>&1)"; then
    :
  else
    status=$?
    wse_report_error "Unable to inspect $label (exit status $status); it was left unchanged: $prefix"
    printf '%s\n' "$version_output" >&2
    return "$status"
  fi
  if [[ "$version_output" != *"Open MPI v4."* ]]; then
    wse_report_error "$label is not an Open MPI 4 runtime; it was left unchanged: $prefix"
    printf '%s\n' "$version_output" >&2
    return 1
  fi
  if wse_run_with_openmpi_prefix "$prefix" python3 -c \
    'import ctypes, sys; ctypes.CDLL(sys.argv[1])' "${prefix}/lib/libmpi_cxx.so.40"; then
    :
  else
    status=$?
    wse_report_error "The Open MPI C++ binding in $label could not be loaded (exit status $status); it was left unchanged."
    return "$status"
  fi
  wse_log "✅️INFO" "vllm" "${label} Open MPI runtime validated (${version_output%%$'\n'*})." || return $?
}

# Distinguish an unavailable host binding from a failure to run the runtime probe.
wse_probe_host_openmpi_cxx() {
  local probe_error
  local status

  if ! wse_command_available python3; then
    wse_report_error "System python3 is unavailable for checking the host Open MPI C++ binding."
    return 2
  fi
  if ! python3 -c 'import ctypes' >/dev/null 2>&1; then
    wse_report_error "System python3 cannot import ctypes to check the host Open MPI C++ binding."
    return 2
  fi
  if probe_error="$(python3 -c 'import ctypes; ctypes.CDLL("libmpi_cxx.so.40")' 2>&1)"; then
    return 0
  else
    status=$?
  fi
  if [[ "$probe_error" == *"OSError:"* ]]; then
    wse_log "✅️INFO" "vllm" "Host Open MPI C++ binding is not loadable: ${probe_error%%$'\n'*}" || return 2
    return 1
  fi
  wse_report_error "Unable to probe the host Open MPI C++ binding (exit status $status)."
  printf '%s\n' "$probe_error" >&2
  return "$status"
}

# Build Open MPI in a staged project-local prefix without replacing an existing target.
wse_install_vllm_openmpi_runtime() {
  local archive_path
  local staging_directory
  local source_parent
  local source_directory
  local destdir
  local staged_prefix

  wse_download_vllm_openmpi_archive || return $?
  archive_path="$WSE_NEW_TEMP_PATH"
  wse_validate_local_directory "$WSE_VLLM_MPI_PARENT" "vLLM MPI runtime root" false || return $?
  if [[ -d "$WSE_VLLM_MPI_PARENT" \
    && ( ! -r "$WSE_VLLM_MPI_PARENT" || ! -x "$WSE_VLLM_MPI_PARENT" || ! -w "$WSE_VLLM_MPI_PARENT" ) ]]; then
    wse_report_error "Existing vLLM MPI runtime root is not readable, searchable, and writable: $WSE_VLLM_MPI_PARENT"
    return 1
  fi
  mkdir -p -- "$WSE_VLLM_MPI_PARENT" || {
    wse_report_error "Unable to create the vLLM MPI runtime root: $WSE_VLLM_MPI_PARENT"
    return 1
  }
  if [[ -e "$WSE_VLLM_MPI_DIR" || -L "$WSE_VLLM_MPI_DIR" ]]; then
    wse_report_error "The vLLM MPI runtime target appeared before installation; it was left unchanged: $WSE_VLLM_MPI_DIR"
    return 1
  fi
  wse_make_vllm_openmpi_stage_dir || {
    wse_report_error "Unable to create an Open MPI build staging directory."
    return 1
  }
  staging_directory="$WSE_NEW_TEMP_PATH"
  source_parent="${staging_directory}/source"
  source_directory="${source_parent}/openmpi-${WSE_VLLM_OPENMPI_VERSION}"
  destdir="${staging_directory}/dest"
  mkdir -p -- "$source_parent" "$destdir" || {
    wse_report_error "Unable to prepare Open MPI source and install staging directories."
    return 1
  }
  wse_run_required "Open MPI ${WSE_VLLM_OPENMPI_VERSION} source extraction" \
    tar -xjf "$archive_path" -C "$source_parent" || return $?
  if [[ ! -d "$source_directory" || -L "$source_directory" || ! -x "${source_directory}/configure" ]]; then
    wse_report_error "The verified Open MPI source archive has an unexpected layout."
    return 1
  fi

  (
    cd -- "$source_directory" || exit $?
    wse_run_required "Open MPI ${WSE_VLLM_OPENMPI_VERSION} configuration" \
      ./configure \
        --prefix="$WSE_VLLM_MPI_DIR" \
        --sysconfdir="${WSE_VLLM_MPI_DIR}/etc" \
        --enable-mpi-cxx \
        --disable-mpi-fortran \
        --with-pmix=internal \
        --with-hwloc=internal \
        --with-libevent=internal || exit $?
    wse_run_required "Open MPI ${WSE_VLLM_OPENMPI_VERSION} build" make -j4 || exit $?
    wse_run_required "Open MPI ${WSE_VLLM_OPENMPI_VERSION} staged installation" \
      make install "DESTDIR=${destdir}" || exit $?
  ) || return $?

  staged_prefix="${destdir}${WSE_VLLM_MPI_DIR}"
  wse_validate_vllm_openmpi_runtime "$staged_prefix" "staged Open MPI ${WSE_VLLM_OPENMPI_VERSION}" || return $?
  if [[ -e "$WSE_VLLM_MPI_DIR" || -L "$WSE_VLLM_MPI_DIR" ]]; then
    wse_report_error "The vLLM MPI runtime target appeared during installation; it was left unchanged: $WSE_VLLM_MPI_DIR"
    return 1
  fi
  wse_run_required "Open MPI ${WSE_VLLM_OPENMPI_VERSION} local runtime publish" \
    mv -- "$staged_prefix" "$WSE_VLLM_MPI_DIR" || return $?
  wse_validate_vllm_openmpi_runtime "$WSE_VLLM_MPI_DIR" "published Open MPI ${WSE_VLLM_OPENMPI_VERSION}" || return $?
  wse_log "✅️INFO" "vllm" "Installed the project-local Open MPI ${WSE_VLLM_OPENMPI_VERSION} C++ runtime." || return $?
}

# Reuse a compatible local runtime first, then a host binding, and build only when both are absent.
wse_ensure_vllm_openmpi_runtime() {
  local status

  WSE_VLLM_MPI_MODE=""
  [[ -n "$WSE_VLLM_MPI_DIR" ]] || wse_set_project_paths || return 1
  wse_validate_update_local_directory "$WSE_VLLM_MPI_PARENT" "vLLM MPI runtime root" || return $?
  wse_validate_local_directory "$WSE_VLLM_MPI_DIR" "vLLM MPI runtime" false || return $?
  if [[ -e "$WSE_VLLM_MPI_DIR" || -L "$WSE_VLLM_MPI_DIR" ]]; then
    wse_validate_vllm_openmpi_runtime "$WSE_VLLM_MPI_DIR" "existing vLLM MPI runtime" || return $?
    WSE_VLLM_MPI_MODE="local"
    wse_log "✅️INFO" "vllm" "Existing compatible project-local Open MPI runtime detected; preserving it." || return $?
    return 0
  fi
  if wse_probe_host_openmpi_cxx; then
    WSE_VLLM_MPI_MODE="host"
    wse_log "✅️INFO" "vllm" "The host Open MPI C++ binding is loadable; preserving the host runtime." || return $?
    return 0
  else
    status=$?
  fi
  ((status == 1)) || return "$status"
  wse_log "✅️INFO" "vllm" "No loadable host Open MPI C++ binding was found; preparing the pinned project-local runtime." || return $?
  wse_install_vllm_openmpi_runtime || return $?
  WSE_VLLM_MPI_MODE="local"
}

# Create a sourceable helper without replacing user-owned files at its target.
wse_ensure_vllm_activation_helper() {
  local activation_script="${WSE_VLLM_DIR}/venv/bin/activate"
  local staging_directory
  local staged_helper

  [[ -n "$WSE_VLLM_ENV_HELPER" ]] || wse_set_project_paths || return 1
  wse_validate_local_file "$activation_script" "vLLM virtual-environment activation script" || return $?
  if [[ ! -r "$activation_script" ]]; then
    wse_report_error "The vLLM virtual-environment activation script is unavailable: $activation_script"
    return 1
  fi
  wse_validate_local_file "$WSE_VLLM_ENV_HELPER" "vLLM activation helper" || return $?
  wse_make_temp_dir vllm-activation-helper || {
    wse_report_error "Unable to create a vLLM activation-helper staging directory."
    return 1
  }
  staging_directory="$WSE_NEW_TEMP_PATH"
  staged_helper="${staging_directory}/activate-vllm.sh"
  {
    printf '#!/usr/bin/env bash\n'
    printf 'if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then\n'
    printf '  printf "Source this file instead of executing it: source %%s\\n" "$0" >&2\n'
    printf '  exit 1\n'
    printf 'fi\n'
    printf 'source %q\n' "$activation_script"
    printf 'if [[ -e %q || -L %q ]]; then\n' "$WSE_VLLM_MPI_DIR" "$WSE_VLLM_MPI_DIR"
    printf '  if [[ -L %q || ! -d %q || ! -x %q || ! -s %q ]]; then\n' \
      "$WSE_VLLM_MPI_DIR" "$WSE_VLLM_MPI_DIR" \
      "${WSE_VLLM_MPI_DIR}/bin/ompi_info" "${WSE_VLLM_MPI_DIR}/lib/libmpi_cxx.so.40"
    printf '    printf "Existing local vLLM MPI runtime is incomplete: %%s\\n" %q >&2\n' "$WSE_VLLM_MPI_DIR"
    printf '    return 1\n'
    printf '  fi\n'
    printf '  export OPAL_PREFIX=%q\n' "$WSE_VLLM_MPI_DIR"
    printf '  export LD_LIBRARY_PATH=%q${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}\n' "${WSE_VLLM_MPI_DIR}/lib"
    printf '  export PATH=%q${PATH:+:$PATH}\n' "${WSE_VLLM_MPI_DIR}/bin"
    printf 'fi\n'
  } > "$staged_helper" || {
    wse_report_error "Unable to write the vLLM activation helper."
    return 1
  }
  chmod 0644 -- "$staged_helper" || {
    wse_report_error "Unable to set permissions on the vLLM activation helper."
    return 1
  }
  if [[ -e "$WSE_VLLM_ENV_HELPER" || -L "$WSE_VLLM_ENV_HELPER" ]]; then
    if cmp -s -- "$staged_helper" "$WSE_VLLM_ENV_HELPER"; then
      wse_log "✅️INFO" "vllm" "Existing vLLM activation helper matches; preserving it." || return $?
      return 0
    fi
    wse_report_error "Existing vLLM activation helper differs from the required helper; it was left unchanged: $WSE_VLLM_ENV_HELPER"
    return 1
  fi
  wse_run_required "vLLM activation helper publish" \
    mv -- "$staged_helper" "$WSE_VLLM_ENV_HELPER" || return $?
  wse_log "✅️INFO" "vllm" "Created the vLLM activation helper at $WSE_VLLM_ENV_HELPER." || return $?
}

# Parse the exact semantic version returned by Ollama's version endpoint.
wse_parse_ollama_api_version() {
  python3 -c '
import json
import sys

try:
    payload = json.loads(sys.argv[1])
except (json.JSONDecodeError, UnicodeDecodeError) as error:
    print(f"Invalid Ollama version response: {error}", file=sys.stderr)
    raise SystemExit(1)

version = payload.get("version") if isinstance(payload, dict) else None
if not isinstance(version, str) or not version:
    print("Invalid Ollama version response: version is missing", file=sys.stderr)
    raise SystemExit(1)
print(version)
' "$1"
}

# Start the Ollama daemon on loopback and verify its version API without downloading a model.
wse_smoke_ollama() {
  local executable="${WSE_OLLAMA_DIR}/bin/ollama"
  local version_output
  local expected_version
  local api_version
  local port
  local staging_directory
  local server_log
  local response=""
  local process_id
  local attempt

  version_output="$("$executable" --version 2>&1)" || {
    wse_report_error "Ollama version check failed."
    return 1
  }
  if [[ "$version_output" =~ ([0-9]+\.[0-9]+\.[0-9]+) ]]; then
    expected_version="${BASH_REMATCH[1]}"
  else
    wse_report_error "Unable to determine the installed Ollama version: $version_output"
    return 1
  fi
  port="$(python3 -c 'import socket; s=socket.socket(); s.bind(("127.0.0.1", 0)); print(s.getsockname()[1]); s.close()')" || {
    wse_report_error "Unable to allocate a loopback port for the Ollama smoke test."
    return 1
  }
  wse_make_temp_dir ollama-smoke || {
    wse_report_error "Unable to create an Ollama smoke-test directory."
    return 1
  }
  staging_directory="$WSE_NEW_TEMP_PATH"
  server_log="${staging_directory}/server.log"
  OLLAMA_HOST="127.0.0.1:${port}" \
    OLLAMA_MODELS="${WSE_OLLAMA_DIR}/models" \
    "$executable" serve > "$server_log" 2>&1 &
  process_id=$!
  WSE_BACKGROUND_PIDS+=("$process_id")

  for ((attempt = 0; attempt < 30; attempt += 1)); do
    if response="$(curl --fail --silent --show-error --connect-timeout 1 \
      "http://127.0.0.1:${port}/api/version" 2>/dev/null)"; then
      break
    fi
    if ! kill -0 "$process_id" 2>/dev/null; then
      wse_report_error "Ollama server stopped before its version endpoint became available."
      cat "$server_log" >&2
      wse_stop_background_process "$process_id" || return 1
      return 1
    fi
    sleep 1
  done

  api_version="$(wse_parse_ollama_api_version "$response")" || {
    wse_report_error "Unable to inspect the Ollama version API response."
    printf '%s\n' "$response" >&2
    wse_stop_background_process "$process_id" || return 1
    return 1
  }
  if [[ "$api_version" != "$expected_version" ]]; then
    wse_report_error "Ollama server version ${api_version} does not match the installed CLI version ${expected_version}."
    cat "$server_log" >&2
    wse_stop_background_process "$process_id" || return 1
    return 1
  fi
  wse_stop_background_process "$process_id" || return $?
  wse_log "✅️INFO" "ollama" "Ollama ${expected_version} daemon API started successfully; model inference was not tested." || return $?
}

# Combine Ollama's checksum-pinned base and ROCm archives before testing daemon startup.
wse_install_ollama() {
  local base_archive_path
  local rocm_archive_path
  local staging_directory
  local extraction_directory
  local ollama_binary="${WSE_OLLAMA_DIR}/bin/ollama"

  if [[ "$WSE_EXISTING_OLLAMA" == "true" ]]; then
    wse_report_existing_application "Ollama" "ollama" || return $?
    wse_smoke_ollama
    return $?
  fi
  wse_log "✅️INFO" "ollama" "Preparing Ollama ${WSE_OLLAMA_VERSION}." || return $?
  if [[ -x "$ollama_binary" ]]; then
    wse_smoke_ollama
    return $?
  fi
  wse_download_ollama_archive base || return $?
  base_archive_path="$WSE_NEW_TEMP_PATH"
  wse_download_ollama_archive rocm || return $?
  rocm_archive_path="$WSE_NEW_TEMP_PATH"
  wse_make_temp_dir ollama-extract || {
    wse_report_error "Unable to create an Ollama extraction directory."
    return 1
  }
  staging_directory="$WSE_NEW_TEMP_PATH"
  extraction_directory="${staging_directory}/extracted"
  mkdir -p -- "$extraction_directory" || {
    wse_report_error "Unable to prepare the Ollama extraction target."
    return 1
  }
  wse_run_required "Ollama base archive extraction" \
    tar --zstd -xf "$base_archive_path" -C "$extraction_directory" || return $?
  wse_run_required "Ollama ROCm archive extraction" \
    tar --zstd -xf "$rocm_archive_path" -C "$extraction_directory" || return $?
  if [[ ! -x "${extraction_directory}/bin/ollama" \
    || ! -d "${extraction_directory}/lib/ollama/rocm_v7_2" ]]; then
    wse_report_error "The verified Ollama archives have an unexpected combined layout."
    return 1
  fi
  if [[ -e "$WSE_OLLAMA_DIR" ]]; then
    wse_report_error "Ollama install path appeared during extraction; it was left unchanged."
    return 1
  fi
  wse_run_required "Ollama local installation" mv -- "$extraction_directory" "$WSE_OLLAMA_DIR" || return $?
  wse_smoke_ollama
}

# Install the pinned vLLM wheel and its matching isolated ROCm 7.2.3 runtime.
wse_install_vllm() {
  local venv_directory="${WSE_VLLM_DIR}/venv"
  local python_binary="${venv_directory}/bin/python"
  local constraints_directory
  local constraints_file

  if [[ "$WSE_EXISTING_VLLM" == "true" ]]; then
    wse_validate_virtualenv "$venv_directory" "vLLM" || return $?
    wse_require_python_minor_version "$python_binary" "${WSE_PYTHON_VERSION%.*}" "vLLM" || return $?
    wse_report_existing_application "vLLM" "vllm" || return $?
    wse_ensure_vllm_openmpi_runtime || return $?
    wse_ensure_vllm_activation_helper || return $?
    wse_smoke_vllm
    return $?
  fi
  wse_ensure_vllm_openmpi_runtime || return $?
  wse_log "✅️INFO" "vllm" "Preparing vLLM ${WSE_VLLM_VERSION} in its own Python environment." || return $?
  mkdir -p -- "$WSE_VLLM_DIR" || {
    wse_report_error "Unable to create the vLLM application directory."
    return 1
  }
  wse_create_virtualenv "$venv_directory" || return $?
  wse_require_python_minor_version "$python_binary" "3.12" "vLLM" || return $?
  wse_make_temp_dir vllm-constraints || {
    wse_report_error "Unable to create vLLM constraints staging."
    return 1
  }
  constraints_directory="$WSE_NEW_TEMP_PATH"
  constraints_file="${constraints_directory}/constraints.txt"
  printf '%s\n' \
    "torch==${WSE_VLLM_TORCH_VERSION}" \
    "triton==${WSE_VLLM_TRITON_VERSION}" \
    "torchvision==${WSE_VLLM_TORCHVISION_VERSION}" > "$constraints_file" || {
      wse_report_error "Unable to write vLLM dependency constraints."
      return 1
    }

  wse_run_required "Pinned vLLM wheel and dependency installation" \
    "$python_binary" -m pip install \
      --extra-index-url "$WSE_VLLM_WHEEL_INDEX" \
      --constraint "$constraints_file" \
      "vllm==${WSE_VLLM_VERSION}" || return $?
  wse_validate_python_package_pin "$python_binary" vllm "$WSE_VLLM_VERSION" vLLM || return $?
  wse_validate_python_package_pin "$python_binary" torch "$WSE_VLLM_TORCH_VERSION" vLLM || return $?
  wse_validate_python_package_pin "$python_binary" triton "$WSE_VLLM_TRITON_VERSION" vLLM || return $?
  wse_validate_python_package_pin "$python_binary" torchvision "$WSE_VLLM_TORCHVISION_VERSION" vLLM || return $?
  wse_ensure_vllm_activation_helper || return $?
  wse_smoke_vllm
}

# Smoke-test an application entry point and the GPU runtime without loading a model.
wse_smoke_image_application() {
  local label="$1"
  local app_directory="$2"
  local python_binary="$3"
  local entrypoint="$4"
  local entrypoint_path="${app_directory}/${entrypoint}"
  local smoke_directory
  local smoke_output

  if [[ ! -x "$python_binary" || ! -s "$python_binary" ]]; then
    wse_report_error "$label Python interpreter is missing, empty, or not executable: $python_binary"
    return 1
  fi
  wse_validate_local_file "$entrypoint_path" "$label" || return $?
  if [[ ! -s "$entrypoint_path" ]]; then
    wse_report_error "$label entrypoint is missing or empty: $entrypoint_path"
    return 1
  fi
  wse_make_temp_dir "${label//[^a-zA-Z0-9]/-}-smoke" || {
    wse_report_error "Unable to create the $label smoke-test directory."
    return 1
  }
  smoke_directory="$WSE_NEW_TEMP_PATH"
  smoke_output="${smoke_directory}/entrypoint.log"
  if ! (cd -- "$app_directory" \
    && wse_run_with_rocm "$python_binary" "$entrypoint" --help > "$smoke_output" 2>&1); then
    wse_report_error "$label no-model command-line smoke test failed."
    cat "$smoke_output" >&2
    return 1
  fi
  if [[ ! -s "$smoke_output" ]]; then
    wse_report_error "$label no-model command-line smoke test produced no output."
    return 1
  fi
  wse_run_with_rocm wse_smoke_python_gpu "$python_binary" "$label"
}

# Install ComfyUI at its pinned commit with an isolated AMD PyTorch environment.
wse_install_comfyui() {
  local venv_directory="${WSE_COMFYUI_DIR}/venv"
  local python_binary="${venv_directory}/bin/python"
  local constraints_directory
  local constraints_file
  local requirements_file="${WSE_COMFYUI_DIR}/requirements.txt"

  if [[ "$WSE_EXISTING_COMFYUI" == "true" ]]; then
    wse_validate_virtualenv "$venv_directory" "ComfyUI" || return $?
    wse_require_python_minor_version "$python_binary" "${WSE_PYTHON_VERSION%.*}" "ComfyUI" || return $?
    wse_report_existing_application "ComfyUI" "comfyui" || return $?
    wse_smoke_image_application "ComfyUI" "$WSE_COMFYUI_DIR" "$python_binary" main.py
    return $?
  fi
  wse_log "✅️INFO" "comfyui" "Preparing ComfyUI ${WSE_COMFYUI_VERSION}." || return $?
  wse_ensure_git_checkout "$WSE_COMFYUI_DIR" "$WSE_COMFYUI_REPOSITORY" \
    "$WSE_COMFYUI_COMMIT" "ComfyUI" || return $?
  wse_create_virtualenv "$venv_directory" || return $?
  wse_make_temp_dir comfyui-constraints || {
    wse_report_error "Unable to create ComfyUI constraints staging."
    return 1
  }
  constraints_directory="$WSE_NEW_TEMP_PATH"
  constraints_file="${constraints_directory}/constraints.txt"
  wse_write_image_constraints "$constraints_file" || return $?
  if [[ ! -f "$requirements_file" ]]; then
    wse_report_error "Pinned ComfyUI requirements file is missing: $requirements_file"
    return 1
  fi
  wse_install_image_pytorch "$python_binary" "$requirements_file" "$constraints_file" "ComfyUI" || return $?
  wse_validate_python_package_pin "$python_binary" torch "$WSE_IMAGE_TORCH_VERSION" ComfyUI || return $?
  wse_validate_python_package_pin "$python_binary" torchvision "$WSE_IMAGE_TORCHVISION_VERSION" ComfyUI || return $?
  wse_validate_python_package_pin "$python_binary" triton "$WSE_IMAGE_TRITON_VERSION" ComfyUI || return $?
  wse_validate_python_package_pin "$python_binary" torchaudio "$WSE_IMAGE_TORCHAUDIO_VERSION" ComfyUI || return $?
  wse_smoke_image_application "ComfyUI" "$WSE_COMFYUI_DIR" "$python_binary" main.py
}

# Smoke-test SD.Next's launcher and its isolated PyTorch GPU runtime without loading a model.
wse_smoke_sdnext_launcher() {
  local python_binary="${WSE_SDNEXT_DIR}/venv/bin/python"
  local smoke_library_path="${WSE_ROCM_PREFIX:-/opt/rocm}/lib:${WSE_SDNEXT_DIR}/venv/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
  local smoke_log

  wse_make_temp_dir sdnext-smoke || {
    wse_report_error "Unable to create SD.Next smoke-test staging."
    return 1
  }
  smoke_log="${WSE_NEW_TEMP_PATH}/launcher.log"
  if ! (cd -- "$WSE_SDNEXT_DIR" \
    && wse_run_with_rocm env \
      DISABLE_VENV_LIBS=1 \
      LD_LIBRARY_PATH="$smoke_library_path" \
      PYTHON="$python_binary" \
      bash ./webui.sh --help > "$smoke_log" 2>&1); then
    wse_report_error "SD.Next launcher smoke test failed."
    cat "$smoke_log" >&2
    return 1
  fi
  wse_run_with_rocm wse_smoke_python_gpu "$python_binary" "SD.Next"
}

# Install SD.Next at its pinned commit and preserve its launcher-compatible venv/ layout.
wse_install_sdnext() {
  local venv_directory="${WSE_SDNEXT_DIR}/venv"
  local python_binary="${venv_directory}/bin/python"
  local constraints_directory
  local constraints_file
  local requirements_file="${WSE_SDNEXT_DIR}/requirements.txt"

  if [[ "$WSE_EXISTING_SDNEXT" == "true" ]]; then
    wse_validate_virtualenv "$venv_directory" "SD.Next" || return $?
    wse_require_python_minor_version "$python_binary" "${WSE_PYTHON_VERSION%.*}" "SD.Next" || return $?
    wse_report_existing_application "SD.Next" "sdnext" || return $?
    wse_smoke_sdnext_launcher
    return $?
  fi
  wse_log "✅️INFO" "sdnext" "Preparing SD.Next at the pinned approved revision." || return $?
  wse_ensure_git_checkout "$WSE_SDNEXT_DIR" "$WSE_SDNEXT_REPOSITORY" \
    "$WSE_SDNEXT_COMMIT" "SD.Next" || return $?
  wse_create_virtualenv "$venv_directory" || return $?
  wse_make_temp_dir sdnext-constraints || {
    wse_report_error "Unable to create SD.Next constraints staging."
    return 1
  }
  constraints_directory="$WSE_NEW_TEMP_PATH"
  constraints_file="${constraints_directory}/constraints.txt"
  wse_write_image_constraints "$constraints_file" || return $?
  if [[ ! -f "$requirements_file" ]]; then
    wse_report_error "Pinned SD.Next requirements file is missing: $requirements_file"
    return 1
  fi
  wse_install_image_pytorch "$python_binary" "$requirements_file" "$constraints_file" "SD.Next" || return $?
  wse_validate_python_package_pin "$python_binary" torch "$WSE_IMAGE_TORCH_VERSION" SD.Next || return $?
  wse_validate_python_package_pin "$python_binary" torchvision "$WSE_IMAGE_TORCHVISION_VERSION" SD.Next || return $?
  wse_validate_python_package_pin "$python_binary" triton "$WSE_IMAGE_TRITON_VERSION" SD.Next || return $?
  wse_validate_python_package_pin "$python_binary" torchaudio "$WSE_IMAGE_TORCHAUDIO_VERSION" SD.Next || return $?
  wse_smoke_sdnext_launcher
}

# Print launch locations and state exactly which model-dependent checks were not run.
wse_report_success() {
  local rocm_library_directory="${WSE_ROCM_PREFIX:-/opt/rocm}/lib"

  wse_log_user "✅️INFO" "installer" "Local AI setup completed successfully." || return $?
  printf '\nInstallation completed under: %s\n' "$WSE_INSTALL_ROOT"
  printf '  llama.cpp: %q\n' "${WSE_BUILD_DIR}/llama.cpp/bin/llama-cli"
  printf '  Ollama:    OLLAMA_MODELS=%q %q serve\n' "${WSE_OLLAMA_DIR}/models" "${WSE_OLLAMA_DIR}/bin/ollama"
  printf '  vLLM:      source %q, then run vllm serve with a model\n' "${WSE_INSTALL_ROOT}/activate-vllm.sh"
  printf '  ComfyUI:   LD_LIBRARY_PATH=%q${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH} %q %q\n' \
    "$rocm_library_directory" "${WSE_COMFYUI_DIR}/venv/bin/python" "${WSE_COMFYUI_DIR}/main.py"
  printf '  SD.Next:   cd %q && DISABLE_VENV_LIBS=1 LD_LIBRARY_PATH=%q:$(realpath ./venv/lib)${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH} ./webui.sh\n' \
    "$WSE_SDNEXT_DIR" "$rocm_library_directory"
  printf 'No models were downloaded. Ollama inference/GPU model execution remains unverified without a user-provided model.\n'
}

# Run all required stages in dependency order and stop at the first failure.
wse_run_install_stages() {
  wse_preflight || return $?
  wse_validate_existing_installations || return $?
  if wse_system_install_required; then
    wse_acquire_sudo || return $?
  fi
  wse_install_host_dependencies || return $?
  wse_verify_host_rocm || return $?
  wse_install_managed_python || return $?
  wse_install_llama_cpp || return $?
  wse_install_ollama || return $?
  wse_install_vllm || return $?
  wse_install_comfyui || return $?
  wse_install_sdnext || return $?
  wse_report_success
}

# Initialize local logs, execute the one-shot workflow, and preserve its failure status.
wse_install_all() {
  local status

  wse_set_project_paths || {
    wse_report_error "Unable to resolve the current project directory."
    return 1
  }
  if ! wse_path_is_sdnext_safe "$WSE_PROJECT_DIR"; then
    wse_report_error "The project path must contain no whitespace or hidden components because SD.Next cannot launch from such paths."
    return 1
  fi
  umask 077
  wse_validate_local_directory "$WSE_INSTALL_ROOT" "local install root" || return $?
  wse_validate_local_directory "$WSE_LOG_DIR" "log" || return $?
  wse_initialize_logs || return $?
  trap wse_cleanup EXIT
  wse_log_user "✅️INFO" "installer" "Local AI setup started in $WSE_PROJECT_DIR." || return $?

  if wse_run_install_stages; then
    return 0
  else
    status=$?
  fi
  wse_log_user "❌️ERROR" "installer" "Local AI setup failed (exit status $status)." || return $?
  return "$status"
}

# Query GitHub over HTTPS without reading or changing the installer's local state.
wse_fetch_update_metadata() {
  local url="$1"

  curl --disable --fail --location --silent --show-error \
    --connect-timeout 5 --max-time 30 --retry 2 --retry-delay 1 \
    --proto '=https' --proto-redir '=https' \
    --header "Accept: application/vnd.github+json" \
    --header "X-GitHub-Api-Version: 2022-11-28" \
    --header "User-Agent: MyAISetup-update-check" \
    "$url"
}

# Extract a stable release and the expected asset's SHA-256 digest without using a Python manager.
wse_parse_release_metadata() {
  local expected_asset="$1"

  python3 -c '
import json, re, sys

def fail(message):
    print("Invalid GitHub release metadata: " + message, file=sys.stderr)
    raise SystemExit(1)

def clean(value):
    return " ".join(value.split()).replace("|", "/")

try:
    data = json.load(sys.stdin)
except (json.JSONDecodeError, UnicodeDecodeError) as error:
    fail("invalid JSON (" + str(error) + ")")

if not isinstance(data, dict):
    fail("response is not an object")

tag = data.get("tag_name")
published = data.get("published_at")
if not isinstance(tag, str) or not tag.strip():
    fail("tag_name is missing")
if not isinstance(published, str) or not re.fullmatch(
    r"\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(?:\.\d+)?Z", published
):
    fail("published_at is missing or invalid")

assets = data.get("assets", [])
if not isinstance(assets, list):
    assets = []

expected_asset = sys.argv[1]
if not expected_asset:
    integrity = "UNKNOWN: no release artifact selected"
else:
    matching = [
        asset for asset in assets
        if isinstance(asset, dict) and asset.get("name") == expected_asset
    ]
    if not matching:
        integrity = "UNKNOWN: release asset " + clean(expected_asset) + " not found"
    else:
        digest = matching[0].get("digest")
        if digest is None or digest == "":
            integrity = "UNKNOWN: missing SHA-256 digest for " + clean(expected_asset)
        elif isinstance(digest, str) and re.fullmatch(r"sha256:[0-9a-fA-F]{64}", digest):
            integrity = clean(expected_asset) + "=" + digest.lower()
        else:
            fail("malformed SHA-256 digest for " + clean(expected_asset))

sys.stdout.write(clean(tag) + "\t" + published + "\t" + integrity + "\n")
' "$expected_asset"
}

# Parse the latest commit on an upstream's default branch for commit-only projects.
wse_parse_commit_metadata() {
  python3 -c '
import json, re, sys

def fail(message):
    print("Invalid GitHub commit metadata: " + message, file=sys.stderr)
    raise SystemExit(1)

try:
    data = json.load(sys.stdin)
except (json.JSONDecodeError, UnicodeDecodeError) as error:
    fail("invalid JSON (" + str(error) + ")")

if not isinstance(data, list) or not data or not isinstance(data[0], dict):
    fail("commit list is empty or malformed")

entry = data[0]
commit = entry.get("commit")
if not isinstance(commit, dict):
    fail("commit details are missing")
committer = commit.get("committer")
if not isinstance(committer, dict):
    fail("committer details are missing")

sha = entry.get("sha")
committed = committer.get("date")
if not isinstance(sha, str) or not re.fullmatch(r"[0-9a-fA-F]{40}", sha):
    fail("commit SHA is missing or invalid")
if not isinstance(committed, str) or not re.fullmatch(
    r"\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(?:\.\d+)?Z", committed
):
    fail("commit date is missing or invalid")

sys.stdout.write(sha.lower() + "\t" + committed + "\n")
'
}

# Select a common AMD package version for both pinned ROCm host packages.
wse_parse_rocm_packages() {
  python3 -c '
import gzip, re, subprocess, sys
from functools import cmp_to_key

def fail(message):
    print("Invalid AMD ROCm package metadata: " + message, file=sys.stderr)
    raise SystemExit(1)

try:
    content = gzip.decompress(sys.stdin.buffer.read()).decode("utf-8")
except (OSError, EOFError, UnicodeDecodeError) as error:
    fail("unable to read Packages.gz (" + str(error) + ")")

required = ("amdrocm10.1-gfx1151", "amdrocm-core-dev10.1-gfx1151")
records = {package: {} for package in required}
for stanza in content.split("\n\n"):
    fields = {}
    for line in stanza.splitlines():
        if not line or line[0].isspace() or ": " not in line:
            continue
        key, value = line.split(": ", 1)
        fields[key] = value.strip()
    package = fields.get("Package")
    if package in records and fields.get("Architecture") == "amd64":
        version = fields.get("Version")
        if version:
            records[package][version] = fields.get("SHA256", "")

common_versions = set(records[required[0]]) & set(records[required[1]])
if not common_versions:
    fail("no common version exists for both required ROCm packages")

def compare_versions(left, right):
    try:
        less = subprocess.run(
            ["dpkg", "--compare-versions", left, "lt", right],
            stdout=subprocess.DEVNULL,
            stderr=subprocess.PIPE,
            check=False,
        )
        greater = subprocess.run(
            ["dpkg", "--compare-versions", left, "gt", right],
            stdout=subprocess.DEVNULL,
            stderr=subprocess.PIPE,
            check=False,
        )
    except OSError as error:
        fail("dpkg version comparison failed (" + str(error) + ")")
    if less.returncode == 0:
        return -1
    if less.returncode != 1:
        fail("dpkg rejected a package version")
    if greater.returncode == 0:
        return 1
    if greater.returncode != 1:
        fail("dpkg rejected a package version")
    return 0

candidate = max(common_versions, key=cmp_to_key(compare_versions))
checksums = []
missing = []
for package in required:
    checksum = records[package][candidate]
    if not checksum:
        missing.append(package)
        continue
    if not re.fullmatch(r"[0-9a-fA-F]{64}", checksum):
        fail("malformed SHA-256 digest for " + package + " " + candidate)
    checksums.append(package + "=sha256:" + checksum.lower())

if missing:
    integrity = "UNKNOWN: candidate package SHA-256 metadata is missing for " + ", ".join(missing)
else:
    integrity = "; ".join(checksums)
sys.stdout.write(candidate + "\t" + integrity + "\n")
'
}

# Read the repository snapshot date from AMD's APT release metadata.
wse_parse_inrelease_date() {
  python3 -c '
import sys

for line in sys.stdin:
    if line.startswith("Date:"):
        value = " ".join(line.split(":", 1)[1].split())
        if value:
            sys.stdout.write(value + "\n")
            raise SystemExit(0)

print("AMD InRelease metadata has no Date field", file=sys.stderr)
raise SystemExit(1)
'
}

# Find the newest stable patch in the currently pinned Python minor series.
wse_parse_python_release_index() {
  local current_version="$1"

  python3 -c '
import re, sys
from urllib.parse import unquote

current = sys.argv[1].split(".")
if len(current) != 3 or not all(part.isdigit() for part in current):
    print("Current Python pin is not a stable X.Y.Z version", file=sys.stderr)
    raise SystemExit(1)
series = ".".join(current[:2])
page = sys.stdin.read()
pattern = re.compile(
    r"<a\s+href=\"([^\"]+)\"[^>]*>[^<]*</a>\s*(\d{2}-[A-Za-z]{3}-\d{4}\s+\d{2}:\d{2})"
)
releases = []
for href, date in pattern.findall(page):
    version = unquote(href.rstrip("/").rsplit("/", 1)[-1])
    match = re.fullmatch(re.escape(series) + r"\.(\d+)", version)
    if match:
        releases.append((int(match.group(1)), version, date))

if not releases:
    print("Python.org index has no stable release in the pinned minor series", file=sys.stderr)
    raise SystemExit(1)

_, candidate, date = max(releases)
integrity = "UNKNOWN: Python.org directory listing does not publish an artifact checksum"
sys.stdout.write(candidate + "\t" + date + "\t" + integrity + "\n")
' "$current_version"
}

# Keep PyTorch wheel candidates grouped by AMD's current ROCm release and Python ABI.
wse_parse_image_wheel_index() {
  local python_abi="$1"

  python3 -c '
import re, sys
from urllib.parse import unquote

def fail(message):
    print("Invalid AMD PyTorch wheel metadata: " + message, file=sys.stderr)
    raise SystemExit(1)

def date_key(value):
    match = re.fullmatch(
        r"(\d{2})-([A-Za-z]{3})-(\d{4})\s+(\d{2}):(\d{2})", value
    )
    months = {
        "Jan": 1, "Feb": 2, "Mar": 3, "Apr": 4, "May": 5, "Jun": 6,
        "Jul": 7, "Aug": 8, "Sep": 9, "Oct": 10, "Nov": 11, "Dec": 12,
    }
    if not match or match.group(2) not in months:
        return (0, 0, 0, 0, 0)
    day, month, year, hour, minute = match.groups()
    return (int(year), months[month], int(day), int(hour), int(minute))

python_abi = sys.argv[1]
suffix = "-" + python_abi + "-" + python_abi + "-linux_x86_64.whl"
page = sys.stdin.read()
pattern = re.compile(
    r"<a\s+href=\"([^\"]+\.whl)\"[^>]*>[^<]*</a>\s*"
    r"(\d{2}-[A-Za-z]{3}-\d{4}\s+\d{2}:\d{2})"
)
packages = ("torch", "torchvision", "triton", "torchaudio")
candidates = {package: [] for package in packages}
for href, date in pattern.findall(page):
    filename = unquote(href.rsplit("/", 1)[-1])
    if not filename.endswith(suffix):
        continue
    for package in packages:
        prefix = package + "-"
        if not filename.startswith(prefix):
            continue
        version = filename[len(prefix):-len(suffix)]
        core = version.split("+", 1)[0].split(".")
        if len(core) != 3 or not all(part.isdigit() for part in core):
            continue
        candidates[package].append(
            (tuple(int(part) for part in core), date_key(date), version, date)
        )

selected = {}
for package in packages:
    if not candidates[package]:
        fail("no " + package + " wheel found for " + python_abi)
    selected[package] = max(candidates[package])

candidate = "; ".join(
    package + "=" + selected[package][2].split(".git", 1)[0]
    for package in packages
)
dates = "; ".join(package + " " + selected[package][3] for package in packages)
integrity = "UNKNOWN: AMD wheel index does not publish SHA-256 digests"
sys.stdout.write(candidate + "\t" + dates + "\t" + integrity + "\n")
' "$python_abi"
}

# Print one concise row using only the user-requested report fields.
wse_report_update_row() {
  local component="$1"
  printf '%s | %s | %s | %s | %s\n' \
    "$component" "${WSE_UPDATE_INSTALLED_VERSION[$component]:-UNKNOWN}" "$2" "$3" "$4"
}

# Keep failed or incomplete upstream results explicit instead of treating them as current.
wse_report_update_unknown() {
  local component="$1"
  local current="$2"
  local reason="$3"

  WSE_UPDATE_UNKNOWN_COUNT=$((WSE_UPDATE_UNKNOWN_COUNT + 1))
  wse_report_update_row "$component" "$current" "UNKNOWN" "UNKNOWN"
  printf 'Update metadata for %s is unknown: %s\n' "$component" "$reason" >&2
}

# Show candidate integrity uncertainty as a diagnostic without treating it as a discovery failure.
wse_report_candidate_row() {
  local component="$1"
  local current="$2"
  local candidate="$3"
  local integrity="$4"
  local compatibility="NOT VALIDATED"

  if [[ "$integrity" == UNKNOWN:* ]]; then
    compatibility="NOT VALIDATED (integrity UNKNOWN)"
    printf 'Candidate integrity for %s is unknown: %s\n' "$component" "${integrity#UNKNOWN: }" >&2
  fi
  wse_report_update_row "$component" "$current" "$candidate" "$compatibility"
}

# Preserve installed-state uncertainty instead of reporting an absent installation.
wse_report_installed_unknown() {
  local component="$1"
  local reason="$2"

  WSE_UPDATE_INSTALLED_VERSION["$component"]="UNKNOWN"
  WSE_UPDATE_UNKNOWN_COUNT=$((WSE_UPDATE_UNKNOWN_COUNT + 1))
  printf 'Installed version for %s is unknown: %s\n' "$component" "$reason" >&2
}

# Join already-validated version labels without adding a formatting dependency.
wse_join_update_values() {
  local separator="$1"
  local value
  local joined=""

  shift
  for value in "$@"; do
    [[ -n "$joined" ]] && joined+="$separator"
    joined+="$value"
  done
  printf '%s' "$joined"
}

# Read distinct installed gfx1151 ROCm package versions from dpkg-query output.
wse_get_installed_rocm_version() {
  local package_name
  local package_version
  local package_status
  local installed_version
  local found
  local -a versions=()

  while IFS=$'\t' read -r package_name package_version package_status; do
    [[ "$package_status" == "installed" ]] || continue
    package_name="${package_name%%:*}"
    case "$package_name" in
      amdrocm*-gfx1151)
        [[ -n "$package_version" ]] || continue
        found=false
        for installed_version in "${versions[@]}"; do
          if [[ "$installed_version" == "$package_version" ]]; then
            found=true
            break
          fi
        done
        [[ "$found" == true ]] || versions+=("$package_version")
        ;;
    esac
  done <<< "$1"

  ((${#versions[@]} > 0)) || return 1
  wse_join_update_values ", " "${versions[@]}"
}

# Report installed ROCm package state without requiring dpkg-query for discovery.
wse_inspect_installed_rocm() {
  local package_state
  local rocm_path
  local version

  if ! wse_command_available dpkg-query; then
    wse_report_installed_unknown "ROCm" "dpkg-query is unavailable"
    return 0
  fi
  if package_state="$(wse_get_installed_package_state 2>/dev/null)"; then
    :
  else
    wse_report_installed_unknown "ROCm" "the installed package database could not be read"
    return 0
  fi
  if rocm_path="$(wse_detect_rocm_path 2>/dev/null)"; then
    :
  else
    wse_report_installed_unknown "ROCm" "the installed ROCm prefix could not be inspected"
    return 0
  fi
  if [[ "$rocm_path" == "__multiple_rocm_paths__" ]]; then
    wse_report_installed_unknown "ROCm" "multiple ROCm prefixes are present"
    return 0
  fi
  if ! wse_host_rocm_is_present "$package_state" "$rocm_path"; then
    WSE_UPDATE_INSTALLED_VERSION["ROCm"]="Not Installed"
    return 0
  fi
  if version="$(wse_get_installed_rocm_version "$package_state")"; then
    WSE_UPDATE_INSTALLED_VERSION["ROCm"]="$version"
  else
    wse_report_installed_unknown "ROCm" "installed ROCm runtime package versions are unavailable"
  fi
}

# Inspect one optional manager without making either manager a check-mode prerequisite.
wse_inspect_installed_python() {
  local manager=""
  local versions
  local version
  local -a installed_versions=()

  if wse_command_available proto; then
    manager="proto"
  elif wse_command_available mise; then
    manager="mise"
  else
    wse_report_installed_unknown "Python" "no Python manager (proto or mise) is available to report installed versions"
    return 0
  fi
  if ! wse_command_available python3; then
    wse_report_installed_unknown "Python" "system python3 is unavailable to parse manager metadata"
    return 0
  fi
  if versions="$(wse_query_installed_python_versions "$manager" 2>/dev/null)"; then
    :
  else
    wse_report_installed_unknown "Python" "the selected manager's installed versions could not be read"
    return 0
  fi

  while IFS= read -r version; do
    [[ -n "$version" ]] && installed_versions+=("$version")
  done <<< "$versions"
  if ((${#installed_versions[@]} == 0)); then
    WSE_UPDATE_INSTALLED_VERSION["Python"]="Not Installed"
  else
    WSE_UPDATE_INSTALLED_VERSION["Python"]="$(
      wse_join_update_values ", " "${installed_versions[@]}"
    )"
  fi
}

# Verify that a project-local directory can be read without following symlinks.
wse_validate_update_local_directory() {
  local directory="$1"
  local label="$2"

  wse_validate_local_directory "$directory" "$label" false || return $?
  if [[ -d "$directory" && ( ! -r "$directory" || ! -x "$directory" ) ]]; then
    wse_report_error "Existing $label directory cannot be inspected: $directory"
    return 1
  fi
  return 0
}

# Return success when at least one scoped installation marker exists.
wse_update_any_path_exists() {
  local path

  for path in "$@"; do
    [[ -e "$path" || -L "$path" ]] && return 0
  done
  return 1
}

# Classify one app using the same project-local markers as installation reuse.
wse_get_local_app_report_state() {
  local application="$1"
  local llama_build_directory="${WSE_BUILD_DIR}/llama.cpp"
  local llama_cli="${llama_build_directory}/bin/llama-cli"
  local ollama_binary="${WSE_OLLAMA_DIR}/bin/ollama"
  local vllm_python="${WSE_VLLM_DIR}/venv/bin/python"
  local vllm_executable="${WSE_VLLM_DIR}/venv/bin/vllm"
  local comfyui_python="${WSE_COMFYUI_DIR}/venv/bin/python"
  local comfyui_entrypoint="${WSE_COMFYUI_DIR}/main.py"
  local sdnext_python="${WSE_SDNEXT_DIR}/venv/bin/python"
  local sdnext_entrypoint="${WSE_SDNEXT_DIR}/webui.sh"
  local directory
  local file
  local complete=false
  local -a directories=()
  local -a files=()
  local -a markers=()

  wse_validate_update_local_directory "$WSE_INSTALL_ROOT" "local install root" || return $?
  case "$application" in
    "llama.cpp")
      directories=("$WSE_BUILD_DIR" "$WSE_LLAMA_CPP_DIR" "$llama_build_directory" "${llama_build_directory}/bin")
      files=("$llama_cli")
      markers=("$WSE_LLAMA_CPP_DIR" "$llama_build_directory" "${llama_build_directory}/bin" "$llama_cli")
      ;;
    Ollama)
      directories=("$WSE_OLLAMA_DIR" "${WSE_OLLAMA_DIR}/bin" "${WSE_OLLAMA_DIR}/lib/ollama")
      files=("$ollama_binary")
      markers=("$WSE_OLLAMA_DIR" "${WSE_OLLAMA_DIR}/bin" "$ollama_binary" "${WSE_OLLAMA_DIR}/lib/ollama")
      ;;
    vLLM)
      directories=("$WSE_VLLM_DIR" "${WSE_VLLM_DIR}/venv" "${WSE_VLLM_DIR}/venv/bin")
      files=("$vllm_executable")
      markers=("$WSE_VLLM_DIR" "${WSE_VLLM_DIR}/venv" "${WSE_VLLM_DIR}/venv/bin" "$vllm_python" "$vllm_executable")
      ;;
    ComfyUI)
      directories=("$WSE_COMFYUI_DIR" "${WSE_COMFYUI_DIR}/venv" "${WSE_COMFYUI_DIR}/venv/bin")
      files=("$comfyui_entrypoint")
      markers=("$WSE_COMFYUI_DIR" "${WSE_COMFYUI_DIR}/venv" "${WSE_COMFYUI_DIR}/venv/bin" "$comfyui_python" "$comfyui_entrypoint")
      ;;
    SD.Next)
      directories=("$WSE_SDNEXT_DIR" "${WSE_SDNEXT_DIR}/venv" "${WSE_SDNEXT_DIR}/venv/bin")
      files=("$sdnext_entrypoint")
      markers=("$WSE_SDNEXT_DIR" "${WSE_SDNEXT_DIR}/venv" "${WSE_SDNEXT_DIR}/venv/bin" "$sdnext_python" "$sdnext_entrypoint")
      ;;
    *)
      wse_report_error "Cannot inspect an unsupported application: $application"
      return 1
      ;;
  esac

  for directory in "${directories[@]}"; do
    wse_validate_update_local_directory "$directory" "$application" || return $?
  done
  for file in "${files[@]}"; do
    wse_validate_local_file "$file" "$application" || return $?
  done
  if ! wse_update_any_path_exists "${markers[@]}"; then
    printf 'Not Installed\n'
    return 0
  fi

  case "$application" in
    "llama.cpp")
      [[ -d "$WSE_LLAMA_CPP_DIR" && -d "$llama_build_directory" && -x "$llama_cli" ]] && complete=true
      ;;
    Ollama)
      [[ -x "$ollama_binary" && -d "${WSE_OLLAMA_DIR}/lib/ollama" ]] && complete=true
      ;;
    vLLM)
      [[ -x "$vllm_python" && -s "$vllm_python" && -x "$vllm_executable" ]] && complete=true
      ;;
    ComfyUI)
      [[ -x "$comfyui_python" && -s "$comfyui_python" \
        && -s "$comfyui_entrypoint" ]] && complete=true
      ;;
    SD.Next)
      [[ -x "$sdnext_python" && -s "$sdnext_python" \
        && -x "$sdnext_entrypoint" ]] && complete=true
      ;;
  esac
  if [[ "$complete" == true ]]; then
    printf 'Installed\n'
  else
    wse_report_error "Existing ${application} files are partial and cannot be identified as a complete installation."
    return 1
  fi
}

# Remove build hashes and accept only a readable version label.
wse_clean_display_version() {
  local version="$1"
  local hash_suffix_pattern='(^|[.+~-])g?[[:xdigit:]]{7,}$'

  version="${version%%.git*}"
  version="${version%%+git*}"
  [[ "$version" =~ ^[vV]?[0-9]+\.[0-9]+\.[0-9]+([+~.-][[:alnum:].-]+)?$ ]] || return 1
  [[ ! "$version" =~ $hash_suffix_pattern ]] || return 1
  printf '%s\n' "$version"
}

# Extract a semantic release label from a command's version output without build IDs.
wse_extract_display_version() {
  local output="$1"
  local version_pattern='(v?[0-9]+\.[0-9]+\.[0-9]+([+~.-][[:alnum:].-]+)?)'

  [[ "$output" =~ $version_pattern ]] || return 1
  wse_clean_display_version "${BASH_REMATCH[1]}"
}

# Inspect one app without confusing partial project-local files with absence.
wse_inspect_installed_application() {
  local application="$1"
  local state

  if state="$(wse_get_local_app_report_state "$application")"; then
    if [[ "$state" == "Not Installed" ]]; then
      WSE_UPDATE_INSTALLED_VERSION["$application"]="Not Installed"
      return 0
    fi
    wse_resolve_local_app_label "$application"
    if [[ "$WSE_APP_LABEL" == "UNKNOWN" ]]; then
      wse_report_installed_unknown "$application" "$WSE_APP_LABEL_REASON"
    else
      WSE_UPDATE_INSTALLED_VERSION["$application"]="$WSE_APP_LABEL"
    fi
  else
    wse_report_installed_unknown "$application" "the project-local installation is partial or cannot be inspected"
  fi
}

# Read all pinned image packages from one app-local environment.
wse_get_image_pytorch_environment_version() {
  local label="$1"
  local app_directory="$2"
  local venv_directory="${app_directory}/venv"
  local python_binary="${venv_directory}/bin/python"
  local package
  local package_version
  local missing_count=0
  local -a packages=(torch torchvision triton torchaudio)
  local -a versions=()

  wse_validate_update_local_directory "$WSE_INSTALL_ROOT" "local install root" || return $?
  wse_validate_update_local_directory "$app_directory" "$label" || return $?
  [[ -e "$app_directory" ]] || {
    printf 'Not Installed\n'
    return 0
  }
  wse_validate_update_local_directory "$venv_directory" "$label virtual environment" || return $?
  [[ -e "$venv_directory" ]] || {
    printf 'Not Installed\n'
    return 0
  }
  wse_validate_update_local_directory "${venv_directory}/bin" "$label Python executable directory" || return $?
  if [[ ! -x "$python_binary" ]]; then
    wse_report_error "Existing $label environment has no executable Python interpreter."
    return 1
  fi

  for package in "${packages[@]}"; do
    if package_version="$(wse_get_python_package_version "$python_binary" "$package" 2>/dev/null)"; then
      :
    else
      wse_report_error "Unable to inspect $package in the $label environment."
      return 1
    fi
    if [[ "$package_version" == "__missing__" ]]; then
      missing_count=$((missing_count + 1))
      continue
    fi
    package_version="$(wse_clean_display_version "$package_version")" || {
      wse_report_error "The installed $package version in $label cannot be displayed without build identifiers."
      return 1
    }
    versions+=("${package}=${package_version}")
  done

  if ((missing_count == ${#packages[@]})); then
    printf 'Not Installed\n'
  elif ((missing_count > 0)); then
    wse_report_error "The $label PyTorch package set is incomplete."
    return 1
  else
    wse_join_update_values "; " "${versions[@]}"
    printf '\n'
  fi
}

# Inspect ComfyUI and SD.Next environments separately so differing versions stay clear.
wse_inspect_installed_image_pytorch() {
  local comfyui_version
  local sdnext_version
  local unknown=false

  if comfyui_version="$(wse_get_image_pytorch_environment_version "ComfyUI" "$WSE_COMFYUI_DIR")"; then
    :
  else
    comfyui_version="UNKNOWN"
    unknown=true
  fi
  if sdnext_version="$(wse_get_image_pytorch_environment_version "SD.Next" "$WSE_SDNEXT_DIR")"; then
    :
  else
    sdnext_version="UNKNOWN"
    unknown=true
  fi
  if [[ "$comfyui_version" == "Not Installed" && "$sdnext_version" == "Not Installed" ]]; then
    WSE_UPDATE_INSTALLED_VERSION["Image PyTorch"]="Not Installed"
  else
    WSE_UPDATE_INSTALLED_VERSION["Image PyTorch"]="ComfyUI=${comfyui_version}; SD.Next=${sdnext_version}"
  fi
  if [[ "$unknown" == true ]]; then
    WSE_UPDATE_UNKNOWN_COUNT=$((WSE_UPDATE_UNKNOWN_COUNT + 1))
    printf 'Installed image PyTorch state is incomplete or unknown for one or more app environments.\n' >&2
  fi
}

# Collect installed versions using only the active system and project-local detection scope.
wse_collect_installed_versions() {
  wse_inspect_installed_rocm
  wse_inspect_installed_python
  wse_inspect_installed_image_pytorch
  wse_inspect_installed_application "llama.cpp"
  wse_inspect_installed_application "Ollama"
  wse_inspect_installed_application "vLLM"
  wse_inspect_installed_application "ComfyUI"
  wse_inspect_installed_application "SD.Next"
}

# Report one GitHub stable release while keeping availability separate from compatibility.
wse_check_github_release() {
  local component="$1"
  local current_pin="$2"
  local repository="$3"
  local expected_asset="$4"
  local source_url="https://api.github.com/repos/${repository}/releases/latest"
  local response
  local parsed
  local request_status
  local parse_status
  local candidate
  local published
  local integrity

  if ! wse_command_available curl; then
    wse_report_update_unknown "$component" "$current_pin" "curl is unavailable"
    return 0
  fi
  if ! wse_command_available python3; then
    wse_report_update_unknown "$component" "$current_pin" "system python3 is unavailable"
    return 0
  fi
  if response="$(wse_fetch_update_metadata "$source_url")"; then
    :
  else
    request_status=$?
    wse_report_update_unknown "$component" "$current_pin" \
      "metadata request failed (curl exit status ${request_status})"
    return 0
  fi
  if parsed="$(wse_parse_release_metadata "$expected_asset" <<< "$response")"; then
    :
  else
    parse_status=$?
    wse_report_update_unknown "$component" "$current_pin" \
      "release metadata could not be parsed (parser exit status ${parse_status})"
    return 0
  fi

  IFS=$'\t' read -r candidate published integrity <<< "$parsed"
  if [[ -z "$candidate" || -z "$published" || -z "$integrity" ]]; then
    wse_report_update_unknown "$component" "$current_pin" \
      "release metadata omitted a required field"
    return 0
  fi

  wse_report_candidate_row "$component" "$current_pin" "$candidate" "$integrity"
}

# Report SD.Next's default-branch head as a manual-review commit, not a stable release.
wse_check_sdnext_head() {
  local current="approved revision"
  local source_url="https://api.github.com/repos/vladmandic/automatic/commits?per_page=1"
  local response
  local parsed
  local request_status
  local parse_status
  local candidate
  local committed
  local candidate_display="new branch revision"

  if ! wse_command_available curl; then
    wse_report_update_unknown "SD.Next" "$current" "curl is unavailable"
    return 0
  fi
  if ! wse_command_available python3; then
    wse_report_update_unknown "SD.Next" "$current" "system python3 is unavailable"
    return 0
  fi
  if response="$(wse_fetch_update_metadata "$source_url")"; then
    :
  else
    request_status=$?
    wse_report_update_unknown "SD.Next" "$current" \
      "metadata request failed (curl exit status ${request_status})"
    return 0
  fi
  if parsed="$(wse_parse_commit_metadata <<< "$response")"; then
    :
  else
    parse_status=$?
    wse_report_update_unknown "SD.Next" "$current" \
      "commit metadata could not be parsed (parser exit status ${parse_status})"
    return 0
  fi

  IFS=$'\t' read -r candidate committed <<< "$parsed"
  if [[ -z "$candidate" || -z "$committed" ]]; then
    wse_report_update_unknown "SD.Next" "$current" \
      "commit metadata omitted a required field"
    return 0
  fi

  if [[ "$candidate" == "$WSE_SDNEXT_COMMIT" ]]; then
    candidate_display="same as current"
  fi
  wse_report_update_row "SD.Next" "$current" "$candidate_display" "MANUAL REVIEW"
}

# Discover the newest common version of AMD's two pinned host ROCm packages.
wse_check_rocm_candidate() {
  local current_pin="$WSE_ROCM_PACKAGE_VERSION"
  local source_url="$WSE_ROCM_PACKAGES_URL"
  local release_metadata
  local release_date
  local parsed
  local request_status
  local parse_status
  local candidate
  local integrity

  if ! wse_command_available curl; then
    wse_report_update_unknown "ROCm" "$current_pin" "curl is unavailable"
    return 0
  fi
  if ! wse_command_available python3; then
    wse_report_update_unknown "ROCm" "$current_pin" "system python3 is unavailable"
    return 0
  fi
  if ! wse_command_available dpkg; then
    wse_report_update_unknown "ROCm" "$current_pin" "dpkg is unavailable for Debian version ordering"
    return 0
  fi
  if release_metadata="$(wse_fetch_update_metadata "$WSE_ROCM_INRELEASE_URL")"; then
    :
  else
    request_status=$?
    wse_report_update_unknown "ROCm" "$current_pin" \
      "AMD InRelease request failed (curl exit status ${request_status})"
    return 0
  fi
  if release_date="$(wse_parse_inrelease_date <<< "$release_metadata")"; then
    :
  else
    parse_status=$?
    wse_report_update_unknown "ROCm" "$current_pin" \
      "AMD InRelease date could not be parsed (parser exit status ${parse_status})"
    return 0
  fi
  if parsed="$(wse_fetch_update_metadata "$source_url" | wse_parse_rocm_packages)"; then
    :
  else
    parse_status=$?
    wse_report_update_unknown "ROCm" "$current_pin" \
      "AMD package index could not be retrieved or parsed (pipeline exit status ${parse_status})"
    return 0
  fi

  IFS=$'\t' read -r candidate integrity <<< "$parsed"
  if [[ -z "$candidate" || -z "$integrity" ]]; then
    wse_report_update_unknown "ROCm" "$current_pin" \
      "AMD package index omitted a required field"
    return 0
  fi

  wse_report_candidate_row "ROCm" "$current_pin" "$candidate" "$integrity"
}

# Discover the latest stable Python patch without consulting proto or mise.
wse_check_python_candidate() {
  local source_url="$WSE_PYTHON_RELEASE_INDEX_URL"
  local response
  local parsed
  local request_status
  local parse_status
  local candidate
  local release_date
  local integrity

  if ! wse_command_available curl; then
    wse_report_update_unknown "Python" "$WSE_PYTHON_VERSION" "curl is unavailable"
    return 0
  fi
  if ! wse_command_available python3; then
    wse_report_update_unknown "Python" "$WSE_PYTHON_VERSION" "system python3 is unavailable"
    return 0
  fi
  if response="$(wse_fetch_update_metadata "$source_url")"; then
    :
  else
    request_status=$?
    wse_report_update_unknown "Python" "$WSE_PYTHON_VERSION" \
      "release index request failed (curl exit status ${request_status})"
    return 0
  fi
  if parsed="$(wse_parse_python_release_index "$WSE_PYTHON_VERSION" <<< "$response")"; then
    :
  else
    parse_status=$?
    wse_report_update_unknown "Python" "$WSE_PYTHON_VERSION" \
      "release index could not be parsed (parser exit status ${parse_status})"
    return 0
  fi

  IFS=$'\t' read -r candidate release_date integrity <<< "$parsed"
  if [[ -z "$candidate" || -z "$release_date" || -z "$integrity" ]]; then
    wse_report_update_unknown "Python" "$WSE_PYTHON_VERSION" \
      "release index omitted a required field"
    return 0
  fi

  wse_report_candidate_row "Python" "$WSE_PYTHON_VERSION" "$candidate" "$integrity"
}

# Discover a candidate wheel tuple from the same AMD ROCm and CPython ABI channel.
wse_check_image_pytorch_candidate() {
  local source_url="$WSE_IMAGE_WHEEL_INDEX_URL"
  local current_pin
  local python_abi="cp${WSE_PYTHON_VERSION%.*}"
  local response
  local parsed
  local request_status
  local parse_status
  local candidate
  local release_dates
  local integrity

  current_pin="torch=${WSE_IMAGE_TORCH_VERSION%%.git*}; "
  current_pin+="torchvision=${WSE_IMAGE_TORCHVISION_VERSION%%.git*}; "
  current_pin+="triton=${WSE_IMAGE_TRITON_VERSION%%.git*}; "
  current_pin+="torchaudio=${WSE_IMAGE_TORCHAUDIO_VERSION%%.git*}"

  python_abi="${python_abi//./}"
  if ! wse_command_available curl; then
    wse_report_update_unknown "Image PyTorch" "$current_pin" "curl is unavailable"
    return 0
  fi
  if ! wse_command_available python3; then
    wse_report_update_unknown "Image PyTorch" "$current_pin" "system python3 is unavailable"
    return 0
  fi
  if response="$(wse_fetch_update_metadata "$source_url")"; then
    :
  else
    request_status=$?
    wse_report_update_unknown "Image PyTorch" "$current_pin" \
      "AMD wheel index request failed (curl exit status ${request_status})"
    return 0
  fi
  if parsed="$(wse_parse_image_wheel_index "$python_abi" <<< "$response")"; then
    :
  else
    parse_status=$?
    wse_report_update_unknown "Image PyTorch" "$current_pin" \
      "AMD wheel index could not be parsed (parser exit status ${parse_status})"
    return 0
  fi

  IFS=$'\t' read -r candidate release_dates integrity <<< "$parsed"
  if [[ -z "$candidate" || -z "$release_dates" || -z "$integrity" ]]; then
    wse_report_update_unknown "Image PyTorch" "$current_pin" \
      "AMD wheel index omitted a required field"
    return 0
  fi

  wse_report_candidate_row "Image PyTorch" "$current_pin" "$candidate" "$integrity"
}

# Discover upstream metadata only; never run install preflight or alter approved pins.
wse_check_updates() {
  WSE_UPDATE_UNKNOWN_COUNT=0
  WSE_UPDATE_INSTALLED_VERSION=()
  wse_set_project_paths || {
    wse_report_error "Unable to resolve the current project directory for installed-version reporting."
    return 1
  }

  printf 'Component | Installed | Pinned | Candidate | Compatibility\n'
  wse_collect_installed_versions

  wse_check_rocm_candidate || return $?
  wse_check_python_candidate || return $?
  wse_check_image_pytorch_candidate || return $?
  wse_check_github_release "llama.cpp" \
    "$WSE_LLAMA_CPP_VERSION" \
    "ggml-org/llama.cpp" "" || return $?
  wse_check_github_release "Ollama" \
    "$WSE_OLLAMA_VERSION" \
    "ollama/ollama" "$WSE_OLLAMA_ROCM_ARCHIVE_NAME" || return $?
  wse_check_github_release "vLLM" \
    "$WSE_VLLM_VERSION" \
    "vllm-project/vllm" "" || return $?
  wse_check_github_release "ComfyUI" \
    "$WSE_COMFYUI_VERSION" \
    "Comfy-Org/ComfyUI" "" || return $?
  wse_check_sdnext_head || return $?

  if ((WSE_UPDATE_UNKNOWN_COUNT > 0)); then
    printf 'Update discovery incomplete: %d verification item(s) could not be verified.\n' \
      "$WSE_UPDATE_UNKNOWN_COUNT" >&2
    return 1
  fi
}

# Dispatch installation, update discovery, help, and invalid-argument cases.
wse_main() {
  if (($# == 0)); then
    if wse_install_all; then
      return 0
    else
      return $?
    fi
  fi

  if (($# == 1)) && [[ "$1" == "--check-updates" ]]; then
    if wse_check_updates; then
      return 0
    else
      return $?
    fi
  fi

  if (($# == 1)) && [[ "$1" == "--help" ]]; then
    wse_print_usage
    return 0
  fi

  printf 'Error: expected no arguments, --help, or --check-updates.\n' >&2
  wse_print_usage >&2
  return 2
}

if [[ "${BASH_SOURCE[0]:-}" == "$0" || -z "${BASH_SOURCE[0]:-}" ]]; then
  wse_main "$@"
fi
