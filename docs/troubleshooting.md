# Troubleshooting Exercise: 502 Bad Gateway

## 1. Deliberate Fault Introduced
Stopped the Gunicorn backend service to simulate an application crash:
`sudo systemctl stop webapp`

## 2. Symptom
Requesting `http://localhost/health` returned **HTTP 502 Bad Gateway** from Nginx.

## 3. Diagnosis Steps
1. Checked service state: `sudo systemctl status webapp` showed `inactive (dead)`.
2. Checked listening sockets: `ss -tulpn | grep 5000` confirmed nothing was listening on port 5000.
3. Checked Nginx error logs: `sudo tail -n 5 /var/log/nginx/error.log` showed `connect() failed (111: Connection refused) while connecting to upstream`.

## 4. Resolution & Verification
Restarted the backend service with `sudo systemctl start webapp`.
Re-running `curl -i http://localhost/health` returned `HTTP/1.1 200 OK` with `{"status": "healthy"}`.
