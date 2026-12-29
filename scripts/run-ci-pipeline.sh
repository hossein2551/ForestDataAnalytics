#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."

CONTAINER="forest-ci-sql"

export FOREST_SQL_SERVER="127.0.0.1,1433"
export FOREST_SQL_USER="sa"
export FOREST_SQL_PASSWORD="Aa1!$(openssl rand -hex 16)"
export FOREST_SQL_DATABASE="ForestAnalyticsDW"
export FOREST_SQL_TRUST_CERT="yes"
export SQLCMDPASSWORD="$FOREST_SQL_PASSWORD"

echo "::add-mask::$FOREST_SQL_PASSWORD"

cleanup() {
    docker rm -f "$CONTAINER" >/dev/null 2>&1 || true
}

trap cleanup EXIT

docker run -d \
    --name "$CONTAINER" \
    -e ACCEPT_EULA=Y \
    -e MSSQL_PID=Developer \
    -e MSSQL_SA_PASSWORD="$FOREST_SQL_PASSWORD" \
    -p 127.0.0.1:1433:1433 \
    mcr.microsoft.com/mssql/server:2025-latest

sql() {
    /opt/mssql-tools18/bin/sqlcmd \
        -S "$FOREST_SQL_SERVER" \
        -U "$FOREST_SQL_USER" \
        -C -b "$@"
}

echo "Waiting for SQL Server..."

ready=false

for attempt in $(seq 1 60); do
    if sql -l 3 -d master -Q "SELECT 1" >/dev/null 2>&1; then
        ready=true
        break
    fi

    sleep 2
done

if [[ "$ready" != true ]]; then
    docker logs "$CONTAINER"
    exit 1
fi

echo "SQL Server is ready"

sql -d master -i sql/001_initialize.sql

sql -d ForestAnalyticsDW -i sql/002_bronze_tables.sql
sql -d ForestAnalyticsDW -i sql/003_silver_tables.sql

uv run --locked python src/generate_data.py

for batch in 1 2; do
    echo "Running pipeline batch $batch"

    uv run --locked python src/ingest.py

    for file in sql/00{4,5,6,7,8,9}_*.sql; do
        echo "Executing $file"
        sql -d ForestAnalyticsDW -i "$file"
    done
done

echo "CI INTEGRATION TESTS PASSED"
