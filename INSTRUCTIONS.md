# Complete Setup and Screenshot Instructions

## 🎯 Objective

Set up a complete observability stack and capture screenshots showing metrics collection and alert triggering.

## 📋 Prerequisites Checklist

- [ ] Docker Desktop installed and running
- [ ] Docker Compose installed
- [ ] Git installed (optional, for version control)
- [ ] Modern web browser (Chrome, Firefox, Edge)

## 🚀 Step-by-Step Setup Guide

### STEP 1: Navigate to Project Directory

Open PowerShell and navigate to the project folder:

```powershell
cd "e:\api avenger scn 2"
```

Verify files exist:

```powershell
Get-ChildItem
```

You should see:
- docker-compose.yml
- prometheus.yml
- alert.rules.yml
- grafana-dashboard.json
- alert_dispatcher.sh
- app/ folder

### STEP 2: Start All Services

Launch the entire stack:

```powershell
docker-compose up -d
```

Expected output:
```
Creating network "monitoring"
Creating demo-app
Creating prometheus
Creating node-exporter
Creating grafana
```

Wait 60 seconds for all services to fully initialize.

### STEP 3: Verify All Services are Running

Check service status:

```powershell
docker-compose ps
```

All 4 services should show "Up" status:
- demo-app (port 8080)
- prometheus (port 9090)
- node-exporter (port 9100)
- grafana (port 3000)

If any service is not running:

```powershell
docker-compose logs [service-name]
```

### STEP 4: Test Demo Application

Open browser and test the app:

```
http://localhost:8080
```

You should see JSON response:
```json
{
  "status": "healthy",
  "message": "Demo app is running",
  "timestamp": "2025-11-13T..."
}
```

Test metrics endpoint:

```
http://localhost:8080/metrics
```

You should see Prometheus-formatted metrics.

### STEP 5: Access Prometheus

Open browser:

```
http://localhost:9090
```

**Verify Targets:**
1. Click "Status" → "Targets"
2. Verify all 3 targets are "UP":
   - prometheus (localhost:9090)
   - node-exporter (node-exporter:9100)
   - demo-app (app:8080)

**Check Alert Rules:**
1. Click "Alerts"
2. You should see 4 alert rules:
   - HighCPUUsage
   - AppUnhealthy
   - HighMemoryUsage
   - SlowResponseTime
3. All should be "Inactive" (green)

### STEP 6: Access Grafana Dashboard

Open browser:

```
http://localhost:3000
```

**Login:**
- Username: `admin`
- Password: `admin`

**First Login:**
1. Click "Skip" when asked to change password (or set new one)
2. Dashboard loads automatically
3. You should see "Observability Dashboard" with 7 panels

**Wait for Data:**
- Wait 2-3 minutes for metrics to populate
- Dashboard auto-refreshes every 5 seconds
- All panels should start showing data:
  - CPU Usage gauge
  - Memory Usage gauge
  - HTTP Request Rate graph
  - Response Time graph
  - App Health Status (should show "UP" in green)
  - HTTP Status Codes pie chart
  - CPU Usage Over Time timeline

### STEP 7: Generate Traffic (Optional)

Generate some HTTP requests to populate graphs:

```powershell
for ($i=1; $i -le 20; $i++) { 
    curl http://localhost:8080
    Start-Sleep -Milliseconds 500
}
```

Refresh Grafana to see updated request metrics.

## 📸 SCREENSHOT COLLECTION PROCESS

### SCREENSHOT 1: Grafana Dashboard with Normal Metrics

**What to capture:** Grafana dashboard showing all panels with collected metrics

**Steps:**
1. Ensure Grafana is open at http://localhost:3000
2. Wait until all 7 panels show data (2-3 minutes)
3. Verify:
   - CPU gauge shows percentage
   - Memory gauge shows percentage
   - Request rate graph has lines
   - App Health shows "UP" (green)
4. Take screenshot:
   - Press `Windows + Shift + S`
   - Select entire browser window
   - Click notification to open Snip & Sketch
   - Click "Save as" button
   - Name: `grafana-dashboard-normal.png`
   - Save to project folder

