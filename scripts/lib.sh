#!/usr/bin/env bash

set -euo pipefail

LAB_ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
FIXTURES_DIR="$LAB_ROOT/fixtures"
WORDLIST="$LAB_ROOT/wordlists/lab-candidates.txt"
BUILD_DIR="$LAB_ROOT/build"

banner() {
    local title=$1
    printf '\n============================================================\n'
    printf '%s\n' "$title"
    printf '============================================================\n'
}

require_command() {
    local command_name=$1
    if ! command -v "$command_name" >/dev/null 2>&1; then
        printf 'Missing required command: %s\n' "$command_name" >&2
        exit 1
    fi
}

require_fixture() {
    local fixture=$1
    if [[ ! -s "$fixture" ]]; then
        printf 'Missing fixture: %s\nRun scripts/download-fixtures.sh first.\n' "$fixture" >&2
        exit 1
    fi
}
