#!/bin/bash
set -euo pipefail

echo "===== SYSTEM INFORMATION ====="

echo "Hostname: $(hostname)"
echo "Date and Time: $(date)"
echo "Kernel: $(uname -r)"
echo "Uptime: $(uptime -p)"
echo "Current User: $(whoami)"
echo ""
echo "===== MEMORY USAGE ====="
free -h

echo ""
echo "===== DISK USAGE ====="
df -h /
