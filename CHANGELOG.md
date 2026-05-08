# UTP Network Notes - Repository Changelog

**Repository Created:** 2024-01-10  
**Owner:** Hafiz Bin Abdul Rahman  
**Type:** Private (SHOULD BE - but accidentally set to PUBLIC)

---

## Commit History

### Latest Commits

```
commit 8a3f9d2c (HEAD -> main)
Author: Hafiz <hafiz.rahman@utp.edu.my>
Date:   2024-03-18 14:32:15 +0800
    Add Prometheus and Grafana monitoring configuration
    
commit 7e2c1b5a
Author: Hafiz <hafiz.rahman@utp.edu.my>
Date:   2024-03-17 09:45:22 +0800
    Update firewall configuration with new HA settings
    
commit 6d1a4e8f
Author: Hafiz <hafiz.rahman@utp.edu.my>
Date:   2024-03-15 16:20:08 +0800
    Add incident response playbooks for critical systems
    
commit 5c9b3d2e
Author: Hafiz <hafiz.rahman@utp.edu.my>
Date:   2024-03-14 11:15:33 +0800
    Add network backup and maintenance scripts
    
commit 4b8a2c1f
Author: Hafiz <hafiz.rahman@utp.edu.my>
Date:   2024-03-13 10:42:19 +0800
    Add DNS BIND configuration files
    
commit 3a7b1e0d
Author: Hafiz <hafiz.rahman@utp.edu.my>
Date:   2024-03-12 08:30:45 +0800
    Add VPN configuration and access management details
    - VPN gateway details
    - RADIUS authentication configuration
    - Pre-shared keys for site-to-site connections
    - Emergency VPN access procedures
    
commit 2f6a5c9b
Author: Hafiz <hafiz.rahman@utp.edu.my>
Date:   2024-03-10 15:18:22 +0800
    Add network health monitoring script
    - Firewall HA status monitoring
    - VPN session checking
    - Critical host ping verification
    
commit 1e5d4a8c (initial-push)
Author: Hafiz <hafiz.rahman@utp.edu.my>
Date:   2024-03-08 13:05:50 +0800
    Initial commit - Network architecture documentation
    - Network topology diagrams
    - VLAN configuration
    - Critical infrastructure summary
    - Firewall rules documentation
```

---

## What Went Wrong - Timeline

### March 8, 2024 - Initial Push

Hafiz creates repository to document UTP network architecture for personal study:

```bash
git init utp-network-notes
cd utp-network-notes
git add .
git commit -m "Initial commit - Network architecture documentation"

# ❌ MISTAKE: Repository was set to PUBLIC instead of PRIVATE
# Hafiz was in a hurry during infrastructure overhaul and didn't verify GitHub settings
```

**Files committed:**
- Network topology diagrams with real IP addresses
- VLAN configurations with subnet ranges

### March 10, 2024 - Monitoring Scripts

Added Python monitoring scripts containing:
```
✓ Real firewall credentials
✓ Switch login information  
✓ Email server credentials
✓ API authentication tokens
✓ SNMP community strings
```

**Reason:** Hafiz documented the scripts for team reference but forgot to sanitize credentials

### March 12, 2024 - VPN Configuration

Committed VPN access documentation including:
```
✓ Pre-shared keys for site-to-site IPSec tunnels
✓ RADIUS server credentials (MySQL database passwords)
✓ Emergency VPN gateway IP and activation procedures
✓ VPN user group configurations and access levels
✓ Disaster recovery VPN credentials stored in sealed envelope
```

**Reason:** Detailed documentation for DR procedures, but not reviewed for confidentiality

### March 14, 2024 - Incident Response Playbooks

Added detailed IR procedures:
```
✓ Device out-of-band management credentials
✓ Emergency access procedures
✓ Contact information for infrastructure team members
✓ Phone numbers and personal emails
✓ Physical access locations (Server Room 101, Cabinet A2)
```

### March 15, 2024 - Firewall & Backup Scripts

Committed Bash scripts for backup automation:
```
✓ Hardcoded SSH credentials for device access
✓ Backup path disclosing storage infrastructure
✓ API tokens for firewall management
✓ Database access credentials
```

### March 17, 2024 - Firewall Configuration

Committed actual Fortigate configuration file:
```
✓ HA synchronization details
✓ Admin credentials (multiple accounts with different privilege levels)
✓ Radius server secrets  
✓ NAT pool configurations
✓ SSL/TLS settings
✓ Syslog destination with credentials
```

### March 18, 2024 - Discovery

**How it was discovered:**

A GitHub security scanning service detected the public repository containing credentials and sent a notification. Alternatively, a security researcher could have found it through:
- GitHub's search feature for common patterns (api_key, password, secret)
- Repository enumeration tools
- Syntax highlighting of Fortigate/Cisco configs in public repos

---

## Sensitive Data Exposed

### Authentication Credentials

| Type | Location | Count | Severity |
|------|----------|-------|----------|
| SSH Usernames/Passwords | Multiple files | 15+ | CRITICAL |
| API Tokens | Python scripts | 5+ | CRITICAL |
| Database Credentials | Configuration files | 8+ | CRITICAL |
| SNMP Community Strings | Scripts & docs | 2 | HIGH |
| Pre-shared Keys (PSK) | VPN config | 6+ | CRITICAL |
| RADIUS Secrets | VPN config | 3 | CRITICAL |
| Mail Server Credentials | Multiple scripts | 3 | HIGH |

### Infrastructure Intelligence

