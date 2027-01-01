#!/bin/bash
# EC2 user data: install NGINX and serve a simple project page.
# Paste this into EC2 Launch > Advanced details > User data.
set -euxo pipefail

dnf update -y
dnf install -y nginx

cat > /usr/share/nginx/html/index.html <<'HTML'
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>Pachaiyappan M — AWS Two-Tier Project</title>
  <style>
    body { font-family: Arial, sans-serif; background: #0a192f; color: #e6f1ff;
           display: flex; align-items: center; justify-content: center; height: 100vh; margin: 0; }
    .card { text-align: center; padding: 2rem 3rem; border: 1px solid #233554; border-radius: 12px; }
    h1 { color: #ff9900; margin-bottom: 0.5rem; }
    p { color: #a8b2d1; }
  </style>
</head>
<body>
  <div class="card">
    <h1>It works — served by NGINX on EC2</h1>
    <p>Custom VPC · Public web tier · Private RDS MySQL · CloudWatch alarm</p>
    <p>Built by Pachaiyappan M · ap-south-1 (Mumbai)</p>
  </div>
</body>
</html>
HTML

systemctl enable nginx
systemctl start nginx
