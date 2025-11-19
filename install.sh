#!/bin/bash

echo "[*] Installing Sentry IDS..."

# Create directories if they don't exist
mkdir -p logs
mkdir -p /tmp

# Set permissions
chmod +x sentry.sh
chmod +x modules/*.sh

# Check dependencies
echo "[*] Checking dependencies..."
for cmd in iptables curl tail grep; do
    if ! command -v $cmd &> /dev/null; then
        echo "[X] Error: $cmd is not installed."
        exit 1
    fi
done

echo "[+] Installation Complete."
echo "[+] Run 'sudo ./sentry.sh' to start."
