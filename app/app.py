
from flask import Flask, jsonify
import os

app = Flask(__name__)

VERSION = os.getenv("APP_VERSION", "v1")

@app.route("/")
def home():
    return f"""
    <html>
    <head>
        <title>Zero Downtime Deployment</title>
        <style>
            body {{
                background: #101827;
                color: white;
                text-align: center;
                font-family: Arial;
                padding-top: 100px;
            }}
            h1 {{ color: #38bdf8; }}
        </style>
    </head>
    <body>
        <h1>Zero-Downtime Deployment Pipeline</h1>
        <h2>AWS + Docker + GitHub Actions</h2>
        <h3>Application Version: {VERSION}</h3>
        <p>Deployment Status: Running Successfully</p>
    </body>
    </html>
    """

@app.route("/health")
def health():
    return jsonify(status="healthy", version=VERSION), 200

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
