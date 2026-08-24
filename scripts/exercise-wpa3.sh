#!/usr/bin/env bash

set -euo pipefail

source "$(dirname -- "${BASH_SOURCE[0]}")/lib.sh"

CAPTURE="$FIXTURES_DIR/wpa3-sae.pcap"
HASH_OUTPUT="$BUILD_DIR/wpa3.22000"
require_command hcxpcapngtool
require_command tshark
require_fixture "$CAPTURE"

banner 'Exercise 3: WPA3-SAE passive-capture resistance'
printf 'Fixture SSID: WPA3-Network\nDocumented lab password: abcdefgh\n\n'
printf 'SAE authentication and EAPOL frames:\n'
tshark -r "$CAPTURE" \
    -Y 'wlan.fixed.auth.alg == 3 || eapol' \
    -T fields \
    -e frame.number -e wlan.fc.type_subtype -e wlan.fixed.auth.alg \
    -e wlan.fixed.auth_seq -e wlan.fixed.status_code -e eapol.type \
    2>/dev/null

printf '\nAttempting to extract an offline password verifier:\n'
mkdir -p "$BUILD_DIR"
rm -f "$HASH_OUTPUT"
result=$(hcxpcapngtool -o "$HASH_OUTPUT" "$CAPTURE" 2>&1)
printf '%s\n' "$result"

if [[ -s "$HASH_OUTPUT" ]]; then
    printf 'Unexpected result: hcxtools wrote a passive SAE password hash.\n' >&2
    exit 1
fi

if ! grep -Fq 'not supported by hashcat/JtR' <<<"$result"; then
    printf 'Expected SAE unsupported-verifier message was not present.\n' >&2
    exit 1
fi

printf '\nExpected result: no hash was written because passive SAE traffic\n'
printf 'does not provide the WPA/WPA2-style password verifier.\n'
