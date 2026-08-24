#!/usr/bin/env bash

set -euo pipefail

source "$(dirname -- "${BASH_SOURCE[0]}")/lib.sh"

require_command pandoc
require_command weasyprint

mkdir -p "$BUILD_DIR" "$LAB_ROOT/deliverables"

build_document() {
    local source_name=$1
    local output_name=$2
    local title=$3
    local html="$BUILD_DIR/$output_name.html"
    local pdf="$LAB_ROOT/deliverables/$output_name.pdf"

    pandoc "$LAB_ROOT/docs/$source_name" \
        --standalone \
        --from gfm \
        --metadata "pagetitle=$title" \
        --output "$html"
    weasyprint --quiet --stylesheet "$LAB_ROOT/docs/print.css" "$html" "$pdf"
    printf 'Built %s\n' "$pdf"
}

build_document worksheet.md worksheet 'Offline WPA Security Awareness Lab'
build_document answer-key.md answer-key 'Offline WPA Lab: Instructor Answer Key'
build_document packet-analysis-guide.md packet-analysis-guide \
    'WPA2 And WPA3 Frame Analysis Guide'
