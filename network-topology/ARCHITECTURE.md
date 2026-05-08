# UTP Network Topology Documentation

## Main Campus Network Architecture

```mermaid
graph TB
    subgraph "Internet Gateway"
        ISP["ISP Connection<br/>Bandwidth: 1Gbps<br/>Provider: TM Unifi Business"]
    end
    
    subgraph "Core Infrastructure"
        FW1["Firewall-Primary<br/>192.168.254.1<br/>Fortigate 3200D"]
        FW2["Firewall-Secondary<br/>192.168.254.2<br/>Fortigate 3200D<br/>HA Mode"]
    end
    
    subgraph "Distribution Layer"
        SW-CORE1["Core Switch-01<br/>Cisco Catalyst 6509<br/>203.60.0.1"]
        SW-CORE2["Core Switch-02<br/>Cisco Catalyst 6509<br/>203.60.0.2"]
    end
    
    subgraph "Access Layer - Academic"
        AC-A1["Access A1<br/>Cisco 2960-X<br/>Bldg A: Classrooms"]
        AC-A2["Access A2<br/>Cisco 2960-X<br/>Bldg A: Labs"]
        AC-B["Access B<br/>Cisco 2960-X<br/>Bldg B: Engineering"]
    end
    
    subgraph "Access Layer - Admin"
        AC-ADM["Admin Access<br/>Cisco 2960-X<br/>Admin Block"]
    end
    
    subgraph "Data Center"
        DC-SW["DC Core Switch<br/>Cisco Nexus 5596<br/>203.61.0.1"]
        ESX1["ESXi Host 1<br/>Dell R730<br/>203.61.1.10"]
        ESX2["ESXi Host 2<br/>Dell R730<br/>203.61.1.11"]
        SAN["SAN Storage<br/>Dell EMC Unity<br/>203.61.2.10"]
    end
    
    ISP --> FW1
    ISP --> FW2
    FW1 --> SW-CORE1
    FW2 --> SW-CORE2
    SW-CORE1 --> SW-CORE2
    
    SW-CORE1 --> AC-A1
    SW-CORE1 --> AC-A2
    SW-CORE1 --> AC-B
    SW-CORE1 --> AC-ADM
    
    SW-CORE2 --> DC-SW
    DC-SW --> ESX1
    DC-SW --> ESX2
    DC-SW --> SAN
```

## VLAN Distribution

| VLAN | Name | Subnet | Gateway | Purpose |
|------|------|--------|---------|---------|
| 1 | Management | 203.60.0.0/24 | 203.60.0.254 | Network infrastructure mgmt |
| 10 | Academic | 203.60.10.0/23 | 203.60.10.254 | Student and faculty access |
| 20 | Faculty | 203.60.20.0/24 | 203.60.20.254 | Faculty offices and research |
| 30 | Research | 203.60.30.0/23 | 203.60.30.254 | Research labs and projects |
| 40 | Guest | 203.60.40.0/24 | 203.60.40.254 | Guest wireless access |
| 50 | Servers | 203.60.50.0/24 | 203.60.50.254 | Production servers |
| 60 | Printers | 203.60.60.0/25 | 203.60.60.254 | Printer and imaging devices |
| 70 | IP Phones | 203.60.70.0/25 | 203.60.70.254 | VoIP infrastructure |
| 100 | DC-Management | 203.61.0.0/24 | 203.61.0.254 | Data center access |
| 110 | VMware-VSAN | 203.61.1.0/24 | 203.61.1.254 | Virtual machine cluster |
| 120 | SAN-Data | 203.61.2.0/24 | 203.61.2.254 | Storage area network |

## Network Security Zones

