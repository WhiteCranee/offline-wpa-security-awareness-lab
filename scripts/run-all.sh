#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)

"$SCRIPT_DIR/verify-fixtures.sh"
"$SCRIPT_DIR/exercise-wpa1.sh"
"$SCRIPT_DIR/exercise-wpa2.sh"
"$SCRIPT_DIR/exercise-wpa3.sh"

printf '\nAll offline capture exercises completed successfully.\n'
