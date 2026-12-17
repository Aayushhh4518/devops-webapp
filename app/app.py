import os
from datetime import datetime, timezone
from flask import Flask, jsonify

app = Flask(__name__)

APP_NAME = os.getenv("APP_NAME", "DevOps Web App")
APP_ENV = os.getenv("APP_ENV", "production")
APP_PORT = int(os.getenv("APP_PORT", "5000"))

@app.route("/")
def home():
    return jsonify({
        "app": APP_NAME,
        "environment": APP_ENV,
        "message": "Hello! Your DevOps project app is running behind Nginx.",
        "timestamp": datetime.now(timezone.utc).isoformat()
    })

@app.route("/health")
def health():
    return jsonify({
        "status": "healthy",
        "app": APP_NAME,
        "environment": APP_ENV
    }), 200

if __name__ == "__main__":
    app.run(host="127.0.0.1", port=APP_PORT)
