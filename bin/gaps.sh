#!/bin/bash

day="2026-12-01"
today=$(date -u +%F)
hour=$(date -u +%H)

while [ "$day" != "$today" ]; do
    if [ ! -f "raw/$day/0900.jsonl.xz" ]; then
        if [ ! -f "raw/$day/0900.jsonl.gz" ]; then
            echo "$day 09:00 UTC"
        fi
    fi
    day=$(date -u -d "$day + 1 day" +%F)
done

if [ "$hour" -ge 10 ]; then
    if [ ! -f "raw/$today/0900.jsonl.xz" ]; then
        if [ ! -f "raw/$today/0900.jsonl.gz" ]; then
            echo "$today 09:00 UTC"
        fi
    fi
fi
