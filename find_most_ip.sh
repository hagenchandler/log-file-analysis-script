#!/bin/bash

# Log Analysis Script
# Usage: ./log_analysis.sh [logfile]
# If no logfile is provided, it will read from stdin

LOGFILE=${1:-/dev/stdin}

echo "== LOG FILE ANALYSIS =="
echo "Analyzing: ${LOGFILE}"
echo "=========================="
echo

# Check if file exists (unless reading from stdin)
if [[ "$LOGFILE" != "/dev/stdin" && ! -f "$LOGFILE" ]]; then
  echo "Error: Log file '$LOGFILE' not found!"
  exit 1
fi

echo "TOP 5 IP ADDRESSES:"
echo "-------------------"
# Extract IP addresses (first field) and count occurrences
awk '{print $1}' "$LOGFILE" | grep -E '^[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}$' | sort | uniq -c | sort -nr | head -5 | awk '{printf "%-15s %s requests\n", $2, $1}'
echo

echo "TOP 5 REQUESTED PATHS:"
echo "----------------------"
# Extract the path from the request field (between quotes, second part after splitting by space)
awk '{
    # Find the request field (between quotes)
    match($0, /"[^"]*"/)
    if (RSTART > 0) {
        request = substr($0, RSTART+1, RLENGTH-2)
        # Split by space and get the second field (the path)
        split(request, parts, " ")
        if (length(parts) >= 2) {
            print parts[2]
        }
    }
}' "$LOGFILE" | sort | uniq -c | sort -nr | head -5 | awk '{printf "%-50s %s requests\n", $2, $1}'
echo

echo "TOP 5 RESPONSE CODES:"
echo "---------------------"
# Extract response codes (typically the field after the request size)
# In common log format: IP - - [timestamp] "request" response_code size
awk '{
    # Look for the response code after the quoted request
    match($0, /"[^"]*" [0-9]{3}/)
    if (RSTART > 0) {
        response_line = substr($0, RSTART, RLENGTH)
        # Extract just the response code
        match(response_line, /[0-9]{3}$/)
        if (RSTART > 0) {
            print substr(response_line, RSTART, RLENGTH)
        }
    }
}' "$LOGFILE" | sort | uniq -c | sort -nr | head -5 | awk '{printf "%-3s %s occurrences\n", $2, $1}'
echo

echo "== ANALYSIS COMPLETE =="
