#!/bin/sh

# Set the path where Nginx looks for the website
TARGET="/usr/share/nginx/html/index.html"

while true; do
    HOUR=$(date +%H)
    # Using 24-hour format logic
    if [ "$HOUR" -ge 10 ] && [ "$HOUR" -lt 12 ]; then
        echo "10-12 | Hello from Deepak" > "$TARGET"
    elif [ "$HOUR" -ge 16 ] && [ "$HOUR" -lt 18 ]; then
        echo "4-6 | Hello from Piyush" > "$TARGET"
    else
        echo "Site Offline | It is currently hour $HOUR" > "$TARGET"
    fi
    sleep 5
done
