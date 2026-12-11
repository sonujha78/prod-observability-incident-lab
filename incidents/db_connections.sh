#!/usr/bin/env bash
# Hold 90 idle Postgres connections for 5 minutes.
docker exec -d lab-app-1 python -c "
import psycopg, time
held = [psycopg.connect(application_name='drill', autocommit=True) for _ in range(90)]
time.sleep(300)
"
