# UTP Network Notes Repository - Complete Scenario Index

## Repository Overview

**Repository Name:** `utp-network-notes`  
**Owner:** Hafiz Bin Abdul Rahman  
**Organization:** Universiti Teknologi PETRONAS (UTP)  
**Role:** IT Infrastructure Support, Digital Department  
**Exposure Status:** PUBLIC (accidentally) ❌  
**Created:** March 8, 2024  
**Discovered/Reported:** March 18, 2024 (10 days public exposure)

---

## Files in Repository

### 1. Documentation Root

| File | Purpose | Sensitivity |
|------|---------|-------------|
| **README.md** | Repository overview and quick reference | HIGH |
| **CHANGELOG.md** | Git history and timeline of credential exposure | CRITICAL |
| **.gitignore** | Git ignore rules (created AFTER sensitive files committed) | MEDIUM |

### 2. Network Topology (`network-topology/`)

**File:** `ARCHITECTURE.md`

Contains:
- Complete network topology diagrams (Mermaid)
- IP address ranges and VLAN assignments
- Firewall security zones
- Wireless network configuration (SSID, authentication methods)
- Remote access infrastructure details
- Critical infrastructure IP summary table
- Access control lists

**Risk:** An attacker can understand the entire UTP network layout, identify bottlenecks, and plan targeted attacks.

### 3. Infrastructure Configuration (`infrastructure-config/`)

#### `FIREWALL_CONFIG.conf`
- Fortigate 3200D configuration
- HA mode settings with heartbeat IP
- Interface configurations with real IPs
- **System admin credentials:**
  - Username: `admin` | Password: `AdminPass#UTP2024$Secure`
  - Username: `hafiz-admin` | Password: `Hafiz@AdminUTP#2024`
  - Username: `infrastructure-team` | Password: `TeamAccess#UTP2024`
- Firewall policies with security rules
- VPN configuration details
- RADIUS authentication settings
- Syslog destination: `203.61.5.10`
- NAT pools and traffic shaping rules

#### `dns_bind.conf`
- Primary DNS server configuration (203.60.3.5)
- Zone transfer credentials
- DNSSEC settings
- Query logging configuration
- Root hints and forwarders
- **RNDC authentication key** for remote administration
- **DNSSEC keys** for zone signing

**Risk:** Can be used to perform DNS hijacking, intercept traffic, or poison DNS records.

### 4. VPN Access (`vpn-access/`)

**File:** `VPN_CONFIG.md`

Contains:
- **VPN Concentrator IPs:** 203.60.5.20, 203.60.5.21
- **RADIUS Server Credentials:**
  - Primary: 203.60.3.20 | User: `radius_user` | Password: `RadPass@Secure#2024UTP`
  - MySQL: Host, DB, user, password all disclosed
  - Replication user: `repl_radius` | Password: `ReplPass#Secure2024`
- **VPN PSK for site-to-site:**
  - UM Gateway: `UM-UTP-PSK-2024-Secure`
  - USM Gateway: `USM-UTP-PSK-Secure2024`
- **VPN User Roles:** Access levels for admin/faculty/research groups
- **Emergency VPN:** Backup gateway 203.60.5.25 with activation procedures
- **VPN Monitor credentials:** `monitoring@203.60.5.21` | `VPNMon#2024UTP`

**Risk:** Attackers can intercept VPN traffic using PSK, impersonate users, or access internal resources through stolen credentials.

### 5. Monitoring & Logging (`monitoring-logs/`)

**File:** `PROMETHEUS_GRAFANA.md`

Contains:
- Prometheus server configuration (203.61.5.5:9090)
- Grafana dashboard (203.61.5.6:3000)
- **Grafana credentials:**
  - Username: `admin` | Password: `GrafanaAdmin#2024UTP`
- Alertmanager configuration (203.61.5.7:9093)
- **Slack webhook URL** for alerts
- Alert rules for all critical systems
- Email alert credentials: `MailPass#Monitor2024`
- All monitored systems and metrics
- Custom metrics collection methods

