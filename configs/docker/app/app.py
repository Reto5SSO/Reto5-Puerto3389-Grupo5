import os
import time
import psycopg2
from flask import Flask, jsonify

app = Flask(__name__)

def get_connection():
    return psycopg2.connect(
        host=os.getenv("DB_HOST", "db"),
        database=os.getenv("POSTGRES_DB", "appdb"),
        user=os.getenv("APP_DB_USER", "appuser"),
        password=os.getenv("APP_DB_PASSWORD"),
        connect_timeout=3
    )

@app.route("/")
def home():
    for attempt in range(10):
        try:
            with get_connection() as conn:
                with conn.cursor() as cur:
                    cur.execute("SELECT version();")
                    version = cur.fetchone()[0]
            return jsonify({
                "status": "online",
                "application": "Reto 5 - Flask",
                "database": "connected",
                "postgresql_version": version
            })
        except psycopg2.OperationalError:
            time.sleep(2)
    return jsonify({"status": "error", "database": "unavailable"}), 503

@app.route("/health")
def health():
    return jsonify({"status": "healthy"})
