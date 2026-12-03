"""Gunicorn entrypoint: `gunicorn wsgi:app`.

Separate from raceready.py so that importing raceready.py (as the tests do)
never triggers the one-time startup work below.
"""
from raceready import app, get_db_connection, bootstrap_tasks

_startup_con = get_db_connection()
bootstrap_tasks(_startup_con)
_startup_con.close()
