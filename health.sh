#!/bin/bash

# ===============================
#  System Health Check Script
# ===============================

EMAIL="wael.alqwasmi@yahoo.com"
ISSUES=()

# -------------------------------
# Function: Check CPU Load
# -------------------------------
check_cpu() {
    load=$(uptime | awk -F'load average:' '{print $2}' | cut -d',' -f1)
    load_int=${load%.*}

    if [ "$load_int" -gt 5 ]; then
        ISSUES+=("High CPU Load: $load")
    fi
}

# -------------------------------
# Function: Check Memory
# -------------------------------
check_memory() {
    free_mem=$(free -m | awk '/Mem:/ {print $4}')

    if [ "$free_mem" -lt 300 ]; then
        ISSUES+=("Low Available Memory: ${free_mem}MB")
    fi
}

# -------------------------------
# Function: Check Disk
# -------------------------------
check_disk() {
    usage=$(df / | awk 'NR==2 {print $5}' | sed 's/%//')

    if [ "$usage" -gt 85 ]; then
        ISSUES+=("Disk Usage Critical: $usage%")
    fi
}

# -------------------------------
# Function: Check PHP-FPM
# -------------------------------
check_phpfpm() {
    if ! systemctl is-active --quiet php8.2-fpm; then
        ISSUES+=("PHP-FPM is NOT running")
    fi
}

# -------------------------------
# Function: Check MySQL
# -------------------------------
check_mysql() {
    if ! systemctl is-active --quiet mysql; then
        ISSUES+=("MySQL is NOT running")
    fi
}

# -------------------------------
# Email Alert Function
# -------------------------------
send_email() {
    SUBJECT="Server Health Alert"
    BODY=$(printf "%s\n" "${ISSUES[@]}")

    echo "$BODY" | mail -s "$SUBJECT" "$EMAIL"
}

# -------------------------------
# Main Script
# -------------------------------

# List of function names to loop through
CHECKS=(
    check_cpu
    check_memory
    check_disk
    check_phpfpm
    check_mysql
)

echo "Running health checks..."

# Loop through each check and execute it
for check in "${CHECKS[@]}"; do
    $check
done

# If we have issues → send email
if [ ${#ISSUES[@]} -gt 0 ]; then
    echo "Issues found. Sending email alert..."
    send_email
else
    echo "All systems healthy."
fi
