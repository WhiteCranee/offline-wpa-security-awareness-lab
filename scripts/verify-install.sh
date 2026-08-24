#!/usr/bin/env bash

set -euo pipefail

source "$(dirname -- "${BASH_SOURCE[0]}")/lib.sh"

passed=0

run_check() {
    local label=$1
    local log status
    shift

    log=$(mktemp)
    if ("$@") >"$log" 2>&1; then
        printf '[PASS] %s\n' "$label"
        rm -f "$log"
        ((passed += 1))
        return
    else
        status=$?
    fi

    printf '[FAIL] %s\n' "$label" >&2
    while IFS= read -r line || [[ -n $line ]]; do
        printf '       %s\n' "$line" >&2
    done <"$log"
    rm -f "$log"
    exit "$status"
}

verify_cli_tools() {
    local tool
    for tool in aircrack-ng curl hashcat hcxpcapngtool pandoc sha256sum \
        tshark weasyprint; do
        require_command "$tool"
    done
}

verify_desktop_tools() {
    require_command wireshark
    require_command kex
}

build_and_verify_documents() {
    local pdf

    "$LAB_ROOT/scripts/build-docs.sh"
    for pdf in \
        deliverables/worksheet.pdf \
        deliverables/answer-key.pdf \
        deliverables/packet-analysis-guide.pdf; do
        if [[ ! -s "$LAB_ROOT/$pdf" ]]; then
            printf 'Missing generated PDF: %s\n' "$pdf" >&2
            return 1
        fi
    done
}

printf '\nOffline WPA lab verification\n'
printf '%s\n' '----------------------------'

run_check 'Required command-line tools are installed' verify_cli_tools
if [[ ${LAB_REQUIRE_GUI:-1} == 1 ]]; then
    run_check 'Wireshark and Win-KeX desktop tools are installed' \
        verify_desktop_tools
fi
run_check 'Fixtures are present and match pinned checksums' \
    "$LAB_ROOT/scripts/download-fixtures.sh"
run_check 'Fixture captures are readable and contain EAPOL' \
    "$LAB_ROOT/scripts/verify-fixtures.sh"
run_check 'WPA1 fixture matches the supplied candidate' \
    "$LAB_ROOT/scripts/exercise-wpa1.sh"
run_check 'WPA2 frames validate and the supplied candidate matches' \
    "$LAB_ROOT/scripts/exercise-wpa2.sh"
run_check 'WPA3-SAE produces no WPA2-style passive verifier' \
    "$LAB_ROOT/scripts/exercise-wpa3.sh"
run_check 'Worksheet, answer key, and frame-guide PDFs build' \
    build_and_verify_documents

printf '\nResult: all %s checks passed.\n' "$passed"