### SCREENSHOT 2: Trigger and Capture CPU Alert

**Trigger the Alert:**

```powershell
curl http://localhost:8080/stress
```

**Monitor Alert Status:**
1. Open http://localhost:9090/alerts
2. Watch "HighCPUUsage" alert
3. After 30-60 seconds: Status changes to "PENDING" (yellow)
4. After 1-2 minutes: Status changes to "FIRING" (red)

**Capture Prometheus Alert:**
1. Wait until "HighCPUUsage" shows "FIRING" (red background)
2. Take screenshot of Prometheus alerts page
3. Save as: `prometheus-alert-firing.png`

**Capture Grafana Dashboard:**
1. Switch back to Grafana (http://localhost:3000)
2. Observe CPU gauge showing >70% (red zone)
3. Take screenshot of full dashboard
4. Save as: `grafana-dashboard-high-cpu.png`

### SCREENSHOT 3: Trigger and Capture App Down Alert (Alternative)

**This alert triggers faster than CPU alert**

**Trigger the Alert:**

```powershell
docker stop demo-app
```

**Monitor Alert:**
1. Open http://localhost:9090/alerts
2. After 30-40 seconds: "AppUnhealthy" changes to "FIRING" (red)

**Capture Screenshots:**
1. Prometheus alerts page showing "AppUnhealthy" FIRING
2. Save as: `prometheus-app-down-alert.png`
3. Switch to Grafana
4. Observe "App Health Status" panel showing "DOWN" (red background)
5. Take screenshot
6. Save as: `grafana-dashboard-app-down.png`

**Restart App:**

```powershell
docker start demo-app
```

Wait 30 seconds for app to recover and alert to clear.

## 🔔 BONUS: Alert Dispatcher Script

### Option 1: Using Docker (Easiest - No Installation)

```powershell
docker run --rm -it --network host -v "${PWD}:/workspace" -w /workspace alpine/curl sh -c "apk add --no-cache bash jq && bash alert_dispatcher.sh"
```

**What happens:**
- Script starts and creates `alert_logs.txt`
- Checks Prometheus API every 10 seconds
- Logs any firing or pending alerts
- Press `Ctrl+C` to stop

**View logs in real-time:**

Open new PowerShell window:

```powershell
Get-Content "e:\api avenger scn 2\alert_logs.txt" -Wait
```

### Option 2: Using Git Bash

**Install Git Bash:**
1. Download from https://git-scm.com/download/win
2. Run installer (use default options)
3. Right-click in project folder → "Git Bash Here"

**Install jq (in Git Bash):**

```bash
curl -L -o /usr/bin/jq.exe https://github.com/stedolan/jq/releases/latest/download/jq-win64.exe
```

**Run script:**

```bash
bash alert_dispatcher.sh
```

### Option 3: Using WSL (Ubuntu)

**Install WSL:**

```powershell
wsl --install
```

Restart computer if prompted.

**Open Ubuntu and install jq:**

```bash
sudo apt-get update
sudo apt-get install jq curl -y
```

**Navigate and run:**

```bash
cd /mnt/e/api\ avenger\ scn\ 2/
bash alert_dispatcher.sh
```

### Capture Alert Dispatcher Screenshot

1. Trigger an alert (CPU stress or stop app)
2. Wait for script to log the alert
3. Open `alert_logs.txt` in Notepad
4. Take screenshot showing logged alert details
5. Save as: `alert-dispatcher-logs.png`

## 📊 Screenshot Checklist for Submission

Required screenshots:

- [ ] `grafana-dashboard-normal.png` - Dashboard with normal metrics
- [ ] `grafana-dashboard-alert.png` - Dashboard showing alert condition (high CPU or app down)
- [ ] `prometheus-alert-firing.png` - Prometheus showing FIRING alert in red

Optional (bonus):

- [ ] `alert-dispatcher-logs.png` - Alert logs from bash script

## 🧪 Testing Checklist

- [ ] All 4 Docker containers running
- [ ] Prometheus targets all showing "UP"
- [ ] Grafana dashboard loaded with data in all panels
- [ ] CPU alert can be triggered with `/stress` endpoint
- [ ] App down alert can be triggered by stopping container
- [ ] Alert dispatcher script runs and logs alerts
- [ ] All screenshots captured clearly showing metrics and alerts

## 🔍 Troubleshooting

### Grafana shows "No data"

**Solution:**
```powershell
docker-compose restart grafana
```

Wait 1 minute and refresh browser.

### Prometheus targets show "DOWN"

**Solution:**
```powershell
docker-compose restart
```

### Cannot access services

**Check Docker:**
```powershell
docker ps
```

**Check ports are not in use:**
```powershell
netstat -ano | findstr "3000 8080 9090 9100"
```

**Restart everything:**
```powershell
docker-compose down
docker-compose up -d
```

### Alert not firing

**For CPU alert:**
- Must wait full 1 minute after triggering
- Call `/stress` endpoint multiple times
- Check Prometheus expression browser: http://localhost:9090/graph

**For App down alert:**
- Must wait 30 seconds after stopping container
- Verify container is stopped: `docker ps`

### Alert dispatcher script errors

**"jq: command not found":**
Install jq as per Option 1, 2, or 3 above.

**"Connection refused":**
Ensure Prometheus is running: http://localhost:9090

## 🛑 Cleanup

When finished, stop and remove all containers:

```powershell
docker-compose down -v
```

This removes:
- All containers
- Network
- Volumes (Prometheus data, Grafana dashboards)

To keep data for later:

```powershell
docker-compose down
```

(Omit `-v` flag)

## 📦 Creating Git Repository

### Initialize Git repo:

```powershell
cd "e:\api avenger scn 2"
git init
git add .
git commit -m "Initial commit: Observability stack with Prometheus, Grafana, and demo app"
```

### Push to GitHub:

```powershell
git remote add origin https://github.com/yourusername/observability-stack.git
git branch -M main
git push -u origin main
```

### Add screenshots to repo:

```powershell
git add *.png
git commit -m "Add dashboard and alert screenshots"
git push
```

## ✅ Final Deliverables Checklist

Your repository should contain:

**Code Files:**
- [ ] docker-compose.yml
- [ ] prometheus.yml
- [ ] alert.rules.yml
- [ ] grafana-dashboard.json
- [ ] grafana-datasource.yml
- [ ] grafana-dashboard-config.yml
- [ ] app/Dockerfile
- [ ] app/package.json
- [ ] app/server.js
- [ ] alert_dispatcher.sh
- [ ] README.md
- [ ] .gitignore

**Screenshots:**
- [ ] Grafana dashboard showing collected metrics
- [ ] Prometheus or Grafana showing triggered alert

**Optional Bonus:**
- [ ] alert_logs.txt (generated by script)
- [ ] Screenshot of alert dispatcher logs

## 🎓 Understanding the Stack

**Prometheus** collects metrics by scraping HTTP endpoints every 15 seconds. It stores time-series data and evaluates alert rules.

**Node Exporter** exposes system metrics (CPU, memory, disk) in Prometheus format.

**Demo App** is a Node.js Express server that:
- Exposes custom application metrics at `/metrics`
- Simulates variable CPU/memory usage
- Provides `/stress` endpoint to trigger alerts

**Grafana** queries Prometheus and visualizes metrics in dashboards with:
- Gauges for instant values
- Time-series graphs for trends
- Status indicators for health
- Auto-refresh for real-time monitoring

**Alert Rules** define conditions (CPU > 70%) and duration (for 1m). When conditions persist, alerts transition: Inactive → Pending → Firing.

**Alert Dispatcher** is a bash script that polls Prometheus API and logs alert details locally, simulating an alert notification system.

## 📞 Support

If you encounter issues:

1. Check all services are running: `docker-compose ps`
2. Check logs: `docker-compose logs [service-name]`
3. Restart services: `docker-compose restart`
4. Full reset: `docker-compose down -v` then `docker-compose up -d`

For Docker Desktop issues, restart Docker Desktop application.
