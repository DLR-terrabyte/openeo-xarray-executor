#!/bin/bash

# stop when error
set -euo pipefail

# image tag
image_tag=${1:-latest}

# repo
repo=${2:-dlr-terrabyte}

data_path=/dss/dsstbyfs02/pn49cu/pn49cu-dss-0010/openeo_tb_test

IMAGE="ghcr.io/$repo/openeo-xarray-executor:$image_tag"
TARGET="$data_path/openeo-executor-flat.sqfs"
OLD="$data_path/OLD.sqfs"

# load module path
module use /dss/dsstbyfs01/pn56su/pn56su-dss-0020/usr/share/modules/files/

# load the charliecloud module
module load charliecloud

#pull the docker image from ghcr
ch-image --storage "$data_path/$image_tag.ch" pull "$IMAGE"

# save old sqfs
if [[ -e "$TARGET" ]]; then
    mv -f "$TARGET" "$OLD"
fi

# create new ch image, fall back to old version in case of error
if ch-convert --storage "$data_path/$image_tag.ch" "$IMAGE" "$TARGET"; then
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