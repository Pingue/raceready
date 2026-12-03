"""Gunicorn entrypoint: `gunicorn wsgi:app`.

Separate from raceready.py so that importing raceready.py (as the tests do)
never triggers the one-time startup work below.
"""
import os

from raceready import app, get_db_connection, load_tasks_from_json, export_tasks_to_json, tasks_json_path

_startup_con = get_db_connection()
if os.path.exists(tasks_json_path):
    # tasks.json is the source of truth: rebuild task definitions from it.
    load_tasks_from_json(_startup_con)
else:
    # First run with this feature: seed tasks.json from whatever's already in the DB.
    export_tasks_to_json(_startup_con)
_startup_con.close()
