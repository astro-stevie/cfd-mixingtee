#!/usr/bin/env bash
# Copy one OpenFOAM case between this machine and the course cluster.
# See cluster/README.md for the set-up and the workflow.
set -euo pipefail

host=${CLUSTER_HOST:-cfd-student}        # alias in ~/.ssh/config
remote_root=${CLUSTER_DIR:-cfd-mixingtee} # relative to the cluster home directory

usage() {
    echo "Usage: cluster/sync.sh push|pull <case-dir> [rsync options, e.g. -n for a dry run]" >&2
    exit 1
}

[ $# -ge 2 ] || usage
action=$1
case_dir=${2%/}
shift 2

cd "$(dirname "$0")/.."
case "/$case_dir/" in
    //* | */../* | */./*) echo "Give the case relative to the repository root." >&2; exit 1 ;;
esac
[ -f "$case_dir/system/controlDict" ] || { echo "No OpenFOAM case in '$case_dir'." >&2; exit 1; }

case $action in
    push)
        # Inputs only, including the mesh. Results on the cluster are never touched.
        ssh "$host" "mkdir -p '$remote_root/$case_dir'"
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
