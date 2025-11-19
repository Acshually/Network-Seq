#!/bin/bash

block_ip() {
    local ip=$1
    
    # Check if already blocked to prevent duplicate rules
    if sudo iptables -C INPUT -s "$ip" -j DROP 2>/dev/null; then
        return
    fi

    echo "[+] Blocking IP: $ip"
    # Add rule to drop all packets from this IP
    sudo iptables -A INPUT -s "$ip" -j DROP
    
    echo "$(date) - BLOCKED - $ip" >> ./logs/sentry.log
}