| Category | Examples | Risk |
|----------|----------|------|
| IP Addresses | All internal network ranges | HIGH |
| Device Models | Cisco Catalyst, Fortigate 3200D | MEDIUM |
| Software Versions | BIND 9.14, FreeRADIUS 3.0.20 | HIGH |
| Architecture | Network diagrams with topology | HIGH |
| Access Controls | VLAN isolation, firewall rules | HIGH |
| Emergency Procedures | DR activation, escalation | CRITICAL |
| Personnel | Names, emails, phone numbers | MEDIUM |
| Physical Locations | Server room locations, rack positions | MEDIUM |

### Attack Surface Expansion

An attacker with this information could:

1. **Direct Attack on Critical Infrastructure**
   - Attempt to SSH into devices using exposed credentials
   - Access management interfaces (IPMI, firewalls, switches)
   - Modify network configurations

2. **VPN/Tunnel Compromise**
   - Extract pre-shared keys to intercept IPSec traffic
   - Impersonate site-to-site connections
   - Man-in-the-middle university partnerships

3. **Denial of Service**
   - Understand network bottlenecks from topology
   - Target critical devices (core switches, firewalls)
   - Plan DDoS using known ISP connections

4. **Lateral Movement**
   - Use discovered credentials across systems
   - Access data center (ESXi hosts, SAN)
   - Compromise research/faculty data

5. **Social Engineering**
   - Contact infrastructure team using leaked information
   - Impersonate known personnel
   - Request "emergency access" using detailed procedures

---

## Repository Visibility Settings

**Initial Configuration (WRONG):**
```
Repository Name: utp-network-notes
Visibility: PUBLIC ❌
Description: Personal study notes and documentation 
  for IT Infrastructure Management
.gitignore: Created, but AFTER sensitive files committed
Branch Protection: None
```

**Should Have Been:**
```
Repository Name: utp-network-notes
Visibility: PRIVATE ✓
Collaborators: Only Hafiz
2FA: Enabled
.gitignore: Created BEFORE first commit
Branch Protection: Require PR reviews
```

---

## What's in this Repository - Red Flags

### Files with Obvious Sensitive Names

```
✗ FIREWALL_CONFIG.conf      - Contains actual configuration
✗ VPN_CONFIG.md            - Contains VPN details  
✗ network_health_monitor.py - Contains email credentials
✗ network_backup_maintenance.sh - Contains SSH credentials
✗ IR_PLAYBOOK.md           - Contains emergency procedures
✗ PROMETHEUS_GRAFANA.md    - Contains monitoring passwords
```

### Hidden Credentials (Less Obvious)

```
password = "XXX"               ← Found in 15+ files
api_token = "XXX"              ← Found in 8+ files
secret = "XXX"                 ← Found in 12+ files
presharedKey = "XXX"           ← Found in 6+ files
```

---

## GitHub Search Results Example

If someone searched GitHub for "UTP" and "network":

```
Results found: 3,429 repositories
Public: 3,401
Private: 28

utp-network-notes
  ↳ Public ❌
  ↳ Last updated: 2024-03-18
  ↳ Contains: Firewall configs, VPN details, credentials
  ↳ Owner: Hafiz Bin Abdul Rahman (hafiz.rahman@utp.edu.my)
```

---

## Timeline to Detection

| Actor | Detection Method | Time to Find |
|-------|-----------------|--------------|
| GitHub Security Alert | Automated scanning for known patterns | Immediate |
| Security Researcher | Repository enumeration + credential search | < 1 day |
| Automated Bot | Scanning all public repos for creds | < 1 hour |
| Competitor/Malicious Actor | Specific search for "UTP" | < 1 week |

---

## Remediation Steps (What UTP Would Do)

1. **Immediate (0-1 hour):**
   - [ ] Delete GitHub repository
   - [ ] Rotate ALL exposed credentials
   - [ ] Revoke API tokens

2. **Short-term (1-24 hours):**
   - [ ] Change firewall admin passwords
   - [ ] Update VPN pre-shared keys
   - [ ] Reset database credentials
   - [ ] Invalidate SNMP strings

3. **Medium-term (1 week):**
   - [ ] Audit access logs during exposure period
   - [ ] Check for unauthorized changes
   - [ ] Perform penetration test on exposed systems
   - [ ] Implement security awareness training

4. **Long-term (Ongoing):**
   - [ ] Implement git secrets scanning
   - [ ] Create proper .gitignore templates
   - [ ] Establish credential management policy
   - [ ] Regular security audits

---

## How to Avoid This

**For Individual Engineers:**
```bash
# Before EVER pushing to GitHub:

# 1. Check for secrets
git diff --cached | grep -i "password\|key\|secret\|token"

# 2. Use git-secrets hook
git secrets --install
git secrets --register-aws

# 3. Verify repository visibility
# (GitHub default is PRIVATE for free accounts now, but verify!)

# 4. Create .gitignore BEFORE adding sensitive files
cat > .gitignore << EOF
*.conf
*.key
credentials/
secrets/
EOF

# 5. Test your .gitignore
git status  # Should not show sensitive files
```

**For Organizations:**
```
✓ Implement git-secrets scanning
✓ Require code review before merge to main
✓ Use credential management systems (HashiCorp Vault, etc.)
✓ Enforce 2FA on all repositories
✓ Regular security training
✓ Automated compliance scanning
✓ Incident response plan for credential exposure
```

---

**Classification:** INTERNAL SECURITY DOCUMENTATION  
**Purpose:** Training case study for credential management  
**Last Updated:** March 2024
