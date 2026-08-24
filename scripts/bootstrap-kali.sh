#!/usr/bin/env bash

set -euo pipefail

if (( EUID != 0 )); then
    printf 'Run this script as root inside Kali Linux.\n' >&2
    exit 1
fi

export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y \
    kali-linux-wsl kali-win-kex aircrack-ng hashcat hcxtools \
    tshark wireshark pandoc weasyprint jq curl ca-certificates \
    make fonts-liberation fonts-dejavu clinfo
apt-get clean
