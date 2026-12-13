#!/bin/bash
set -euo pipefail
cd /home/step/config

mkdir -p /run/pcscd
pcscd --foreground --disable-polkit &
for i in {1..50}; do
    if [[ -S /run/pcscd/pcscd.comm ]] && opensc-tool -l 2>/dev/null | grep -q Yubico; then
        break
    fi
    sleep 0.2
done

# Check the selected token and issuer before step-ca can use the PIN.
kms=$(jq -er '.kms.uri | split("?")[0]' ca.json)
slot=$(jq -er '.key' ca.json)
actual=$(step-kms-plugin key --kms "$kms" "$slot")
expected=$(step certificate key intermediate_ca.crt)
if [[ "$actual" != "$expected" ]]; then
    echo "YubiKey public key does not match the configured intermediate" >&2
    exit 1
fi

exec step-ca /home/step/config/ca.json
