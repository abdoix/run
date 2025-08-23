#!/bin/bash

# Start Apache in background
/usr/sbin/httpd

# Try different possible paths for crond and run in foreground
if [ -f /usr/sbin/crond ]; then
    /usr/sbin/crond -n
elif [ -f /usr/bin/crond ]; then
    /usr/bin/crond -n
elif [ -f /sbin/crond ]; then
    /sbin/crond -n
else
    echo "Error: crond not found in standard locations"
    # Keep container running even if crond is not found
    tail -f /dev/null
fi