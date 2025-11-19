#!/bin/bash

send_alert() {
    local ip=$1
    local attempts=$2
    local message="🚨 **Sentry Alert**: Blocked IP \`$ip\` after $attempts failed attempts."

    # 1. Desktop Notification (for local demo)
    # 'command -v' checks if notify-send is installed
    if command -v notify-send >/dev/null; then
        notify-send "SENTRY SECURITY ALERT" "Blocked IP: $ip" -u critical
    fi

    # 2. Discord Webhook (for "Cloud" feel)
    if [ -n "$WEBHOOK_URL" ]; then
        curl -H "Content-Type: application/json" \
             -d "{\"content\": \"$message\"}" \
             "$WEBHOOK_URL" >/dev/null 2>&1
    fi
}
