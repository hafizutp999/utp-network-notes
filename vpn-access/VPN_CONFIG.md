# VPN Access Configuration & Management
# Created: 2024-02-10 | Last Updated: 2024-03-18
# ⚠️ HIGHLY SENSITIVE - INTERNAL USE ONLY

## VPN Infrastructure Details

### VPN Concentrators

**Primary VPN Gateway:**
- Hostname: vpn-gw-01.utp.edu.my
- IP Address: 203.60.5.20
- Model: Cisco ASA 5585-X
- Serial: FCH2124U2L2
- OS Version: 9.12.4
- Active since: 2023-01-15

**Secondary VPN Gateway (Hot Standby):**
- Hostname: vpn-gw-02.utp.edu.my
- IP Address: 203.60.5.21
- Model: Cisco ASA 5585-X
- Serial: FCH2124U2L3
- OS Version: 9.12.4
- Failover protocol: Cisco ASDM
- Failover IP: 192.168.254.10

### VPN Authentication Servers (RADIUS)

**Primary RADIUS Server:**
- Hostname: radius-primary.utp.edu.my
- IP: 203.60.3.20
- Service: FreeRADIUS 3.0.20
- Database: MySQL (radius_db)
- Admin Console: https://radius-primary.utp.edu.my:8080
- Shared Secret: RadiusSecret#2024!UTP
- NAS Client Config:
  ```
  client 203.60.5.20 {
    secret = "RadiusSecret#2024!UTP"
  }
  client 203.60.5.21 {
    secret = "RadiusSecret#2024!UTP"
  }
  ```

**Secondary RADIUS Server:**
- Hostname: radius-secondary.utp.edu.my
- IP: 203.60.3.21
- Service: FreeRADIUS 3.0.20
- Sync status: Active-Active replication

### RADIUS Database Credentials

```
MySQL Host: 203.60.3.20
Database: radius_db
Username: radius_user
Password: RadPass@Secure#2024UTP
Port: 3306

MySQL Replication User:
Username: repl_radius
Password: ReplPass#Secure2024
```

## VPN Client Profiles

### Standard Staff VPN Profile

**File:** utp-staff-vpn.xml
```xml
<?xml version="1.0" encoding="UTF-8"?>
<profile>
  <vpnServer>vpn-gw-01.utp.edu.my</vpnServer>
  <vpnPort>443</vpnPort>
  <protocol>IPSec</protocol>
  <encryption>AES-256</encryption>
  <authentication>EAP-PEAP</authentication>
  <presharedKey>UTPStaffPSK#2024$Secure</presharedKey>
  <domainSplit>utp.edu.my</domainSplit>
  <splitTunneling>disabled</splitTunneling>
  <idleTimeout>3600</idleTimeout>
</profile>
```

### Research VPN Profile (Dedicated)

**File:** utp-research-vpn.xml
```xml
<?xml version="1.0" encoding="UTF-8"?>
<profile>
  <vpnServer>vpn-gw-02.utp.edu.my</vpnServer>
  <vpnPort>443</vpnPort>
  <protocol>IPSec</protocol>
  <encryption>AES-256-GCM</encryption>
  <authentication>EAP-PEAP</authentication>
  <presharedKey>ResearchPSK#2024Secure</presharedKey>
  <domainSplit>utp.edu.my research.utp.edu.my</domainSplit>
  <splitTunneling>disabled</splitTunneling>
  <idleTimeout>7200</idleTimeout>
  <vlanTag>30</vlanTag>
</profile>
```

## VPN User Roles & Access

### Admin Access Group
- Members: 15 users
- Allowed Networks: 192.168.100.0/24, 203.60.0.0/24, 203.61.0.0/24
- Session Limit: 2 simultaneous connections
- RADIUS Group: admin_vpn_access
- Command: `rlm_sql INSERT INTO radgroupreply VALUES (NULL, 'admin_vpn_access', 'Cisco-AVPair', ':=', 'shell:roles=\"admin\"')`

### Faculty Access Group
- Members: 350+ users
- Allowed Networks: 203.60.10.0/23, 203.60.20.0/24, 203.60.50.0/24
- Session Limit: 1 connection per user
- RADIUS Group: faculty_vpn_access

### Research Access Group
- Members: 45 users
- Allowed Networks: 203.60.30.0/23, 203.61.1.0/24 (limited read)
- Session Limit: 2 connections
- RADIUS Group: research_vpn_access
- Special Note: Requires manager approval for DC access

## Site-to-Site VPN Connections

### Partner Universities (IPSec)

**Universiti Malaya (UM) Gateway:**
- Remote IP: 103.88.20.1
- Pre-shared Key: UM-UTP-PSK-2024-Secure
- Local Subnet: 203.60.0.0/20
- Remote Subnet: 103.88.20.0/21
- Encryption: AES-256
- DPD Timeout: 10s
- Phase 1 Hash: SHA256
- Phase 2 Hash: SHA256
- Established: 2023-06-10
- Traffic: ~500 Mbps daily average

**Universiti Sains Malaysia (USM) Gateway:**
- Remote IP: 203.76.100.1
- Pre-shared Key: USM-UTP-PSK-Secure2024
- Local Subnet: 203.60.0.0/20
- Remote Subnet: 203.76.100.0/21
- Established: 2023-08-15
- Traffic: ~200 Mbps daily average

## Emergency VPN Access

**Disaster Recovery VPN:**
- Backup Gateway IP: 203.60.5.25
- Activation: Manual or automatic (if primary/secondary down >30 min)
- Credentials: Stored in sealed envelope in Server Room 101
- Last Tested: 2024-03-12
- Key Backup Location: /backup/vpn/keys/ on secure storage

**Emergency Admin Portal:**
- URL: https://emergency-vpn.utp.edu.my
- Username: emergency_admin
- Password: EmergencyAccess#2024$UTP
- Valid from: Any IP address during DR activation

## VPN Monitoring & Logs

**VPN Connection Logs Location:**
```
Primary: /var/log/vpn/asa5585-01.log
Secondary: /var/log/vpn/asa5585-02.log
Syslog Server: 203.61.5.10:514
Retention: 90 days
Archive: /backup/vpn-logs/
```

**Active Connections Query:**
```
SSH to 203.60.5.20
username: monitoring
password: MonPass#2024UTP

Command: show vpn-sessiondb detail
Shows all active VPN sessions with user info and data usage
```

## Recent VPN Access Incidents

- **2024-03-10:** Brute force attempt on admin VPN account (IP: 210.x.x.x), blocked after 5 attempts
- **2024-02-28:** VPN session limit exceeded for research user account - reset by Hafiz
- **2024-02-15:** PSK update completed for all site-to-site connections
- **2024-01-20:** Faculty VPN client version update deployed to 450+ users

## Maintenance Schedule

- Monthly: VPN concentrator firmware updates (2nd Tuesday)
- Quarterly: RADIUS server replication sync check
- Bi-annual: VPN PSK rotation and client profile distribution
- Annual: Full VPN infrastructure security audit
