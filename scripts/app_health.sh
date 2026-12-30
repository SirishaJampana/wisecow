#!/bin/bash

URL=$1

if [ -z "$URL" ]; then
    echo "Usage: ./app_health.sh <url>"
    exit 1
fi

# get only the status code, wait 10 seconds at most
status=$(curl -s -o /dev/null -w "%{http_code}" --max-time 10 "$URL")

# 2xx means success and 3xx means redirect
if [ "$status" -ge 200 ] && [ "$status" -lt 400 ]; then
    echo "$URL is UP (status code: $status)"
else
    # status code is 000 when there is no response
    echo "$URL is DOWN (status code: $status)"
    exit 1
fi
