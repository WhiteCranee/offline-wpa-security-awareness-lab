#!/usr/bin/env bash

set -euo pipefail

source "$(dirname -- "${BASH_SOURCE[0]}")/lib.sh"

require_command sha256sum
require_command tshark

cd "$LAB_ROOT"
sha256sum --check fixtures/manifest.sha256

for fixture in \
    fixtures/wpa1-psk-tkip.cap \
    fixtures/wpa2-psk-ccmp.cap \
    fixtures/wpa3-sae.pcap; do
    frame_count=$(tshark -r "$fixture" -T fields -e frame.number 2>/dev/null | wc -l)
    eapol_count=$(tshark -r "$fixture" -Y eapol -T fields -e frame.number 2>/dev/null | wc -l)
    if (( frame_count == 0 || eapol_count == 0 )); then
        printf 'Fixture validation failed: %s\n' "$fixture" >&2
        exit 1
    fi
    printf '%-31s frames=%-5s eapol=%s\n' "$fixture" "$frame_count" "$eapol_count"
done
