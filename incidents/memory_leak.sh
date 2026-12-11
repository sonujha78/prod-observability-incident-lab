#!/usr/bin/env bash
# Fill app memory to about 90%, wait for the alert, then push past the limit.
leak() { curl -s -X POST "localhost:8080/chaos/leak?mb=$1"; echo; }
for i in $(seq 1 18); do leak 10; sleep 1; done
echo "holding for 90s"; sleep 90
for i in $(seq 1 10); do leak 10; sleep 1; done
