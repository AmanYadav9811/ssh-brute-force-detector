#!/bin/bash

THRESHOLD=3
echo "[+] Checking for failed SSH login attempts in last 1 hour..."

sudo journalctl -u ssh.service --since "1 hour ago" | grep "Failed password" | awk '{print $(NF-3)}' | sort | uniq -c | sort -nr | while read COUNT IP
do
    if [ "$COUNT" -gt "$THRESHOLD" ]; then
        echo "[ALERT] $IP has $COUNT failed SSH login attempts!"
    fi
done
