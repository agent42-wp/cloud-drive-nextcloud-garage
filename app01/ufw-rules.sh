#!/usr/bin/env bash
set -euo pipefail
sudo ufw --force reset
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow in on tailscale0 to any port 22 proto tcp comment "SSH via Tailscale VPN"
sudo ufw --force enable
sudo ufw status verbose
