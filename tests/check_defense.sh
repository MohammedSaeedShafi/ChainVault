#!/bin/bash

set -euo pipefail
export PATH="$PATH:/usr/sbin:/sbin"

fail() {
    echo "FAIL: $1" >&2
    exit 1
}

#check the number of arguments
[[ $# -eq 1 ]] ||
    fail "Usage: bash $0 copy.raw"  

DEFENDED_COPY="$1"

#check existence of the defended copy
[[  -f "$DEFENDED_COPY" ]] ||
    fail "Defended copy not found"

#verifying that the defended copy is a LUKS volume
cryptsetup isLuks --type luks2 -- "$DEFENDED_COPY" ||
    fail "Defended copy is not a LUKS2 volume"

#verify the plaintext marker is absent
if grep -a -F -- "marker=" "$DEFENDED_COPY" >/dev/null; then
    fail "Marker is still readable in the defended copy"
elif [[ $? -ne 1 ]]; then
    fail "Unable to read defended copy"
fi

#read the LUKS2 header
HEADER=$(LC_ALL=C cryptsetup luksDump -- "$DEFENDED_COPY") ||
    fail "Cannot read the LUKS2 header"

#check for remaining key slots
grep -E '^[[:space:]]*[0-9]+:[[:space:]]+luks2' \
    <<< "$HEADER" >/dev/null &&
    fail "A LUKS2 key slot remains"

#confirm the key slot section is empty
[[ "$HEADER" == *$'\nKeyslots:\nTokens:'* ]] ||
    fail "Key slot section is missing, nonempty or unrecognized"

echo "PASS"