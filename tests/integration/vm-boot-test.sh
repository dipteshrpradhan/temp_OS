#!/usr/bin/env bash
# ==============================================================================
# vm-boot-test.sh - Headless QEMU/KVM Virtual Machine Smoke Test
# Tier 3 Automated Verification for Arena OS Disk Images
#
# Safety: Runs in an isolated QEMU environment with snapshot mode enabled.
#         Does NOT alter host disks, partitions, or bootloaders.
# ==============================================================================

set -euo pipefail

# Configuration Defaults
IMAGE_PATH="${1:-build/qcow2/disk.qcow2}"
TIMEOUT_SECS="${TIMEOUT_SECS:-120}"
MEMORY_MB="${MEMORY_MB:-4096}"
CPUS="${CPUS:-2}"
ARTIFACT_DIR="${ARTIFACT_DIR:-tmp/test-artifacts}"
LOG_FILE="${ARTIFACT_DIR}/vm-serial.log"
PID_FILE="${ARTIFACT_DIR}/qemu.pid"
CLEAN_LOG="${ARTIFACT_DIR}/vm-serial.clean.log"

# Success and Failure Patterns
SUCCESS_PATTERN="Reached target multi-user\.target"
PANIC_PATTERN="Kernel panic - not syncing|Kernel Oops"

echo "======================================================================"
echo "Arena OS - Headless QEMU Virtual Machine Boot Smoke Test"
echo "Image Target: ${IMAGE_PATH}"
echo "Timeout:      ${TIMEOUT_SECS} seconds"
echo "======================================================================"

# 1. Validation & Pre-flight Checks
mkdir -p "${ARTIFACT_DIR}"
: > "${LOG_FILE}"
rm -f "${CLEAN_LOG}" "${PID_FILE}"

if [[ ! -f "${IMAGE_PATH}" ]]; then
    echo "ERROR: Target disk image not found at '${IMAGE_PATH}'"
    echo "Please build the image first using 'bootc-image-builder' or provide path."
    exit 1
fi

if ! command -v qemu-system-x86_64 &>/dev/null; then
    echo "ERROR: 'qemu-system-x86_64' not found in PATH."
    echo "Install QEMU (e.g. 'sudo dnf install qemu-system-x86 edk2-ovmf' or apt equivalent)."
    exit 1
fi

# Locate OVMF UEFI firmware code
OVMF_CODE=""
for path in \
    "/usr/share/OVMF/OVMF_CODE_4M.fd" \
    "/usr/share/OVMF/OVMF_CODE.fd" \
    "/usr/share/OVMF/OVMF_CODE_4M.secboot.fd" \
    "/usr/share/OVMF/OVMF_CODE.secboot.fd" \
    "/usr/share/edk2/ovmf/OVMF_CODE_4M.fd" \
    "/usr/share/edk2/ovmf/OVMF_CODE.fd" \
    "/usr/share/qemu/OVMF.fd" \
    "/usr/share/OVMF/OVMF_4M.fd" \
    "/usr/share/ovmf/OVMF.fd"; do
    if [[ -f "${path}" ]]; then
        OVMF_CODE="${path}"
        break
    fi
done

# Dynamic fallback if not matched by standard table
if [[ -z "${OVMF_CODE}" ]]; then
    OVMF_CODE="$(find /usr/share/OVMF /usr/share/edk2 /usr/share/qemu /usr/share/ovmf -name "*OVMF_CODE*.fd" -o -name "OVMF*.fd" 2>/dev/null | head -n 1 || true)"
fi

if [[ -z "${OVMF_CODE}" ]]; then
    echo "ERROR: OVMF UEFI firmware file not found."
    echo "Please install 'edk2-ovmf' or 'ovmf' package."
    exit 1
fi

echo "Found UEFI Firmware Code: ${OVMF_CODE}"

# Locate matching OVMF VARS template if available
OVMF_VARS=""
for vpath in \
    "/usr/share/OVMF/OVMF_VARS_4M.fd" \
    "/usr/share/OVMF/OVMF_VARS.fd" \
    "/usr/share/edk2/ovmf/OVMF_VARS_4M.fd" \
    "/usr/share/edk2/ovmf/OVMF_VARS.fd" \
    "/usr/share/qemu/OVMF_VARS.fd"; do
    if [[ -f "${vpath}" ]]; then
        OVMF_VARS="${vpath}"
        break
    fi
done

if [[ -z "${OVMF_VARS}" ]]; then
    OVMF_VARS="$(find /usr/share/OVMF /usr/share/edk2 /usr/share/qemu /usr/share/ovmf -name "*OVMF_VARS*.fd" 2>/dev/null | head -n 1 || true)"
