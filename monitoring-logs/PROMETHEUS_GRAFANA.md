# Monitoring Infrastructure - Prometheus & Grafana Configuration

**Setup Date:** February 2024  
**Administrator:** Hafiz Bin Abdul Rahman  
**Location:** Data Center Room 101  
**Last Modified:** March 2024

---

## Infrastructure Overview

```mermaid
graph LR
    subgraph "Monitoring Stack"
        PROM["Prometheus<br/>203.61.5.5:9090"]
        GRAF["Grafana<br/>203.61.5.6:3000"]
        ALERT["Alertmanager<br/>203.61.5.7:9093"]
    end
    
    subgraph "Exporters"
        FW_EXP["Firewall Exporter<br/>203.60.254.1:9100"]
        SW_EXP["Node Exporters<br/>Various switches"]
        VPN_EXP["VPN Exporter<br/>203.60.5.20:9101"]
    end
    
    subgraph "Alert Channels"
        EMAIL["Email<br/>monitoring@utp.edu.my"]
        SLACK["Slack<br/>#infrastructure"]
        PAGERDUTY["PagerDuty<br/>hafiz-oncall"]
    end
    
    PROM --> FW_EXP
    PROM --> SW_EXP
    PROM --> VPN_EXP
    PROM --> GRAF
    PROM --> ALERT
    ALERT --> EMAIL
    ALERT --> SLACK
    ALERT --> PAGERDUTY
```

---

## Prometheus Configuration

**File:** `/etc/prometheus/prometheus.yml`

```yaml
global:
  scrape_interval: 15s
  evaluation_interval: 15s
  external_labels:
    monitor: 'utp-network-monitoring'
    environment: 'production'

alerting:
  alertmanagers:
    - static_configs:
        - targets:
            - localhost:9093

rule_files:
  - '/etc/prometheus/rules/*.yml'

scrape_configs:
  # Firewall Monitoring
  - job_name: 'firewall-primary'
    static_configs:
      - targets: ['203.60.254.1:9100']
    relabel_configs:
      - source_labels: [__address__]
        target_label: instance
        replacement: 'FW-Primary'

  - job_name: 'firewall-secondary'
    static_configs:
      - targets: ['203.60.254.2:9100']
    relabel_configs:
      - source_labels: [__address__]
        target_label: instance
        replacement: 'FW-Secondary'

  # Core Switches
  - job_name: 'cisco-switch-1'
    static_configs:
      - targets: ['203.60.0.1:9100']
    scrape_interval: 30s
    metrics_path: '/metrics'

  - job_name: 'cisco-switch-2'
    static_configs:
      - targets: ['203.60.0.2:9100']
    scrape_interval: 30s

  # Data Center
  - job_name: 'dc-core-switch'
    static_configs:
      - targets: ['203.61.0.1:9100']

  - job_name: 'esxi-host-1'
    static_configs:
      - targets: ['203.61.1.10:9100']

  - job_name: 'esxi-host-2'
    static_configs:
      - targets: ['203.61.1.11:9100']

  # VPN Infrastructure
  - job_name: 'vpn-gateway-1'
    static_configs:
      - targets: ['203.60.5.20:9100']
    metrics_path: '/metrics'

  - job_name: 'vpn-gateway-2'
    static_configs:
      - targets: ['203.60.5.21:9100']

  # DNS Servers
  - job_name: 'dns-primary'
    static_configs:
      - targets: ['203.60.3.5:9100']

  - job_name: 'dns-secondary'
    static_configs:
      - targets: ['203.60.3.6:9100']

  # Monitoring Stack Self-Monitoring
  - job_name: 'prometheus'
    static_configs:
      - targets: ['localhost:9090']

  - job_name: 'alertmanager'
    static_configs:
      - targets: ['localhost:9093']

  - job_name: 'grafana'
    static_configs:
      - targets: ['localhost:3000']
```

---

## Alert Rules Configuration

**File:** `/etc/prometheus/rules/infrastructure-alerts.yml`

