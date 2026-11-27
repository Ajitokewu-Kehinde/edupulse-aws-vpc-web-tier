# EduPulse Production Web Tier on AWS (`eu-north-1`)

Production-patterned single-tier web infrastructure deployed in **AWS Europe (Stockholm) — `eu-north-1`** with isolated public/private subnetting, explicit route tables, static Elastic IP addressing, and automated Linux Nginx verification.

## Architecture Components
- **VPC:** `edupulse-prod-vpc` (`10.20.0.0/16`)
- **Subnets:**
  - `edupulse-prod-public-web-1a` (`10.20.1.0/24`) — public web tier
  - `edupulse-prod-private-app-1a` (`10.20.2.0/24`) — isolated private application tier
- **Routing & Gateway:**
  - Internet Gateway: `edupulse-prod-igw`
  - Public Route Table: `edupulse-prod-public-rt` (`0.0.0.0/0` -> `edupulse-prod-igw`)
  - Private Route Table: `edupulse-prod-private-rt` (`local` route only)
- **Security:** `edupulse-prod-web-sg` (TCP `80` from `0.0.0.0/0`, TCP `22` restricted to admin IP)
- **Compute & Static IP:** `edupulse-prod-web-01` (`t3.micro`, Amazon Linux) attached to `edupulse-prod-web-eip`
- **Web Server:** Nginx `1.30.7` serving `/usr/share/nginx/html/index.html`

## Files
- `setup_web_and_verify.sh` — Provisions Nginx on Amazon Linux, queries IMDSv2 metadata, and writes system verification logs.
- `edupulse-verification.log` — Live service, socket, and HTTP `200 OK` verification snapshot from the EC2 instance.
