#!/bin/bash
yum -y update
yum -y install httpd
myip=`curl http://169.254.169.254/latest/meta-data/local-ipv4`
echo "<h1>${project_name} — ${env} environment</h1><p>Private IP: $myip</p><p>Provisioned by Terraform.</p>" > /var/www/html/index.html
sudo systemctl start httpd
sudo systemctl enable httpd
