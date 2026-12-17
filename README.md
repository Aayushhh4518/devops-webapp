# DevOps Web App Deployment

[![Release](https://img.shields.io/badge/release-v1.0-blue.svg)](https://github.com/Aayushhh4518/devops-webapp/releases/tag/v1.0)
[![Platform](https://img.shields.io/badge/platform-Ubuntu%2024.04%20LTS-orange.svg)](#)
[![Course](https://img.shields.io/badge/STDE202-DevOps%201-green.svg)](#)

End-to-end, automated, and hardened deployment of a Python Flask web application behind an Nginx reverse proxy on Ubuntu 24.04 LTS. Built for the **DevOps 1 (STDE202) End-Term Project** at Vijaybhoomi School of Science and Technology so any teammate can review, audit, and reproduce the full server setup on a fresh VM.

---

## 1. Purpose & Key Features

This repository delivers a production-style deployment pipeline that addresses five core DevOps pillars:

- **Server Preparation & Least Privilege:** Dedicated system service user (`webappsvc`, no login shell) with strict directory isolation (`/opt/webapp`, `/etc/webapp`, `/var/log/webapp`) and hardened permissions (`750` / `640`).
- **Managed Deployment:** Flask application served by **Gunicorn** under `systemd` (`webapp.service`) with automatic restarts and externalized configuration via environment variables (`/etc/webapp/webapp.env`).
- **Reverse Proxy & Networking:** **Nginx** listens on port `80` and proxies traffic to Gunicorn bound strictly to localhost (`127.0.0.1:5000`).
- **Security Hardening:** SSH key-only authentication (`PasswordAuthentication no`, `PermitRootLogin no`) and a **UFW** firewall allowing only ports `22` (SSH), `80` (HTTP), and `443` (HTTPS).
- **Monitoring & Automation:** Timestamped health-check script (`scripts/health_check.sh`) with configurable alert thresholds and an idempotent provisioning script (`scripts/setup.sh`) for fresh VMs.

---

## 2. System Architecture

```text
  Client (Browser / curl)
            │
            ▼  HTTP :80
  ┌─────────────────────────────────────────────┐
  │            Ubuntu 24.04 LTS Server          │
  │                                             │
  │  ┌───────────────────────────────────────┐  │
  │  │  UFW Firewall (allow: 22, 80, 443)    │  │
  │  └──────────────────┬────────────────────┘  │
  │                     ▼                       │
  │  ┌───────────────────────────────────────┐  │
  │  │  Nginx Reverse Proxy (:80)            │  │
  │  └──────────────────┬────────────────────┘  │
  │                     ▼  proxy_pass           │
  │                     │  127.0.0.1:5000       │
  │  ┌───────────────────────────────────────┐  │
  │  │  Gunicorn WSGI Server (2 workers)     │  │
  │  │  systemd: webapp.service              │  │
  │  │  User: webappsvc (nologin)            │  │
  │  └──────────────────┬────────────────────┘  │
  │                     ▼                       │
  │  ┌───────────────────────────────────────┐  │
  │  │  Flask App (/, /health)               │  │
  │  │  Env: /etc/webapp/webapp.env          │  │
  │  └───────────────────────────────────────┘  │
  └─────────────────────────────────────────────┘
```

---

## 3. Quick Start (Reproduce on a Fresh VM)

1. **Clone the repository:**
   ```bash
   git clone [https://github.com/Aayushhh4518/devops-webapp.git](https://github.com/Aayushhh4518/devops-webapp.git)
   cd devops-webapp
   ```

2. **Run the automated provisioning script:**
   ```bash
   sudo bash scripts/setup.sh
   ```
   This script installs packages, creates the `webappsvc` user and directories, builds the Python virtual environment, configures permissions, enables `webapp.service`, configures Nginx, and enables UFW.

3. **Verify the deployment:**
   ```bash
   curl -i http://localhost/
   curl -i http://localhost/health
   ```
   Expected response from `/health`:
   ```json
   {
     "app": "DevOpsWebApp",
     "environment": "production",
     "status": "healthy"
   }
   ```

---

## 4. Security & Network Hardening

| Control | Configuration |
| :--- | :--- |
| **SSH Hardening** | Drop-in config at `/etc/ssh/sshd_config.d/99-hardening.conf` enforces `PubkeyAuthentication yes`, `PasswordAuthentication no`, and `PermitRootLogin no`. |
| **Firewall (UFW)** | Default policy denies all incoming traffic and allows outgoing traffic; only `22/tcp`, `80/tcp`, and `443/tcp` are permitted. |
| **Service Isolation** | App runs as `webappsvc` (`/usr/sbin/nologin`); secrets/env vars live in `/etc/webapp/webapp.env` (`root:webappsvc`, mode `640`). |
| **Internal Binding** | Gunicorn binds to `127.0.0.1:5000` only, preventing direct external access bypassing Nginx. |

**Verification commands:**
```bash
sudo ufw status verbose
ss -tulpn | grep -E ':(22|80|5000)\b'
ping -c 4 localhost
dig +short localhost
```

---

## 5. Monitoring & Health Checks

Run the monitoring script manually (or schedule it via `cron`):

```bash
sudo bash scripts/health_check.sh
```

It checks **disk**, **memory**, **CPU**, and the **`/health` HTTP endpoint**, logs results with timestamps to `/var/log/webapp/health_check.log`, and emits `[WARN]` alerts if any metric exceeds its threshold (currently `75%` for disk, `80%` for memory and CPU).

---

## 6. Repository Structure

```text
devops-webapp/
├── app/
│   ├── app.py                # Flask web app exposing / and /health
│   ├── requirements.txt      # Pinned Python dependencies (Flask, Gunicorn)
│   └── .env.example          # Environment variable template (no real secrets)
├── config/
│   ├── nginx-webapp.conf     # Nginx reverse proxy site configuration
│   └── webapp.service        # systemd unit file for Gunicorn
├── scripts/
│   ├── setup.sh              # Idempotent server provisioning script
│   └── health_check.sh       # System & app monitoring script
├── docs/
│   ├── troubleshooting.md    # 502 Bad Gateway break-and-fix write-up
│   └── merge-conflict.md     # Git merge conflict & resolution record
├── .gitignore
└── README.md
```

---

## 7. Git Workflow & Documentation

- **Branches & Pull Requests:** `scripts/health_check.sh` and `scripts/setup.sh` were developed on separate feature branches (`feat/health-check`, `feat/setup-script`) and merged into `main` via Pull Requests.
- **Conflict Resolution:** A merge conflict on `DISK_THRESHOLD` in `scripts/health_check.sh` was intentionally triggered, resolved, and documented in [`docs/merge-conflict.md`](docs/merge-conflict.md).
- **Troubleshooting:** Deliberate downtime (`502 Bad Gateway`) diagnosis and recovery steps are documented in [`docs/troubleshooting.md`](docs/troubleshooting.md).
- **Release Tag:** Stable milestone tagged as **`v1.0`**.

---

## Author
**Aayush Sandip Patil** — B.Tech Artificial Intelligence (3rd Year), Vijaybhoomi University  
Enrollment No: `2024SEPVUGP0011`
