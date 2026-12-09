## Architecture Diagram

The following diagram illustrates the EduPulse AWS infrastructure deployed in the Stockholm region (`eu-north-1`).

![EduPulse AWS Infrastructure Architecture](images/edupulse-architecture.png)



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




## Infrastructure Design: Public and Private Subnet Architecture

The EduPulse infrastructure is deployed within an Amazon Virtual Private Cloud (VPC) in the AWS Europe (Stockholm) Region (`eu-north-1`). The network is segmented into public and private subnets to demonstrate network isolation, controlled routing, and security-conscious infrastructure design.

### 1. Public Web Tier (Deployed)

The public subnet (`10.20.1.0/24`) hosts the production web server.

- **EC2 Instance:** `edupulse-prod-web-01`
- **Instance Type:** `t3.micro`
- **Operating System:** Amazon Linux
- **Web Server:** Nginx 1.30.7
- **Static Address:** Elastic IP (`edupulse-prod-web-eip`)
- **Security Group:** `edupulse-prod-web-sg`

The instance runs Nginx and serves the EduPulse web page from `/usr/share/nginx/html/index.html`. HTTP traffic is permitted on TCP port 80, while SSH access on TCP port 22 is restricted to the administrator's IP address.

### 2. Private Application Subnet (Provisioned, Not Yet Deployed)

The private subnet (`10.20.2.0/24`) has been created to provide an isolated network segment for future application services.

Its configuration includes:
- A dedicated private subnet.
- A dedicated private route table (`edupulse-prod-private-rt`).
- A local VPC route for internal network communication.
- No default route to the Internet Gateway.
- No application server or database currently deployed.

This subnet establishes the network foundation for future backend services that should not be directly accessible from the public internet.

### 3. Routing and Network Isolation

The architecture uses separate route tables to control traffic flow:

| Component | Configuration |
|---|---|
| Public Route Table | `0.0.0.0/0` → Internet Gateway |
| Private Route Table | Local VPC route only |
| Internet Gateway | `edupulse-prod-igw` |

This configuration allows the public web server to communicate with the internet while keeping the private subnet without a direct internet route.

### 4. Future Infrastructure Expansion

The architecture is designed to support a multi-tier deployment as the project evolves. Potential improvements include:

- Deploying an application server within the private subnet.
- Introducing Amazon RDS within appropriately configured private subnets.
- Implementing controlled communication between the web and application tiers.
- Introducing a load balancer and multi-Availability Zone deployment for improved availability.
- Implementing monitoring, logging, and automated backup strategies.

**Current Deployment Status:** The public web tier is operational, with Nginx service, port 80 socket, and HTTP `200 OK` responses verified. The private subnet is provisioned as network infrastructure for future expansion; application compute resources have not yet been deployed there.