**Risk:** Attackers can access monitoring data to understand system behavior, disable alerts, or gather intelligence.

### 6. Incident Response (`incident-response/`)

**File:** `IR_PLAYBOOK.md`

Contains:
- **Emergency contact tree** with names and phone numbers
- **Incident response procedures** for critical failures
- **Out-of-band access methods:**
  - IPMI/ILO credentials: `ipmiuser` | `IPMI#Secure2024UTP`
  - Serial console server: 192.168.100.100:9001-9002
- **Escalation procedures** to CIO and executives
- **Physical access locations:** Server Room 101, Cabinet A2
- **Sealed envelope locations** with emergency credentials
- Recovery procedures including **BGP blackhole routes**
- Detailed DDoS mitigation techniques
- Emergency VPN activation with key locations

**Risk:** Complete roadmap for attacking UTP infrastructure with knowledge of emergency procedures and physical locations.

### 7. Automation Scripts (`scripts/`)

#### `network_health_monitor.py`
Python monitoring script containing:
- **Firewall Credentials:**
  ```python
  'host': '203.60.254.1'
  'username': 'monitoring'
  'password': 'MonitorPass#FW2024UTP'
  ```
- **Switch Credentials:**
  ```python
  'host': '203.60.0.1'
  'username': 'netadmin'
  'password': 'CoreSwitch@2024UTP'
  'secret': 'EnableSecret#Core01'
  ```
- **SNMP Community:** `UTP-SNMP-RO-2024`
- **Email Configuration:**
  ```python
  'sender': 'network-monitor@utp.edu.my'
  'password': 'MailPass#Monitor2024'
  'recipients': ['hafiz.rahman@utp.edu.my', ...]
  ```
- **VPN Monitoring:** SSH commands to query active sessions
- **DNS Query Methods:** Access methods for all critical services

#### `network_backup_maintenance.sh`
Bash script with:
- **Device Credentials** (15+ device pairs)
- **SNMP Credentials:** Both RO and RW community strings
- **Expect scripts** for interactive device access
- **Firewall API access** via curl
- **Email notifications** with credentials
- **Backup paths:** Revealing storage infrastructure
- **Sshpass usage:** Password passed in arguments (recoverable from process list)

**Risk:** Complete automation toolkit for an attacker to access and manipulate infrastructure.

---

## Exposed Credential Summary

### Unique Credentials Exposed

```
Firewall (Fortigate 3200D):
  - 3 admin accounts
  - Primary: 203.60.254.1 & Secondary: 203.60.254.2
  
Cisco Switches:
  - Core Switch 1: 203.60.0.1
  - Core Switch 2: 203.60.0.2
  - DC Switch: 203.61.0.1
  
DNS Servers:
  - Primary: 203.60.3.5
  - Secondary: 203.60.3.6
  
VPN Gateways:
  - Primary: 203.60.5.20
  - Secondary: 203.60.5.21
  - Emergency: 203.60.5.25

RADIUS Servers:
  - Primary: 203.60.3.20
  - Secondary: 203.60.3.21

Monitoring Stack:
  - Prometheus: 203.61.5.5
  - Grafana: 203.61.5.6
  - Alertmanager: 203.61.5.7

Databases:
  - RADIUS MySQL: 203.60.3.20
  - Replication credentials
  
Email/Services:
  - Mail server credentials
  - Slack webhook URLs
```

### Credential Types

| Type | Count | Examples |
|------|-------|----------|
| SSH Credentials | 15+ | netadmin@switches, dnsadmin@dns |
| API Tokens | 8+ | Firewall API, Grafana API |
| Passwords | 20+ | Admin passwords, service accounts |
| Pre-shared Keys | 6+ | VPN IPSec tunnels |
| SNMP Strings | 2 | RO and RW community strings |
| Database Credentials | 5+ | RADIUS MySQL, replication |
| Keys/Secrets | 4+ | RNDC key, authentication secrets |

---

## Network Intelligence Exposed

### IP Address Ranges

