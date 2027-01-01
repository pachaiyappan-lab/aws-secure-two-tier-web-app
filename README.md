# Secure Two-Tier Web App on AWS

> Status: **Built and verified on 1 January 2027** (ap-south-1, Mumbai). Resources were created for learning and evidence capture, then torn down to avoid ongoing cost.

A manually built two-tier architecture on AWS to learn the networking and security fundamentals behind cloud support work: a public web tier and a private database tier that the internet cannot reach.

## Architecture

![Architecture](docs/architecture.png)

- **VPC** `project1-vpc`, `10.0.0.0/16`, DNS hostnames enabled
- **Public subnet** `public-1a` (ap-south-1a, `10.0.1.0/24`) with route `0.0.0.0/0` to an Internet Gateway
- **Private subnets** for the RDS subnet group across two AZs: `private-2a` (ap-south-1a, `10.0.4.0/24`) and `private-1a` (ap-south-1b, `10.0.3.0/24`)
- **Web tier:** EC2 `project1-web` (t3.micro, Amazon Linux 2023) running NGINX, installed via user data (`scripts/user-data.sh`)
- **Database tier:** RDS MySQL 8.4 `project1-db` (db.t4g.micro, Single-AZ), public access disabled
- **Security group chaining:** `SG-db` accepts MySQL (3306) only from `SG-web` — not from any IP range
- **SSH** restricted to my IP `/32`; HTTP (80) open for the web page
- **Monitoring:** CloudWatch alarm `project1-high-cpu` (CPUUtilization > 70%, 5-minute average) → SNS topic `project1-alerts` → email
- **Deliberately excluded:** NAT Gateway and load balancer (cost; load balancing comes in a later project)

## What I verified

- [x] Web page served over HTTP from EC2 (`docs/evidence-website-live.png`)
- [x] SSH login with key pair; NGINX active/enabled, port 80 listening, `curl localhost` returned the page (`docs/evidence-ssh-nginx.png`)
- [x] MySQL connection from EC2 to private RDS; created `notes` table, inserted a row, and selected it back (`docs/evidence-rds-query.png`)
- [x] Negative test: direct connection to RDS port 3306 from my laptop failed — `TcpTestSucceeded: False` (`docs/evidence-negative-test.png`)
- [x] CloudWatch CPU alarm created with SNS email action (`docs/evidence-cloudwatch-alarm.png`)
- [x] Break/fix drill: stopped NGINX, diagnosed with `systemctl status`, `ss -tlnp`, and `curl`, then restored service (`docs/evidence-break-diagnosis.png`, `docs/evidence-fix-restored.png`, `docs/troubleshooting-log.md`)
- [ ] Full teardown completed and billing checked

## What I learned

- A subnet is only "public" because its route table sends `0.0.0.0/0` to an Internet Gateway. The private subnets have no such route, so the database cannot be reached from the internet even though its endpoint name resolves.
- Security group chaining is stronger than IP allow-listing for tier-to-tier traffic: the database trusts the web tier's security group, so it stays correct even if the instance IP changes.
- RDS needs a DB subnet group spanning at least two Availability Zones, even for a Single-AZ instance. My first two private subnets were accidentally both in ap-south-1b, so I had to create another private subnet in ap-south-1a before RDS would proceed.
- Diagnosing a dead web service starts on the instance: `systemctl status` showed NGINX `inactive (dead)`, `ss -tlnp` showed nothing listening on port 80, and `curl localhost` returned nothing. Starting the service restored all three.
- Cost control is part of the build: a $5 billing budget with 80%/100% email alerts was set before creating anything, instance sizes were kept at the smallest class, and there is no NAT Gateway or load balancer.

## Cost control

$5/month budget alert first, smallest instance classes (t3.micro + db.t4g.micro), Single-AZ database, automated backups off for this learning build, no NAT/ALB, and teardown after evidence capture.

## Next step

Rebuild this exact architecture with Terraform (Project 2), then add an Application Load Balancer and Auto Scaling.
