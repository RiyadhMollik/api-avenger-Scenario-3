#!/bin/bash

PROMETHEUS_URL="http://localhost:9090"
LOG_FILE="alert_logs.txt"
CHECK_INTERVAL=10

echo "Alert Dispatcher Started at $(date)" >> "$LOG_FILE"
echo "Monitoring Prometheus at $PROMETHEUS_URL" >> "$LOG_FILE"
echo "----------------------------------------" >> "$LOG_FILE"

while true; do
    RESPONSE=$(curl -s "${PROMETHEUS_URL}/api/v1/alerts")
    
    if [ $? -eq 0 ]; then
        FIRING_ALERTS=$(echo "$RESPONSE" | jq -r '.data.alerts[] | select(.state=="firing")')
        
        if [ ! -z "$FIRING_ALERTS" ]; then
            TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
            echo "[$TIMESTAMP] ALERT DETECTED" >> "$LOG_FILE"
            
            echo "$RESPONSE" | jq -r '.data.alerts[] | select(.state=="firing") | 
                "Alert: " + .labels.alertname + 
                "\nSeverity: " + .labels.severity + 
                "\nInstance: " + .labels.instance + 
                "\nDescription: " + .annotations.description + 
                "\nState: " + .state + 
                "\n---"' >> "$LOG_FILE"
            
            echo "" >> "$LOG_FILE"
        fi
        
        PENDING_ALERTS=$(echo "$RESPONSE" | jq -r '.data.alerts[] | select(.state=="pending")')
        
        if [ ! -z "$PENDING_ALERTS" ]; then
            TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
            echo "[$TIMESTAMP] PENDING ALERT" >> "$LOG_FILE"
            
            echo "$RESPONSE" | jq -r '.data.alerts[] | select(.state=="pending") | 
                "Alert: " + .labels.alertname + 
                "\nSeverity: " + .labels.severity + 
                "\nInstance: " + .labels.instance + 
                "\nState: " + .state + 
                "\n---"' >> "$LOG_FILE"
            
            echo "" >> "$LOG_FILE"
        fi
    else
        TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')
        echo "[$TIMESTAMP] ERROR: Failed to connect to Prometheus API" >> "$LOG_FILE"
    fi
    
    sleep $CHECK_INTERVAL
done
