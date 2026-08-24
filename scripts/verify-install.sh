#!/usr/bin/env bash

set -euo pipefail

source "$(dirname -- "${BASH_SOURCE[0]}")/lib.sh"

for tool in aircrack-ng hashcat hcxpcapngtool tshark pandoc weasyprint; do
    require_command "$tool"
done

if [[ ${LAB_REQUIRE_GUI:-1} == 1 ]]; then
    require_command wireshark
    require_command kex
fi

banner 'Installed tool versions'
printf 'Kali:       %s\n' "$(. /etc/os-release; printf '%s' "$PRETTY_NAME")"
printf 'Aircrack:   %s\n' "$(aircrack-ng --help 2>&1 | grep -m1 'Aircrack-ng')"
printf 'Tshark:     %s\n' "$(tshark --version 2>/dev/null | sed -n '1p')"
printf 'Hashcat:    %s\n' "$(hashcat --version)"
printf 'hcxtools:   %s\n' "$(hcxpcapngtool --version 2>&1 | sed -n '1p')"
printf 'Pandoc:     %s\n' "$(pandoc --version | sed -n '1p')"
printf 'WeasyPrint: %s\n' "$(weasyprint --version)"
if [[ ${LAB_REQUIRE_GUI:-1} != 1 ]]; then
    printf 'Desktop:    skipped for container verification\n'
fi

"$LAB_ROOT/scripts/run-all.sh"
"$LAB_ROOT/scripts/build-docs.sh"

for pdf in \
    deliverables/worksheet.pdf \
    deliverables/answer-key.pdf \
    deliverables/packet-analysis-guide.pdf; do
    if [[ ! -s "$LAB_ROOT/$pdf" ]]; then
        printf 'Missing generated PDF: %s\n' "$pdf" >&2
        exit 1
    fi
done

printf '\nInstallation and lab verification passed.\n'
