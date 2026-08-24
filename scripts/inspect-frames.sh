#!/usr/bin/env bash

set -euo pipefail

source "$(dirname -- "${BASH_SOURCE[0]}")/lib.sh"

WPA2_CAPTURE="$FIXTURES_DIR/wpa2-psk-ccmp.cap"
WPA3_CAPTURE="$FIXTURES_DIR/wpa3-sae.pcap"
WPA2_AP='00:0b:86:c2:a4:85'
WPA3_AP='02:00:00:00:00:00'

require_command tshark

print_rsn_evidence() {
    local capture=$1
    local frame=$2
    local ssid=$3
    local expected_akm=$4
    local akm_name=$5
    local expected_mfpc=$6
    local expected_mfpr=$7
    local observed_frame pairwise akm mfpc mfpr

    observed_frame=$(tshark -r "$capture" \
        -Y "frame.number == $frame && wlan.ssid == \"$ssid\"" \
        -T fields -e frame.number 2>/dev/null)

    IFS='|' read -r pairwise akm mfpc mfpr < <(
        tshark -r "$capture" -Y "frame.number == $frame" -T fields \
            -E separator='|' \
            -e wlan.rsn.pcs.type \
            -e wlan.rsn.akms.type \
            -e wlan.rsn.capabilities.mfpc \
            -e wlan.rsn.capabilities.mfpr 2>/dev/null
    )

    if [[ $observed_frame != "$frame" || $pairwise != 4 || \
        $akm != "$expected_akm" || $mfpc != "$expected_mfpc" || \
        $mfpr != "$expected_mfpr" ]]; then
        printf 'Unexpected RSN advertisement in frame %s.\n' "$frame" >&2
        exit 1
    fi

    printf 'RSN advertisement (Beacon frame %s):\n' "$frame"
    printf '  SSID: %s\n' "$ssid"
    printf '  Pairwise cipher type 4: CCMP-128 (AES-based data protection)\n'
    printf '  AKM type %s: %s\n' "$akm" "$akm_name"
    printf '  Protected Management Frames: capable=%s required=%s\n' "$mfpc" "$mfpr"
}

classify_eapol_frames() {
    local capture=$1
    local ap=$2
    local expected_sequence=$3
    local raw table actual_sequence frame message

    raw=$(tshark -r "$capture" -Y eapol -T fields \
        -E separator='|' \
        -e frame.number \
        -e wlan.sa \
        -e wlan.da \
        -e eapol.keydes.replay_counter \
        -e wlan_rsna_eapol.keydes.key_info.key_ack \
        -e wlan_rsna_eapol.keydes.key_info.key_mic \
        -e wlan_rsna_eapol.keydes.key_info.install \
        -e wlan_rsna_eapol.keydes.key_info.secure \
        -e wlan_rsna_eapol.keydes.data_len 2>/dev/null)

    table=$(
        while IFS='|' read -r frame source destination replay ack mic install secure data_len; do
            local_message='Unknown'
            nonce='-'
            purpose='Inspect Key Information flags'

            if [[ $ack == True && $mic == False ]]; then
                local_message='M1'
                nonce='ANonce'
                purpose='AP starts PTK setup'
            elif [[ $ack == False && $mic == True && $data_len != 0 ]]; then
                local_message='M2'
                nonce='SNonce'
                purpose='STA sends SNonce and proves PTK possession'
            elif [[ $ack == True && $mic == True && $install == True ]]; then
                local_message='M3'
                nonce='ANonce'
                purpose='AP authenticates and sends protected key data'
            elif [[ $ack == False && $mic == True && $data_len == 0 ]]; then
                local_message='M4'
                purpose='STA confirms key installation'
            fi

            if [[ $source == "$ap" ]]; then
                direction='AP->STA'
            else
                direction='STA->AP'
            fi

            printf '%-6s %-4s %-8s %-7s %-7s %-5s %-7s %-7s %s\n' \
                "$frame" "$local_message" "$direction" "$replay" "$nonce" \
                "$mic" "$install" "$secure" "$purpose"
        done <<<"$raw"
    )

    printf '%-6s %-4s %-8s %-7s %-7s %-5s %-7s %-7s %s\n' \
        'Frame' 'Msg' 'Direction' 'Replay' 'Nonce' 'MIC' 'Install' 'Secure' 'Meaning'
    printf '%s\n' "$table"

    actual_sequence=''
    while read -r frame message _; do
        actual_sequence+="${actual_sequence:+ }$frame:$message"
    done <<<"$table"

    if [[ $actual_sequence != "$expected_sequence" ]]; then
        printf 'Unexpected EAPOL sequence.\nExpected: %s\nActual:   %s\n' \
            "$expected_sequence" "$actual_sequence" >&2
        exit 1
    fi
}