fi

VARS_FLAG=""
if [[ -n "${OVMF_VARS}" && -f "${OVMF_VARS}" ]]; then
    echo "Found UEFI Vars Template: ${OVMF_VARS}"
    cp "${OVMF_VARS}" "${ARTIFACT_DIR}/ovmf-vars.fd"
    VARS_FLAG="-drive if=pflash,format=raw,file=${ARTIFACT_DIR}/ovmf-vars.fd"
fi

# Acceleration determination (KVM vs TCG)
ACCEL_FLAG="-accel kvm"
if [[ ! -w "/dev/kvm" ]]; then
    echo "WARNING: /dev/kvm is not accessible. Falling back to software emulation (TCG)."
    echo "Notice: Boot time will be significantly slower under TCG."
    ACCEL_FLAG="-accel tcg"
fi

# 2. Launch QEMU in Background
echo "Launching QEMU in headless mode (snapshot mode active)..."

# Note: -snapshot ensures writes are directed to a temporary overlay and discarded on exit
qemu-system-x86_64 \
    ${ACCEL_FLAG} \
    -m "${MEMORY_MB}" \
    -smp "${CPUS}" \
    -drive if=pflash,format=raw,readonly=on,file="${OVMF_CODE}" \
    ${VARS_FLAG} \
    -drive file="${IMAGE_PATH}",if=virtio,format=qcow2,snapshot=on \
    -net nic,model=virtio \
    -net user \
    -nographic \
    -serial file:"${LOG_FILE}" \
    -monitor none &

QEMU_PID=$!
echo "${QEMU_PID}" > "${PID_FILE}"
echo "QEMU running under PID: ${QEMU_PID}"

# Ensure cleanup on unexpected script termination
cleanup() {
    if kill -0 "${QEMU_PID}" 2>/dev/null; then
        echo "Terminating QEMU process ${QEMU_PID}..."
        kill -15 "${QEMU_PID}" 2>/dev/null || kill -9 "${QEMU_PID}" 2>/dev/null
    fi
    rm -f "${PID_FILE}"
}
trap cleanup EXIT

# 3. Monitor Serial Console Log
echo "Monitoring serial console output for target systemd milestone..."
ELAPSED=0
STATUS=1

while [[ ${ELAPSED} -lt ${TIMEOUT_SECS} ]]; do
    if ! kill -0 "${QEMU_PID}" 2>/dev/null; then
        echo "ERROR: QEMU process terminated unexpectedly."
        break
    fi

    if [[ -f "${LOG_FILE}" ]]; then
        # Strip terminal color codes so the patterns can match
        LC_ALL=C sed -E 's/\x1b\[[0-9;?]*[A-Za-z]//g; s/\r//g' "${LOG_FILE}" > "${CLEAN_LOG}" || true

        # Check for kernel panic
        if grep -aE "${PANIC_PATTERN}" "${CLEAN_LOG}" &>/dev/null; then
            echo "FAILED: Kernel panic detected in serial log!"
            grep -aE -A 10 "${PANIC_PATTERN}" "${CLEAN_LOG}" || true
            STATUS=1
            break
        fi

        # Check for clean boot milestone
        if grep -aE "${SUCCESS_PATTERN}" "${CLEAN_LOG}" &>/dev/null; then
            echo "SUCCESS: Boot milestone reached in ${ELAPSED} seconds!"
            grep -aE "${SUCCESS_PATTERN}" "${CLEAN_LOG}" | head -n 3 || true
            STATUS=0
            break
        fi
    fi

    sleep 2
    ELAPSED=$((ELAPSED + 2))
done

if [[ ${STATUS} -ne 0 && ${ELAPSED} -ge ${TIMEOUT_SECS} ]]; then
    echo "ERROR: Boot timed out after ${TIMEOUT_SECS} seconds without reaching target milestone."
    if [[ -f "${LOG_FILE}" ]]; then
        echo "--- Last 50 lines of serial log ---"
        tail -n 50 "${LOG_FILE}" || true
        echo "-----------------------------------"
    fi
fi

# Clean exit
cleanup
trap - EXIT

if [[ ${STATUS} -eq 0 ]]; then
    echo "======================================================================"
    echo "VM SMOKE TEST PASSED: Clean boot and service milestone verified."
    echo "======================================================================"
    exit 0
else
    echo "======================================================================"
    echo "VM SMOKE TEST FAILED: See logs in ${LOG_FILE}"
    echo "======================================================================"
    if [[ -f "${CLEAN_LOG}" ]]; then
        echo "--- Full Serial Log Output ---"
        cat "${CLEAN_LOG}" || true
        echo "------------------------------"
    fi
    exit 1
fi