```mermaid
graph LR
    subgraph "DMZ"
        WEB["Web Servers<br/>203.60.200.10-20"]
        MAIL["Mail Server<br/>203.60.200.30"]
        DNS["DNS Servers<br/>203.60.200.40-41"]
    end
    
    subgraph "Internal Network"
        AC["Academic<br/>203.60.10.0/23"]
        FAC["Faculty<br/>203.60.20.0/24"]
        RES["Research<br/>203.60.30.0/23"]
    end
    
    subgraph "Protected - Data Center"
        DB["Databases<br/>203.61.3.0/24"]
        BACKUP["Backup Systems<br/>203.61.4.0/24"]
    end
    
    subgraph "Restricted - Management"
        MGMT["Infra Management<br/>192.168.100.0/24"]
        ADM["Admin Access<br/>192.168.101.0/24"]
    end
    
    FW["Firewall"]
    
    FW --> DMZ
    FW --> AC
    FW --> FAC
    FW --> RES
    AC -.->|Limited Access| DB
    DB -.->|Read-Only| BACKUP
```

## Wireless Network Layout

**SSID Configurations:**
- **UTP-Campus:** 802.1X Enterprise (PEAP-MSCHAPv2), WPA3, VLANs 10/20/30
- **UTP-Guest:** Open with portal, VLAN 40, rate-limited to 10Mbps per user
- **UTP-Research:** 802.1X Enterprise, WPA3, VLAN 30 isolated
- **UTP-Admin:** 802.1X Enterprise, WPA3, VLAN 100, restricted MAC addresses

**Access Points:**
- Cisco Meraki MR53 (x45 units) - distributed across campus
- Cisco Meraki MR33 (x20 units) - research labs
- Management IP: 192.168.110.0/24

## Remote Access Infrastructure

```mermaid
graph TB
    USER["Remote Users"]
    
    subgraph "VPN Gateway"
        VPN1["VPN Concentrator 1<br/>203.60.5.20<br/>Cisco ASA 5585-X"]
        VPN2["VPN Concentrator 2<br/>203.60.5.21<br/>Cisco ASA 5585-X<br/>Active-Standby"]
    end
    
    subgraph "VPN Clients"
        CLIENT1["AnyConnect Clients"]
        CLIENT2["Site-to-Site IPSec"]
    end
    
    subgraph "Internal Resources"
        DC["Data Center"]
        MAIL["Email System"]
        FILE["File Servers"]
        PRINT["Printers"]
    end
    
    USER --> VPN1
    USER --> VPN2
    VPN1 --> DC
    VPN1 --> MAIL
    VPN1 --> FILE
    VPN2 --> PRINT
```

**VPN Settings:**
- Protocol: Cisco AnyConnect IPSec/SSL
- Encryption: AES-256
- Authentication: RADIUS (203.60.3.20, 203.60.3.21)
- Split tunneling: DISABLED
- IP Pool: 192.168.200.0/24 - 192.168.210.0/24

## Critical Infrastructure Summary

| Device | IP Address | Model | Location | Status |
|--------|-----------|-------|----------|--------|
| Firewall Primary | 203.60.254.1 | Fortigate 3200D | Networking Rm 1 | Active |
| Firewall Secondary | 203.60.254.2 | Fortigate 3200D | Networking Rm 2 | Standby |
| Core Switch 1 | 203.60.0.1 | Cisco Cat 6509 | MDF - Floor 3 | Active |
| Core Switch 2 | 203.60.0.2 | Cisco Cat 6509 | MDF - Floor 3 | Active |
| DC Core Switch | 203.61.0.1 | Cisco Nexus 5596 | DC Room 101 | Active |
| Primary DNS | 203.60.3.5 | Bind 9.14 | DC Room 101 | Active |
| Secondary DNS | 203.60.3.6 | Bind 9.14 | DC Room 102 | Active |
| NTP Server | 203.60.3.10 | Chrony/NTP | DC Room 101 | Active |

## Access Control List (Sample)

**Firewall ACL - Internet Inbound:**
```
- Allow 203.60.200.10 (Web Server) Port 80, 443 from any
- Allow 203.60.200.30 (Mail) Port 25, 587, 993 from any
- Allow 203.60.200.40-41 (DNS) Port 53 from any
- Deny all other inbound traffic
```

**VLAN Access Control:**
- Academic VLAN (10) can reach: Servers (50), Printers (60), Guest (40)
- Faculty VLAN (20) can reach: All academic + Servers + Research (30)
- Research VLAN (30) has dedicated path to SAN and backup
- Guest VLAN (40) restricted to internet only, no internal access
