#!/bin/bash

set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
migration="${root}/usr/lib/tik/lib/tik-migration"

source "${migration}"

mock_retval=0
prun-opt() { retval="${mock_retval}"; }
TIK_MIG_CONTAINER=/tmp/test-migration.luks

tik_migration_luks_metadata
mock_retval=1
if tik_migration_luks_metadata; then
    printf '%s\n' 'Migration metadata helper ignored cryptsetup failure' >&2
    exit 1
fi

if declare -f tik_migration_backup_create | /usr/bin/grep -q 'fido2-clientPin-required'; then
    printf '%s\n' 'Migration enrollment still requires exact negotiated FIDO2 metadata' >&2
    exit 1
fi

if ! declare -f tik_migration_backup_retire | /usr/bin/grep -q 'items=.*jq'; then
    printf '%s\n' 'Migration retirement does not capture jq status' >&2
    exit 1
fi

printf '%s\n' 'Migration FIDO2 review regression test passed'
