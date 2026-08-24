#!/usr/bin/env bash

set -euo pipefail

source "$(dirname -- "${BASH_SOURCE[0]}")/lib.sh"

require_command curl
require_command sha256sum

AIRCRACK_COMMIT=115693aa2abf44616ed0272f8d450baa8793756c
BASE_URL="https://raw.githubusercontent.com/aircrack-ng/aircrack-ng/$AIRCRACK_COMMIT/test"

mkdir -p "$FIXTURES_DIR"

if (cd "$LAB_ROOT" && sha256sum --status --check fixtures/manifest.sha256); then
    printf 'Fixtures are already present and verified.\n'
    exit 0
fi

download() {
    local source_name=$1
    local destination_name=$2
    local destination="$FIXTURES_DIR/$destination_name"
    local temporary="$destination.download"

    printf 'Downloading %s\n' "$destination_name"
    curl --fail --location --silent --show-error \
        "$BASE_URL/$source_name" \
        --output "$temporary"
    mv --force "$temporary" "$destination"
}

download wpa-psk-linksys.cap wpa1-psk-tkip.cap
download wpa2-psk-linksys.cap wpa2-psk-ccmp.cap
download wpa3-psk.pcap wpa3-sae.pcap

cd "$LAB_ROOT"
sha256sum --check fixtures/manifest.sha256
printf '\nFixtures downloaded and verified.\n'
