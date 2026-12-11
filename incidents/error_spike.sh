#!/usr/bin/env bash
# Send mixed good and failing requests for 2.5 minutes.
end=$((SECONDS + 150))
while [ $SECONDS -lt $end ]; do
  curl -s -o /dev/null localhost:8080/items
  curl -s -o /dev/null localhost:8080/chaos/error
  sleep 0.5
done
