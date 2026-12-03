# start by pulling the python image
FROM python:3.15-alpine

# copy the requirements file into the image
COPY ./requirements.txt /app/requirements.txt

# switch working directory
WORKDIR /app

# install the dependencies and packages in the requirements file
RUN pip install -r requirements.txt

RUN apk update && apk add git

# copy every content from the local file to the image
COPY . /app

# Create the default data directory so the DB is writable without a volume mount.
# Override the location at runtime with: -e DB_PATH=/your/path/db.sqlite3
# Mount a volume here for persistence:  -v /host/data:/app/data
RUN mkdir -p /app/data

VOLUME ["/app/data"]

# Run under Gunicorn (not `python raceready.py`'s dev server) in production.
# -w 1: Gunicorn's load balancer doesn't support sticky sessions, so this app
#       (in-memory current_checklist_id, Socket.IO state) can't run multiple
#       workers; scale by running several single-worker instances behind a
#       load balancer instead. --threads handles concurrent connections.
# simple-websocket (in requirements.txt) gives this full WebSocket support,
# not just long-polling, without needing eventlet/gevent.
ENTRYPOINT [ "sh", "-c" ]

CMD ["gunicorn --bind 0.0.0.0:${PORT:-5000} --workers 1 --threads 100 wsgi:app"]

