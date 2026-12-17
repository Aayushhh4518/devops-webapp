#!/usr/bin/env bash
set -euo pipefail

# Ensure running as root
if [[ "${EUID}" -ne 0 ]]; then
    echo "ERROR: Please run this script with sudo or as root." >&2
    exit 1
fi

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_USER="webappsvc"
APP_DIR="/opt/webapp"
ETC_DIR="/etc/webapp"
LOG_DIR="/var/log/webapp"

echo "==> [1/6] Installing required packages..."
apt-get update -y
apt-get install -y python3 python3-venv python3-pip nginx ufw curl dnsutils openssh-server

echo "==> [2/6] Creating service user and directories..."
id "$APP_USER" &>/dev/null || useradd --system --create-home --shell /usr/sbin/nologin "$APP_USER"
mkdir -p "$APP_DIR" "$ETC_DIR" "$LOG_DIR"

echo "==> [3/6] Deploying application files and virtual environment..."
cp -r "$REPO_DIR"/app/* "$APP_DIR/"
if [[ ! -d "$APP_DIR/venv" ]]; then
    python3 -m venv "$APP_DIR/venv"
fi
"$APP_DIR/venv/bin/pip" install -q -r "$APP_DIR/requirements.txt"

if [[ ! -f "$ETC_DIR/webapp.env" ]]; then
    cp "$REPO_DIR/app/.env.example" "$ETC_DIR/webapp.env"
fi

echo "==> [4/6] Setting ownership and permissions..."
chown -R "$APP_USER:$APP_USER" "$APP_DIR" "$LOG_DIR"
chown root:"$APP_USER" "$ETC_DIR/webapp.env"
chmod 750 "$APP_DIR" "$LOG_DIR"
chmod 640 "$ETC_DIR/webapp.env"

echo "==> [5/6] Configuring systemd service and Nginx reverse proxy..."
cp "$REPO_DIR/config/webapp.service" /etc/systemd/system/webapp.service
systemctl daemon-reload
systemctl enable --now webapp

cp "$REPO_DIR/config/nginx-webapp.conf" /etc/nginx/sites-available/webapp
ln -sf /etc/nginx/sites-available/webapp /etc/nginx/sites-enabled/webapp
rm -f /etc/nginx/sites-enabled/default
nginx -t
systemctl restart nginx

echo "==> [6/6] Configuring UFW firewall..."
ufw default deny incoming
ufw default allow outgoing
ufw allow 22/tcp
ufw allow 80/tcp
ufw allow 443/tcp
ufw --force enable

echo "==> Setup complete! Verifying /health endpoint:"
curl -sf http://127.0.0.1/health && echo ""
