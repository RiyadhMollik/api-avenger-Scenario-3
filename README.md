# Observability & Monitoring Stack

A complete lightweight observability setup with Prometheus, Node Exporter, and Grafana for monitoring containerized applications.

## Architecture

- **Demo App**: Node.js application exposing `/metrics` endpoint
- **Prometheus**: Metrics collection and alerting
- **Node Exporter**: System metrics collection
- **Grafana**: Visualization dashboard

## Prerequisites

- Docker
- Docker Compose
- Git
- Bash (for alert dispatcher script)
- jq (for JSON parsing in bash script)

## Quick Start

### 1. Start All Services

```powershell
docker-compose up -d
```

Wait 30-60 seconds for all services to initialize.

### 2. Verify Services are Running

```powershell
docker-compose ps
```

All services should show status as "Up".

### 3. Access Services

- **Demo App**: http://localhost:8080
- **Prometheus**: http://localhost:9090
- **Node Exporter**: http://localhost:9100
- **Grafana**: http://localhost:3000

### 4. Grafana Login

1. Open browser and navigate to http://localhost:3000
2. Login credentials:
   - Username: `admin`
   - Password: `admin`
3. Skip password change prompt (or set new password)
4. Dashboard is automatically loaded and visible in the UI

The "Observability Dashboard" is automatically provisioned and available immediately.

## Endpoints

### Demo App Endpoints

- `GET /` - Health check
- `GET /metrics` - Prometheus metrics
- `GET /health` - Health status
- `GET /stress` - Simulate high CPU usage (triggers alert)

## Alerts Configuration

The system monitors:

1. **High CPU Usage**: Triggers when CPU > 70% for 1 minute
2. **App Unhealthy**: Triggers when app is down for 30 seconds
3. **High Memory Usage**: Triggers when memory > 80% for 2 minutes
4. **Slow Response Time**: Triggers when p95 latency > 2 seconds for 1 minute

## Testing Alerts

### Trigger CPU Alert

```powershell
curl http://localhost:8080/stress
```

Wait 1-2 minutes for the alert to fire (alert requires condition to persist for 1 minute).

### Stop App (Trigger Unhealthy Alert)

```powershell
docker stop demo-app
```

Wait 30 seconds for the alert to fire.

### Restart App

```powershell
docker start demo-app
```

### View Alerts in Prometheus

1. Go to http://localhost:9090/alerts
2. Check alert status (Inactive, Pending, or Firing)
3. Alerts turn red when firing

## Alert Dispatcher

### Prerequisites for Windows

Install Git Bash or WSL (Windows Subsystem for Linux) to run the bash script.

**Option 1: Using Git Bash**
1. Download Git for Windows from https://git-scm.com/download/win
2. During installation, select "Git Bash Here" option
3. Git Bash includes `curl` and you'll need to install `jq`

**Option 2: Using WSL**
1. Install WSL: `wsl --install` in PowerShell (Admin)
2. Install Ubuntu from Microsoft Store
3. Install jq: `sudo apt-get update && sudo apt-get install jq`

### Running the Alert Dispatcher

**Using Git Bash:**

```bash
cd "e:\api avenger scn 2"
bash alert_dispatcher.sh
```

**Using WSL:**

```bash
cd /mnt/e/api\ avenger\ scn\ 2/
bash alert_dispatcher.sh
```

**Using Docker (No Installation Required):**

```powershell
docker run --rm -it --network host -v "${PWD}:/workspace" -w /workspace alpine/curl sh -c "apk add --no-cache bash jq && bash alert_dispatcher.sh"
```

### What the Script Does

- Polls Prometheus API every 10 seconds
- Logs firing and pending alerts to `alert_logs.txt`
- Includes alert details: name, severity, instance, description
- Runs continuously until stopped with `Ctrl+C`

### Viewing Alert Logs

```powershell
Get-Content alert_logs.txt -Wait
```

Or open `alert_logs.txt` in any text editor.

## Monitoring Metrics

The dashboard displays:

- **CPU Usage Gauge**: Real-time CPU percentage
- **Memory Usage Gauge**: Real-time memory percentage
- **HTTP Request Rate**: Requests per second by endpoint
- **Response Time**: p50 and p95 latency
- **App Health Status**: UP/DOWN indicator
- **HTTP Status Codes**: Distribution pie chart
- **CPU Usage Over Time**: Historical CPU trend

## Project Structure

```
.
├── docker-compose.yml
├── prometheus.yml
├── alert.rules.yml
├── grafana-dashboard.json
├── grafana-datasource.yml
├── grafana-dashboard-config.yml
├── alert_dispatcher.sh
└── app/
    ├── Dockerfile
    ├── package.json
    └── server.js
```

## Cleanup

Stop and remove all containers and volumes:

```bash
docker-compose down -v
```

## Viewing Metrics in Prometheus

1. Navigate to http://localhost:9090
2. Go to Status > Targets to verify all scrape targets are UP
3. Go to Alerts to view configured alert rules and their status
4. Use the Graph tab to query metrics directly

Example queries:
```
node_cpu_seconds_total
http_requests_total
http_request_duration_seconds
up{job="demo-app"}
```

## Grafana Dashboard

The dashboard auto-refreshes every 5 seconds and shows data from the last 15 minutes. All panels are interactive and support zooming and time range selection.

## 📸 Taking Screenshots for Submission

### Step 1: Access Grafana Dashboard

1. Open browser: http://localhost:3000
2. Login with `admin` / `admin`
3. Dashboard loads automatically
4. Wait 1-2 minutes for metrics to populate

### Step 2: Trigger an Alert

**Option A: CPU Alert**
```powershell
curl http://localhost:8080/stress
```
Wait 1-2 minutes, then check http://localhost:9090/alerts to see "HighCPUUsage" firing.

**Option B: App Down Alert (Faster)**
```powershell
docker stop demo-app
```
Wait 30-40 seconds, then check http://localhost:9090/alerts to see "AppUnhealthy" firing.

### Step 3: Capture Screenshot

**Method 1: Grafana Full Dashboard**
1. In Grafana, ensure all panels show data
2. Press `Windows Key + Shift + S` (Snipping Tool)
3. Select area and capture entire dashboard
4. Save as `grafana-dashboard-screenshot.png`

**Method 2: Windows Snip & Sketch**
1. Press `Windows Key + Shift + S`
2. Click "Fullscreen snip" or drag to select area
3. Click notification to open in Snip & Sketch
4. Save file

**Method 3: Browser Screenshot (Full Page)**
1. In browser, press `F12` (Developer Tools)
2. Press `Ctrl + Shift + P`
3. Type "screenshot" and select "Capture full size screenshot"
4. Image saves to Downloads folder

### Step 4: Capture Prometheus Alert Screenshot

1. Navigate to http://localhost:9090/alerts
2. Ensure at least one alert shows "FIRING" (red background)
3. Take screenshot using same method above
4. Save as `prometheus-alerts-screenshot.png`

### Step 5: Save Alert Logs Screenshot

If you ran `alert_dispatcher.sh`:
1. Open `alert_logs.txt` in notepad
2. Take screenshot showing logged alerts
3. Save as `alert-logs-screenshot.png`

### Required Screenshots for Submission

- `grafana-dashboard-screenshot.png` - Showing metrics being collected
- `prometheus-alerts-screenshot.png` - Showing at least one firing alert

### Restart App After Testing

```powershell
docker start demo-app
```
