#!/usr/bin/env bash

set -euo pipefail

source "$(dirname -- "${BASH_SOURCE[0]}")/lib.sh"

CAPTURE="$FIXTURES_DIR/wpa2-psk-ccmp.cap"
require_command aircrack-ng
require_command tshark
require_fixture "$CAPTURE"

banner 'Exercise 2: WPA2-PSK with CCMP'
printf 'Fixture SSID: linksys\nExpected lab key: dictionary\n\n'
printf 'EAPOL frames in the saved capture:\n'
tshark -r "$CAPTURE" -Y eapol -T fields \
    -e frame.number -e wlan.sa -e wlan.da -e eapol.type 2>/dev/null

printf '\nTesting the small lab candidate list offline:\n'
result=$(aircrack-ng -q -a 2 -e linksys -w "$WORDLIST" "$CAPTURE" 2>&1)
printf '%s\n' "$result"
if ! grep -Fq 'KEY FOUND! [ dictionary ]' <<<"$result"; then
    printf 'WPA2 expected key was not recovered.\n' >&2
    exit 1
fi