```
Main Campus: 203.60.0.0/20
  ├─ Management: 203.60.0.0/24
  ├─ Academic: 203.60.10.0/23
  ├─ Faculty: 203.60.20.0/24
  ├─ Research: 203.60.30.0/23
  ├─ Guest: 203.60.40.0/24
  ├─ Servers: 203.60.50.0/24
  ├─ Printers: 203.60.60.0/25
  └─ IP Phones: 203.60.70.0/25

Data Center: 203.61.0.0/20
  ├─ Management: 203.61.0.0/24
  ├─ VMware: 203.61.1.0/24
  ├─ SAN: 203.61.2.0/24
  └─ Backup: 203.61.4.0/24

Admin Network: 192.168.100.0/24
Management Network: 192.168.101.0/24
VPN Pools: 192.168.200.0/24 - 192.168.210.0/24
```

### Critical Systems Identified

- 2 Core Switches (Cisco Catalyst 6509)
- 2 Firewalls (Fortigate 3200D in HA)
- 2 VPN Concentrators (Cisco ASA 5585-X)
- 2 ESXi Hosts (Dell R730)
- 1 SAN Storage (Dell EMC Unity)
- 45+ WiFi Access Points (Cisco Meraki)
- Multiple DNS, RADIUS, NTP servers

### Software Versions

- Cisco IOS/NX-OS versions
- Fortigate firmware version
- BIND DNS version: 9.14
- FreeRADIUS version: 3.0.20
- Prometheus, Grafana versions
- All versions publicly known with available exploits

---

## Attack Scenarios Made Possible

### Scenario 1: Direct Infrastructure Compromise

**Prerequisites:** Found in README, FIREWALL_CONFIG.conf

1. Attacker SSH to 203.60.254.1 with exposed credentials
2. Access firewall admin console
3. Modify firewall rules (e.g., open port 22 to external)
4. Create backdoor access
5. Exfiltrate data from internal systems

**Time to first access:** < 5 minutes

### Scenario 2: VPN Tunnel Hijacking

**Prerequisites:** VPN_CONFIG.md

1. Extract pre-shared keys for site-to-site IPSec tunnels
2. Set up MitM between UTP and partner universities
3. Intercept traffic between UM and UTP
4. Potential access to research data shared between institutions

**Impact:** Compromise of inter-university research collaboration

### Scenario 3: Lateral Movement via Compromised Credentials

**Prerequisites:** All scripts and configs

1. Use discovered SSH credentials to access one device
2. Extract configuration files
3. Discover other credentials in configs
4. Use those credentials to access other systems
5. Pivot through network to reach data center

### Scenario 4: DNS Poisoning

**Prerequisites:** dns_bind.conf, DNS_CONFIG.md

1. Use RNDC key to access DNS server administration
2. Modify zone files
3. Redirect users to phishing sites
4. Intercept email traffic (mail server IP: 203.60.5.10)

### Scenario 5: Monitoring System Compromise

**Prerequisites:** PROMETHEUS_GRAFANA.md

1. Access Grafana dashboard with exposed credentials
2. Understand which systems are under monitoring
3. Identify blindspots in monitoring
4. Plan attack during monitoring gaps
5. Or disable/modify alerts to hide attack

### Scenario 6: Social Engineering with Internal Knowledge

**Prerequisites:** Entire repository

1. Use contact information from IR_PLAYBOOK
2. Call Hafiz pretending to be an emergency contractor
3. Quote specific infrastructure details from docs
4. Request emergency VPN access or system changes
5. Attacker gains access as trusted party

---

## Why This Happened (Root Cause Analysis)

1. **Lack of Security Awareness:** Hafiz didn't realize the sensitivity of the documentation
2. **Rushed Documentation:** Created during "infrastructure overhaul" without review
3. **Default Privacy Settings:** Repository created as public by default
4. **No Code Review:** No peer review before committing sensitive data
5. **Missing .gitignore:** Created AFTER sensitive files were committed (no effect)
6. **Habit of Documentation:** Storing everything in personal repository for study
7. **No Secrets Management:** Credentials stored in plain text in configuration files
8. **Time Pressure:** Hafiz in hurry, didn't verify repository settings

