#!/bin/bash

set -o pipefail

mkdir -p data
rm -f data/dataset.csv

echo "snapshot_utc,ticker,board_token,job_id,title,location,first_published,updated_at,job_url" > data/dataset.tmp

for file in $(find raw -type f | sort); do
    if [[ "$file" == *.jsonl.gz ]]; then
        gzip -dc "$file" || exit 1
    elif [[ "$file" == *.jsonl.xz ]]; then
        xz -dc "$file" || exit 1
    fi
done | jq -r '
    select(.ok == true) |
    . as $board |
    .response.jobs[] |
    [
        $board.requested_at_utc,
        $board.ticker,
        $board.board_token,
        .id,
        .title,
        .location.name,
        .first_published,
        .updated_at,
        .absolute_url
    ] |
    map(if type == "string" then gsub("[\r\n]+"; " ") else . end) |
    @csv
' | sort >> data/dataset.tmp || exit 1

mv data/dataset.tmp data/dataset.csv
