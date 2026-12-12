#!/bin/sh
set -eu
set -o pipefail

# Hub upgrade also checks data files and can report a download with no changes.
hub_state() {
    cscli --error hub list -o raw || return
    find -L /var/lib/crowdsec/data -maxdepth 1 -type f ! -name 'crowdsec.db*' -print0 |
        sort -z | xargs -0 -r sha256sum
}

cscli --error hub update
before=$(hub_state)
cscli --error hub upgrade
after=$(hub_state)

if [ "$before" != "$after" ]; then
    crowdsec -t -error
    kill -HUP "$(pidof crowdsec)"
fi
