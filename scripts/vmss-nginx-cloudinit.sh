#!/bin/bash
# VM Scale Set (vmss-homelab-web01) Custom Data / cloud-init Script
# Ticket #27: Auto-install nginx and display backend instance hostname

apt-get update -y && apt-get install -y nginx
echo "<h1>Live from Auto-Scaled Server: $(hostname)</h1>" > /var/www/html/index.html