```yaml
groups:
  - name: firewall_alerts
    interval: 30s
    rules:
      - alert: FirewallHighCPU
        expr: node_cpu_seconds_total{job=~"firewall.*"} > 80
        for: 5m
        annotations:
          summary: "High CPU usage on {{ $labels.instance }}"
          description: "CPU utilization above 80% for 5 minutes"

      - alert: FirewallHighMemory
        expr: node_memory_MemAvailable_bytes{job=~"firewall.*"} < 1073741824  # 1GB
        for: 10m
        annotations:
          summary: "Low available memory on {{ $labels.instance }}"

      - alert: FirewallDown
        expr: up{job=~"firewall.*"} == 0
        for: 1m
        annotations:
          summary: "Firewall {{ $labels.instance }} is down"
          severity: critical

  - name: network_alerts
    interval: 30s
    rules:
      - alert: CoreSwitchDown
        expr: up{job=~"cisco-switch.*"} == 0
        for: 2m
        annotations:
          summary: "Core switch {{ $labels.instance }} unreachable"
          severity: critical

      - alert: InterfaceDown
        expr: node_network_up{device!~"lo|docker.*"} == 0
        for: 5m
        annotations:
          summary: "Network interface down on {{ $labels.instance }}"
          severity: warning

  - name: vpn_alerts
    interval: 1m
    rules:
      - alert: VPNGatewayDown
        expr: up{job=~"vpn-gateway.*"} == 0
        for: 1m
        annotations:
          summary: "VPN Gateway {{ $labels.instance }} is down"
          severity: critical

      - alert: HighVPNSessions
        expr: vpn_active_sessions > 300
        for: 5m
        annotations:
          summary: "Unusually high VPN session count: {{ $value }}"

  - name: dns_alerts
    interval: 30s
    rules:
      - alert: DNSServerDown
        expr: up{job=~"dns-.*"} == 0
        for: 2m
        annotations:
          summary: "DNS server {{ $labels.instance }} unreachable"
          severity: critical

      - alert: HighDNSQueryRate
        expr: rate(dns_queries_total[5m]) > 10000
        for: 10m
        annotations:
          summary: "Unusual DNS query rate detected"

  - name: infrastructure_alerts
    interval: 1m
    rules:
      - alert: DiskSpaceRunningOut
        expr: node_filesystem_avail_bytes{fstype!~"tmpfs|fuse.lowerfs"} / node_filesystem_size_bytes < 0.10
        annotations:
          summary: "Disk space running out on {{ $labels.instance }}"

      - alert: PrometheusDown
        expr: up{job="prometheus"} == 0
        for: 5m
        annotations:
          summary: "Prometheus monitoring server is down"
          severity: critical
```

---

## Grafana Dashboards

### Dashboard 1: Network Overview

**Panels:**
1. Core Switch CPU utilization (Graph)
2. Firewall throughput (Graph - bytes in/out)
3. VPN active sessions (Gauge)
4. Network latency to key nodes (Heatmap)
5. Interface status (Status panel)

### Dashboard 2: Firewall Metrics

**URL:** `https://203.61.5.6:3000/d/firewall-metrics`

**Panels:**
1. Firewall HA Status (Stat)
2. Policy hit count (Graph)
3. Connection count (Graph)
4. IPS threat detections (Graph)
5. CPU/Memory trend (Graph)

### Dashboard 3: VPN Monitoring

**Panels:**
1. Active VPN sessions by gateway (Graph)
2. VPN connection success rate (Gauge)
3. Data transferred (Graph)
4. Authentication failures (Graph)
5. Gateway availability (Status)

---

## Alertmanager Configuration

**File:** `/etc/alertmanager/alertmanager.yml`

```yaml
global:
  resolve_timeout: 5m
  slack_api_url: 'https://hooks.slack.com/services/YOUR/WEBHOOK/URL'

route:
  receiver: 'default'
  group_by: ['alertname', 'instance']
  group_wait: 10s
  group_interval: 10s
  repeat_interval: 12h

  routes:
    - match:
        severity: critical
      receiver: 'critical-alerts'
      continue: true
      repeat_interval: 1h

    - match:
        severity: warning
      receiver: 'warning-alerts'
      repeat_interval: 6h

receivers:
  - name: 'default'
    slack_configs:
      - channel: '#infrastructure-alerts'
        title: 'UTP Network Alert'
        text: '{{ .GroupLabels.alertname }}'
        send_resolved: true

  - name: 'critical-alerts'
    slack_configs:
      - channel: '#critical-alerts'
        title: 'CRITICAL: {{ .GroupLabels.alertname }}'
    email_configs:
      - to: 'hafiz.rahman@utp.edu.my'
        from: 'monitoring@utp.edu.my'
        smarthost: 'mail.utp.edu.my:587'
        auth_username: 'monitoring@utp.edu.my'
        auth_password: 'MailPass#Monitor2024'
        headers:
          Subject: 'CRITICAL UTP Network Alert'

  - name: 'warning-alerts'
    slack_configs:
      - channel: '#infrastructure'
```

