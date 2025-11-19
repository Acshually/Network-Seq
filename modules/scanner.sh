#!/bin/bash

start_scanning() {
    echo "[*] Sentry is watching $TARGET_LOG..."
    
    # Check if log file exists, if not, create it to prevent errors
    if [ ! -f "$TARGET_LOG" ]; then
        echo "[!] Log file not found. creating dummy file for testing..."
        sudo touch "$TARGET_LOG"
        sudo chmod 666 "$TARGET_LOG"
    fi
    
    # associative array to store failed attempts
    declare -A failed_counts

    # tail -Fn0 follows the file from the current moment
    tail -Fn0 "$TARGET_LOG" | while read line; do
        
        # Look for "Failed password"
        if echo "$line" | grep -q "Failed password"; then
            
            # Extract IP
            ip=$(echo "$line" | grep -oE "\b([0-9]{1,3}\.){3}[0-9]{1,3}\b")

            # Check whitelist
            if [[ "$WHITELIST" == *"$ip"* ]]; then
                continue
            fi

            # Logic to count attempts (using a temp file for persistence in loop)
            echo "$ip" >> /tmp/sentry_suspects.txt
            count=$(grep -c "$ip" /tmp/sentry_suspects.txt)

            echo "[!] Suspicious activity from $ip (Attempt $count/$MAX_RETRIES)"

            if [ "$count" -ge "$MAX_RETRIES" ]; then
                # Call the block function from firewall.sh
                if type block_ip &>/dev/null; then
                    block_ip "$ip"
                else
                    echo "[Error] block_ip function not found!"
                fi

                # Call the alert function from notifier.sh
                if type send_alert &>/dev/null; then
                    send_alert "$ip" "$count"
                fi
                
                # Reset counter
                sed -i "/$ip/d" /tmp/sentry_suspects.txt
            fi
        fi
    done
}
