#!/bin/sh
set -eu

script_dir=$(CDPATH= cd "$(dirname "$0")" && pwd)
repo_root=$(CDPATH= cd "$script_dir/.." && pwd)
container_name=nginx-tinh

if docker container inspect "$container_name" >/dev/null 2>&1; then
    docker rm -f "$container_name" >/dev/null
fi

docker run -d \
    --name "$container_name" \
    --restart always \
    -p 8083:80 \
    --mount "type=bind,source=$repo_root/intern/site,target=/usr/share/nginx/html,readonly" \
    nginx:1.26-alpine