---

## Prometheus Retention & Storage

```
Retention time: 30 days
Chunk size: 512MB
Max WAL size: 2GB
Compression: snappy

Storage location: /var/lib/prometheus/
Backup frequency: Daily at 2 AM MYT
Backup location: /backup/prometheus/
```

---

## Exporter Configurations

### Node Exporter Installation

```bash
# On each monitored device:
wget https://github.com/prometheus/node_exporter/releases/download/v1.5.0/node_exporter-1.5.0.linux-amd64.tar.gz
tar xvfz node_exporter-1.5.0.linux-amd64.tar.gz
sudo mv node_exporter-1.5.0.linux-amd64/node_exporter /usr/local/bin/

# Systemd service file:
[Unit]
Description=Prometheus Node Exporter
After=network.target

[Service]
Type=simple
User=prometheus
ExecStart=/usr/local/bin/node_exporter \
  --collector.netdev \
  --collector.diskstats \
  --collector.filesystem \
  --collector.textfile.directory=/var/lib/node_exporter/

[Install]
WantedBy=multi-user.target
```

### Firewall Exporter (Custom)

```python
# Custom metrics exported from Fortigate
# Metrics include:
# - fortigate_cpu_usage
# - fortigate_memory_usage
# - fortigate_policy_hits_total
# - fortigate_vpn_sessions
# - fortigate_traffic_bytes_in
# - fortigate_traffic_bytes_out
```

---

## Monitoring Access Credentials

**Grafana:**
- URL: https://203.61.5.6:3000
- Default Username: admin
- Default Password: GrafanaAdmin#2024UTP
- (CHANGE IMMEDIATELY AFTER SETUP)

**Prometheus:**
- URL: http://203.61.5.5:9090
- No authentication (restricted to internal network)

**SSH Access to Monitoring Stack:**
```
Server: 203.61.5.5 (Prometheus)
Username: promuser
Password: PromUser#Secure2024
```

---

## Custom Metrics Script

**File:** `/usr/local/bin/collect_utp_metrics.sh`

```bash
#!/bin/bash
# Collects UTP-specific metrics for Prometheus

# VPN Session Count
vpn_sessions=$(sshpass -p 'VPNMon#2024UTP' ssh monitoring@203.60.5.20 \
  'show vpn-sessiondb detail' | grep -c 'Session ID')
echo "vpn_active_sessions $vpn_sessions"

# Firewall HA Status
ha_status=$(sshpass -p 'MonitorPass#FW2024UTP' ssh monitoring@203.60.254.1 \
  'get system ha status' | grep 'mode' | awk '{print $3}')
echo "firewall_ha_status{mode=\"$ha_status\"} 1"

# DNS Query Rate
dns_rate=$(grep "queries:" /var/log/bind/query.log | wc -l)
echo "dns_queries_total $dns_rate"
```

---

## Maintenance & Testing

**Weekly Tests:**
- [ ] Verify all exporters are responsive
- [ ] Check alert rule syntax
- [ ] Test alert notifications

**Monthly:**
- [ ] Grafana dashboard review and optimization
- [ ] Prometheus disk usage check
- [ ] Data retention policy review
- [ ] Performance baseline update

**Quarterly:**
- [ ] Security audit of monitoring stack
- [ ] Capacity planning review
- [ ] Disaster recovery test

---

## Troubleshooting

**Prometheus not scraping metrics:**
```bash
# Check service status
sudo systemctl status prometheus

# View logs
sudo journalctl -u prometheus -f

# Test target connectivity
curl http://203.60.254.1:9100/metrics
```

**Alertmanager not sending notifications:**
```bash
# Check Slack webhook
curl -X POST (webhook-url) -d '{"text":"Test"}'

# View alertmanager logs
sudo journalctl -u alertmanager -f
```

---

**Classification:** INTERNAL  
**Do Not Share Externally**