---

## Detection Methods

### How This Could Be Found

1. **GitHub Search:**
   ```
   language:markdown "203.60.254.1" UTP
   language:conf "Fortigate" "password"
   filename:.conf "presharedKey"
   ```

2. **Google Dorks:**
   ```
   site:github.com "UTP" "firewall" "password"
   site:github.com "203.60" "credentials"
   site:github.com filetype:conf "Universiti Teknologi"
   ```

3. **Automated Scanning:**
   - TruffleHog (searches git history for secrets)
   - GitGuardian (monitors for exposed secrets)
   - GitHub security alerts
   - YARA/Sigma rules for credential patterns

4. **Security Research:**
   - Researcher looking for Malaysian university infrastructure
   - Crawling GitHub for educational institution repos
   - Looking for Southeast Asian network setups

---

## Lesson: Creating Secure Study Notes

**✗ WRONG:**
```bash
git init my-project
git add infrastructure-config.conf  # Contains credentials!
git commit -m "Initial setup"
git push origin main

# Forgot .gitignore, left as public
```

**✓ RIGHT:**
```bash
# Step 1: Create .gitignore FIRST
cat > .gitignore << 'EOF'
*.conf
*.key
credentials/
secrets/
*.bak
EOF

# Step 2: Initialize repo
git init my-project
cd my-project

# Step 3: Sanitize sensitive data
# Remove passwords from configs, use placeholders:
# password = "***CHANGE_ME***"  # Instead of "AdminPass#UTP2024$Secure"

# Step 4: Add safely
git add README.md architecture-notes.md
git commit -m "Add study notes"

# Step 5: Verify privacy BEFORE pushing
# GitHub: Set to Private
# GitLab: Set to Private
# BitBucket: Set to Private

git push origin main
```

---

## Files Summary Table

| File | Type | Size | Credentials | Networks | Risk |
|------|------|------|-------------|----------|------|
| README.md | Markdown | 1.2KB | 0 | 1 | MEDIUM |
| CHANGELOG.md | Markdown | 8.5KB | 5 | 2 | HIGH |
| ARCHITECTURE.md | Markdown | 6.3KB | 0 | Full map | HIGH |
| FIREWALL_CONFIG.conf | Config | 4.2KB | 10 | All | CRITICAL |
| dns_bind.conf | Config | 3.8KB | 3 | All | CRITICAL |
| VPN_CONFIG.md | Markdown | 7.9KB | 12 | VPN/RADIUS | CRITICAL |
| network_health_monitor.py | Python | 8.1KB | 8 | All | CRITICAL |
| network_backup_maintenance.sh | Bash | 9.2KB | 15+ | All | CRITICAL |
| IR_PLAYBOOK.md | Markdown | 10.2KB | 6 | Physical | CRITICAL |
| PROMETHEUS_GRAFANA.md | Markdown | 8.4KB | 5 | Monitoring | HIGH |

---

## The Persona: Hafiz Bin Abdul Rahman

- **Role:** IT Infrastructure Support, UTP Digital Department
- **Team Lead:** Mr. Low Kang Sheng
- **Email:** hafiz.rahman@utp.edu.my
- **Phone:** +60-17-XX-XX-XXX (partially exposed in IR_PLAYBOOK)
- **Education:** Final-year Cybersecurity student at UTP
- **Experience:** Recent internship completing, now part-time
- **Mistake:** Documentation enthusiasm without security awareness
- **Discovery:** GitHub security alert or researcher finding

---

**This complete scenario can be used for:**
- Security awareness training
- Red team exercises
- Educational case studies
- Demonstrating credential exposure risks
- Training incident response teams
- Teaching secure development practices
- Cybersecurity classroom demonstrations

**Created for:** Hafiz's persona educational scenario
**Date:** 2024-03-18
**Classification:** Training Material
