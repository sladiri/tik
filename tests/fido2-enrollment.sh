#!/bin/bash

set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
module="${root}/usr/lib/tik/modules/post/15-encrypt"
migration="${root}/usr/lib/tik/lib/tik-migration"

# Load function definitions without running the module entry points.
source <(/usr/bin/awk '/^generate_recoveryKey$/ { exit } { print }' "${module}")

metadata_state="$(mktemp)"
trap 'rm -f "${metadata_state}"' EXIT
printf '0\n' >"${metadata_state}"
luks_metadata() {
    if [ "$(<"${metadata_state}")" -eq 0 ]; then
        printf '%s\n' '{"keyslots":{},"tokens":{}}'
        printf '1\n' >"${metadata_state}"
    else
        printf '%s\n' '{"keyslots":{"1":{}},"tokens":{"0":{"type":"systemd-fido2","keyslots":["1"],"fido2-clientPin-required":false,"fido2-up-required":true,"fido2-uv-required":false}}}'
    fi
}
fido2_devices() { printf '%s\n' /dev/hidraw0; }
fido2_unlocks() { return 0; }
fido2_failure() { return 1; }
d_opt() { return 0; }
log() { :; }
prun-opt() { retval=0; }

TIK_CRYPT_PART=/dev/test
tik_keyfile=/run/test-key
retval=0

enroll_fido2

if /usr/bin/grep -q 'fido2-clientPin-required' "${module}" "${migration}"; then
    printf '%s\n' 'Enrollment still requires exact negotiated PIN metadata' >&2
    exit 1
fi

printf '%s\n' 'FIDO2 enrollment negotiation test passed'
