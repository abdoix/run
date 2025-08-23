#!/bin/bash

# Set up sudo permissions for apache user
echo 'apache ALL=(ALL) NOPASSWD: ALL' >> /etc/sudoers

# Ensure the JAR file path is correct
if [ ! -f "/usr/gm/app/api/iresponse_services.jar" ]; then
    echo "Error: iresponse_services.jar not found at /usr/gm/app/api/iresponse_services.jar"
fi

# Start Apache in background
/usr/sbin/httpd

# Set up cron jobs with proper parameters
echo "0 * * * * java -Dfile.encoding=UTF8 -jar /usr/gm/app/api/iresponse_services.jar eyJ1c2VyLWlkIjoxLCJlbmRwb2ludCI6IlNlcnZlcnMiLCJhY3Rpb24iOiJjaGVja1NlcnZlcnNDb25uZWN0aXZpdHkiLCJwYXJhbWV0ZXJzIjpbXX0=" >> /var/spool/cron/root
echo "*/15 * * * * java -Dfile.encoding=UTF8 -jar /usr/gm/app/api/iresponse_services.jar eyJ1c2VyLWlkIjoxLCJlbmRwb2ludCI6IkFmZmlsaWF0ZSIsImFjdGlvbiI6ImdldENvbnZlcnNpb25zIiwicGFyYW1ldGVycyI6eyJhZmZpbGlhdGUtbmV0d29ya3MtaWRzIjpbXSwicGVyaW9kIjoidGhpcy1tb250aCJ9fQ==" >> /var/spool/cron/root
echo "0 */4 * * * java -Dfile.encoding=UTF8 -jar /usr/gm/app/api/iresponse_services.jar eyJ1c2VyLWlkIjoxLCJlbmRwb2ludCI6IlRvb2xzIiwiYWN0aW9uIjoiY29sbGVjdExlYWRlcnMiLCJwYXJhbWV0ZXJzIjp7InBlcmlvZCI6InRvZGF5In19" >> /var/spool/cron/root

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