#!/bin/sh
set -eu

container_name=pg-csv

if docker container inspect "$container_name" >/dev/null 2>&1; then
    docker rm -f "$container_name" >/dev/null
fi

docker run -d \
    --name "$container_name" \
    --restart unless-stopped \
    -e POSTGRES_DB=baocao \
    -e POSTGRES_USER=baocao \
    -e POSTGRES_PASSWORD=csv2026 \
    -p 5435:5432 \
    -v pgdata-csv:/var/lib/postgresql/data \
    postgres:15-alpine

i=0
while [ "$i" -lt 30 ]; do
    if docker exec "$container_name" pg_isready -U baocao -d baocao >/dev/null 2>&1; then
        exit 0
    fi
    i=$((i + 1))
    sleep 1
done

echo "PostgreSQL container did not become ready within 30 seconds" >&2
exit 1
