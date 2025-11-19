#!/bin/bash

# ====================================================
# Project: Sentry IDS
# Description: Modular Intrusion Detection System
# Usage: sudo ./sentry.sh
# ====================================================

# 1. Environment Setup
BASE_DIR=$(dirname "$0")
cd "$BASE_DIR" || exit

# 2. Load Configuration
if [ -f "config/sentry.conf" ]; then
    source config/sentry.conf
else
    echo "Error: config/sentry.conf not found!"
    exit 1
fi

# 3. Load Modules
source modules/firewall.sh
source modules/notifier.sh
source modules/scanner.sh

# 4. Root Check
if [ "$EUID" -ne 0 ]; then
  echo "Error: Sentry requires root privileges to modify firewalls."
  echo "Please run as: sudo ./sentry.sh"
  exit 1
fi

# 5. Banner
clear
echo "========================================"
echo "   SENTRY - INTRUSION DETECTION SYSTEM  "
echo "========================================"
echo "Config Loaded:"
echo " > Monitor: $TARGET_LOG"
echo " > Max Retries: $MAX_RETRIES"
echo "========================================"

# 6. Start the Engine
# Trap Ctrl+C for clean exit
trap "echo 'Stopping Sentry...'; exit" SIGINT

start_scanning
