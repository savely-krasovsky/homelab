#!/bin/sh
set -eu

case "$SSH_ORIGINAL_COMMAND" in
    'rsync --server --daemon .')
        test -d /var/mnt/docker/blog
        test -w /var/mnt/docker/blog
        systemctl --user is-active --quiet ipfs.service
        exec rsync --server --daemon --config="$HOME/.config/blog/rsyncd.conf" .
        ;;
    publish)
        systemctl --user start ipfs-publish-blog.service
        exec podman exec ipfs cat /data/ipfs/blog.cid
        ;;
    *)
        exit 1
        ;;
esac