print_sae_frames() {
    local raw table actual_sequence frame step

    raw=$(tshark -r "$WPA3_CAPTURE" -Y 'wlan.fixed.auth.alg == 3' -T fields \
        -E separator='|' \
        -e frame.number \
        -e wlan.sa \
        -e wlan.da \
        -e wlan.fixed.sae_message_type \
        -e wlan.fixed.status_code \
        -e wlan.fixed.finite_cyclic_group \
        -e wlan.fixed.send_confirm 2>/dev/null)

    table=$(
        while IFS='|' read -r frame source destination message_type status group confirm_counter; do
            if [[ $source == "$WPA3_AP" ]]; then
                direction='AP->STA'
            else
                direction='STA->AP'
            fi

            if [[ $message_type == 1 ]]; then
                step='Commit'
                detail="group=$group; public scalar and element"
            else
                step='Confirm'
                detail="counter=$confirm_counter; shared-secret confirmation"
            fi

            printf '%-6s %-8s %-8s %-8s %s\n' \
                "$frame" "$step" "$direction" "$status" "$detail"
        done <<<"$raw"
    )

    printf '%-6s %-8s %-8s %-8s %s\n' 'Frame' 'SAE step' 'Direction' 'Status' 'Meaning'
    printf '%s\n' "$table"

    actual_sequence=''
    while read -r frame step _; do
        actual_sequence+="${actual_sequence:+ }$frame:$step"
    done <<<"$table"

    if [[ $actual_sequence != '5:Commit 7:Commit 9:Confirm 11:Confirm' ]]; then
        printf 'Unexpected SAE sequence: %s\n' "$actual_sequence" >&2
        exit 1
    fi
}

show_wpa2() {
    require_fixture "$WPA2_CAPTURE"
    banner 'WPA2 frame study: advertised security and key installation'
    print_rsn_evidence "$WPA2_CAPTURE" 7 linksys 2 'PSK' False False
    printf '\nEAPOL-Key messages (three complete exchanges):\n'
    classify_eapol_frames "$WPA2_CAPTURE" "$WPA2_AP" \
        '50:M1 51:M2 53:M3 54:M4 89:M1 90:M2 92:M3 93:M4 339:M1 340:M2 343:M3 344:M4'
    printf '\nKey point: EAPOL type 3 means EAPOL-Key; it is not the M1-M4 number.\n'
}

show_wpa3() {
    require_fixture "$WPA3_CAPTURE"
    banner 'WPA3 frame study: SAE authentication and key installation'
    print_rsn_evidence "$WPA3_CAPTURE" 1 WPA3-Network 8 'SAE' True True
    printf '\nSAE authentication management frames:\n'
    print_sae_frames
    printf '\nAssociation management frames:\n'
    printf '  Frame 13  STA->AP  Association Request: selects SAE/CCMP parameters\n'
    printf '  Frame 15  AP->STA  Association Response: status success\n'
    printf '\nEAPOL-Key messages after SAE (one complete exchange):\n'
    classify_eapol_frames "$WPA3_CAPTURE" "$WPA3_AP" \
        '17:M1 19:M2 21:M3 23:M4'
    printf '\nKey point: SAE establishes the PMK; EAPOL then installs session keys.\n'
    printf 'The EAPOL MIC proves PMK possession but is not passively recomputable\n'
    printf 'from each password guess in the WPA2-PSK way.\n'
}

case ${1:-all} in
    wpa2)
        show_wpa2
        ;;
    wpa3)
        show_wpa3
        ;;
    all)
        show_wpa2
        show_wpa3
        ;;
    *)
        printf 'Usage: %s [wpa2|wpa3|all]\n' "${0##*/}" >&2
        exit 2
        ;;
esac
