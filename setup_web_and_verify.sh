#!/usr/bin/env bash
set -euo pipefail

sudo dnf update -y
sudo dnf install -y nginx curl
sudo systemctl enable --now nginx

TOKEN=$(curl -s -X PUT "http://169.254.169.254/latest/api/token" -H "X-aws-ec2-metadata-token-ttl-seconds: 21600" || true)
REGION=$(curl -s -H "X-aws-ec2-metadata-token: ${TOKEN:-}" "http://169.254.169.254/latest/meta-data/placement/region" || echo "eu-north-1")

cat << HTML | sudo tee /usr/share/nginx/html/index.html > /dev/null
<h1>EduPulse Production Web Tier - Online</h1>
<p>Host: $(hostname) | Region: ${REGION}</p>
HTML

{
  echo "Timestamp: $(date -u '+%Y-%m-%d %H:%M:%S UTC')"
  echo "Hostname: $(hostname)"
  echo "Region: ${REGION}"
  echo "--- Nginx Status ---"
  systemctl is-active nginx
  echo "--- Listening Sockets ---"
  ss -tulnp
  echo "--- Local HTTP Check ---"
  curl -i -s http://localhost | head -n 10
  echo "--- Disk & Uptime ---"
  uptime
  df -h /
} | tee ~/edupulse-verification.log
