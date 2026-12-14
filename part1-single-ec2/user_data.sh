
#!/bin/bash
set -eux

apt-get update -y
apt-get install -y python3 python3-venv python3-pip nodejs npm

# Flask backend
mkdir -p /opt/flask-app
cd /opt/flask-app

python3 -m venv venv
/opt/flask-app/venv/bin/pip install flask gunicorn

cat > app.py <<'PY'
from flask import Flask, jsonify

app = Flask(__name__)

@app.route("/")
def home():
    return jsonify({
        "application": "Flask Backend",
        "status": "Running"
    })

@app.route("/health")
def health():
    return jsonify({"status": "healthy"})

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
PY

cat > /etc/systemd/system/flask.service <<'SERVICE'
[Unit]
Description=Flask Backend
After=network.target

[Service]
WorkingDirectory=/opt/flask-app
ExecStart=/opt/flask-app/venv/bin/gunicorn --bind 0.0.0.0:5000 app:app
Restart=always

[Install]
WantedBy=multi-user.target
SERVICE

# Express frontend
mkdir -p /opt/express-app
cd /opt/express-app

npm init -y
npm install express

cat > server.js <<'JS'
const express = require('express');
const app = express();

app.get('/', (req, res) => {
    res.json({
        application: 'Express Frontend',
        status: 'Running'
    });
});

app.get('/health', (req, res) => {
    res.json({ status: 'healthy' });
});

app.listen(3000, '0.0.0.0', () => {
    console.log('Express running on port 3000');
});
JS

cat > /etc/systemd/system/express.service <<'SERVICE'
[Unit]
Description=Express Frontend
After=network.target

[Service]
WorkingDirectory=/opt/express-app
ExecStart=/usr/bin/node /opt/express-app/server.js
Restart=always

[Install]
WantedBy=multi-user.target
SERVICE

systemctl daemon-reload
systemctl enable flask express
systemctl restart flask express
