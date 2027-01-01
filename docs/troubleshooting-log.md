# Troubleshooting Log — Project 1

Real issues hit while building, and how each was diagnosed and fixed.

## 1. VPC CIDR too small
- **Symptom:** First VPC was created with `10.0.0.0/24` and DNS hostnames disabled.
- **Diagnosis:** A /24 has only 256 addresses total, so the planned /24 subnets could not fit inside it.
- **Fix:** Deleted and recreated the VPC as `10.0.0.0/16` with DNS hostnames enabled.

## 2. Private subnets in the same Availability Zone
- **Symptom:** RDS would not use my private subnets for the DB subnet group.
- **Diagnosis:** Checking the subnet group form showed both `private-1a` (10.0.3.0/24) and `private-1b` (10.0.0.0/24) were actually in ap-south-1b. RDS requires subnets in at least two AZs.
- **Fix:** Created `private-2a` in ap-south-1a (10.0.4.0/24) and built the DB subnet group from `private-2a` + `private-1a`.

## 3. Security group with duplicate rule and no outbound rules
- **Symptom:** `SG-web` initially had HTTP 80 twice, no SSH rule, and zero outbound rules.
- **Diagnosis:** With no outbound rules, the instance could not reach the internet to install NGINX or connect to RDS.
- **Fix:** Removed the duplicate, added SSH from my IP only, and added outbound All traffic.

## 4. SSH session dropped mid-drill
- **Symptom:** `client_loop: send disconnect: Connection reset`; my next command ran in local PowerShell instead of on EC2.
- **Diagnosis:** The prompt had changed from `[ec2-user@...]$` back to `PS C:\Users\...`, proving I was local again.
- **Fix:** Re-connected with `ssh -i project1-key.pem ec2-user@<public-ip>` and confirmed the EC2 prompt before running commands.

## 5. Break/fix drill — NGINX stopped
- **Action:** `sudo systemctl stop nginx` to simulate a web outage.
- **Diagnosis:** `systemctl status nginx` → `Active: inactive (dead)`; `ss -tlnp | grep 80` → nothing listening; `curl -s localhost` → no response.
- **Fix:** `sudo systemctl start nginx`, then verified `Active: active (running)` and `curl localhost` returned the project page again.
