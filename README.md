# DevOps Web App Deployment (STDE202)

## Purpose
Automated, secure deployment of a Python Flask web application behind an Nginx reverse proxy on Ubuntu 24.04 LTS, complete with system hardening, monitoring, and reproducible provisioning.

## Architecture
Client Browser / curl -> UFW Firewall (22, 80, 443) -> Nginx (:80) -> Gunicorn (systemd: webapp.service, user: webappsvc, 127.0.0.1:5000) -> Flask App (/, /health) + /etc/webapp/webapp.env

## Quick Setup (Fresh VM)
1. Clone this repository:
   git clone [https://github.com/Aayushhh4518/devops-webapp.git](https://github.com/Aayushhh4518/devops-webapp.git)
   cd devops-webapp
2. Run the automated provisioning script:
   sudo bash scripts/setup.sh
3. Verify the application:
   curl -i http://localhost/health

## Monitoring
Run the health check script to inspect disk, memory, CPU, and /health status:
sudo bash scripts/health_check.sh

Logs with timestamps and threshold warnings are written to /var/log/webapp/health_check.log.

## Repository Structure
- `app/` — Flask application (`app.py`), `requirements.txt`, and `.env.example`
- `config/` — `webapp.service` (systemd unit) and `nginx-webapp.conf`
- `scripts/` — `setup.sh` (provisioning) and `health_check.sh` (monitoring)
- `docs/` — `troubleshooting.md` and `merge-conflict.md`
