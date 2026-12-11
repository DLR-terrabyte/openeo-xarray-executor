#!/bin/bash
set -euo pipefail

image_tag=${1:-latest}
repo=${2:-dlr-terrabyte}
data_path=/dss/dsstbyfs02/pn49cu/pn49cu-dss-0010/openeo_tb_test

STORAGE="$data_path/ch-storage"
IMAGE="ghcr.io/$repo/openeo-xarray-executor:$image_tag"
TARGET="$data_path/openeo-executor-flat.sqfs"
OLD="$data_path/OLD.sqfs"

# load module path
module use /dss/dsstbyfs01/pn56su/pn56su-dss-0020/usr/share/modules/files/

# load the charliecloud module
module load charliecloud

#pull the docker image from ghcr
ch-image --storage "$STORAGE" --no-cache pull "$IMAGE"

# save old sqfs
if [[ -e "$TARGET" ]]; then
    mv -f "$TARGET" "$OLD"
fi

if ch-convert --storage "$STORAGE" "$IMAGE" "$TARGET" 2> >(grep -v "Unrecognised xattr prefix system.gpfs_nfs4_acl" >&2); then
    rm -f "$OLD"
    echo "Conversion successful: $TARGET"
else
    echo "Error: ch-convert failed." >&2
    rm -f "$TARGET"
    if [[ -e "$OLD" ]]; then
        mv -f "$OLD" "$TARGET"
        echo "Reset to last version." >&2
    fi
    exit 1
fi

# cleanup: delete .ch file
ch-image --storage "$STORAGE" delete "$IMAGE"