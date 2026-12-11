#!/usr/bin/env bash
# Create a large unindexed table, then query it with 8 parallel users for 3 minutes.
docker exec lab-postgres-1 psql -U app -d app -c "
CREATE TABLE IF NOT EXISTS events AS
SELECT g AS id, (random()*100000)::int AS user_id FROM generate_series(1,3000000) g;"
end=$((SECONDS + 180))
for w in $(seq 8); do
  (while [ $SECONDS -lt $end ]; do curl -s -o /dev/null "localhost:8080/chaos/search?user_id=$RANDOM"; done) &
done
wait
