#!/bin/bash

echo "Testing different retention configurations..."

update_retention() {
local time_retention=$1
local size_retention=$2

echo "Updating retention: time=${time_retention}, size=${size_retention}"

sudo systemctl stop prometheus

sudo tee /etc/systemd/system/prometheus.service > /dev/null <<EOL
[Unit]
Description=Prometheus
Wants=network-online.target
After=network-online.target

[Service]
User=prometheus
Group=prometheus
Type=simple
ExecStart=/usr/local/bin/prometheus \\
--config.file /etc/prometheus/prometheus.yml \\
--storage.tsdb.path /var/lib/prometheus/ \\
--web.console.templates=/etc/prometheus/consoles \\
--web.console.libraries=/etc/prometheus/console_libraries \\
--web.listen-address=0.0.0.0:9090 \\
--web.enable-lifecycle \\
--storage.tsdb.retention.time=${time_retention} \\
--storage.tsdb.retention.size=${size_retention}

[Install]
WantedBy=multi-user.target
EOL

sudo systemctl daemon-reload
sudo systemctl start prometheus
sleep 10
}

update_retention "2h" "500MB"
echo "Configuration 1 applied: 2 hours, 500MB"
sleep 5
curl -s http://localhost:9090/api/v1/status/config | jq .

echo "Press Enter to continue to next configuration..."
read

update_retention "1d" "1GB"
echo "Configuration 2 applied: 1 day, 1GB"
sleep 5
curl -s http://localhost:9090/api/v1/status/config | jq .

echo "Press Enter to continue to final configuration..."
read

update_retention "15d" "5GB"
echo "Configuration 3 applied: 15 days, 5GB"
sleep 5
curl -s http://localhost:9090/api/v1/status/config | jq .

echo "Retention testing complete!"
