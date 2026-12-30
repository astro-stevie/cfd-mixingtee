#!/usr/bin/env bash
# Copy one OpenFOAM case between this machine and the course cluster.
# See cluster/README.md for the set-up and the workflow.
set -euo pipefail

host=${CLUSTER_HOST:-cfd-student} # alias in ~/.ssh/config

usage() {
    echo "Usage: cluster/sync.sh push|pull <case-dir> [rsync options, e.g. -n for a dry run]" >&2
    exit 1
}

[ $# -ge 2 ] || usage
action=$1
case_dir=${2%/}
shift 2

cd "$(dirname "$0")/.."

# Sets remote_root, the personal folder on the shared account. Not in Git.
remote_root=
[ ! -f cluster/local.conf ] || . cluster/local.conf
[ -n "$remote_root" ] || { echo "Set remote_root in cluster/local.conf (see cluster/README.md)." >&2; exit 1; }

case "/$case_dir/" in
    //* | */../* | */./*) echo "Give the case relative to the repository root." >&2; exit 1 ;;
esac
[ -f "$case_dir/system/controlDict" ] || { echo "No OpenFOAM case in '$case_dir'." >&2; exit 1; }

case $action in
    push)
        # Inputs only, including the mesh. Results on the cluster are never touched.
        # The personal folder must already exist: a typo must not create a new one.
        ssh "$host" "cd '$remote_root' && mkdir -p '$case_dir'"
        rsync -avz "$@" \
            --exclude='/[1-9]*/' --exclude='/0.[0-9]*/' \
            --exclude='/processor*/' --exclude='/postProcessing/' \
            --exclude='/log.*' --exclude='/*.o[0-9]*' --exclude='/*.msh' \
            "$case_dir/" "$host:$remote_root/$case_dir/"
        ;;
    pull)
        # Results only, so local inputs can never be overwritten.
        rsync -avz "$@" \
            --include='/[1-9]*/***' --include='/0.[0-9]*/***' \
            --include='/postProcessing/***' \
            --include='/log.*' --include='/*.o[0-9]*' --exclude='*' \
            "$host:$remote_root/$case_dir/" "$case_dir/"
        ;;
    *) usage ;;
esac
