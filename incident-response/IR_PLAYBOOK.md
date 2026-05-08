# UTP Network Incident Response Playbook

**Document Owner:** Hafiz Bin Abdul Rahman (IT Infrastructure Support)  
**Last Updated:** March 2024  
**Classification:** INTERNAL USE ONLY  
**Distribution:** IT Infrastructure Team Only

---

## Incident Severity Levels

| Level | Response Time | Impact | Examples |
|-------|---|--------|----------|
| **Critical** | 0-15 min | Campus-wide outage | Core network down, internet outage |
| **High** | 15-60 min | Multiple buildings/departments affected | Building network down, DNS failure |
| **Medium** | 1-4 hours | Single building or service impacted | VLAN isolation, Switch failure |
| **Low** | Next business day | Individual user or non-critical service | Single user connectivity, printer issues |

---

## Incident Response Team

**24/7 Emergency Contact:**
- Hafiz Bin Abdul Rahman (Primary): hafiz.rahman@utp.edu.my / +60-17-XX-XX-XXX
- Infrastructure Team Lead: mr.low@utp.edu.my / +60-19-XX-XX-XXX
- Secondary Contact: IT-Help@utp.edu.my

**Emergency Escalation:**
- Head of Digital Department: Mr. Low Kang Sheng
- CIO/IT Director: Dr. Azmi (Dr.azmi@utp.edu.my)

---

## PLAYBOOK 1: Core Network Outage (Campus-Wide)

### Initial Response (0-5 minutes)

1. **Verify the incident:**
   ```bash
   ping 203.60.0.1        # Core Switch 1
   ping 203.60.0.2        # Core Switch 2
   ping 203.60.254.1      # Firewall Primary
   ping 8.8.8.8           # External connectivity
   ```

2. **Check firewall HA status:**
   ```
   SSH to 203.60.254.1
   Username: monitoring | Password: MonitorPass#FW2024UTP
   Command: get system ha status
   ```

3. **Verify ISP connectivity:**
   - Check if ISP link lights are on
   - Verify BGP session status
   - Check BGP route count

### Diagnostic Phase (5-15 minutes)

**If Core Switches are down:**
```bash
# Check switch reachability via out-of-band management
ping 192.168.100.1     # Management network gateway

# Access console port on unresponsive switch
# Serial connection: 9600 baud, 8N1
# Connect to ILO/IPMI for remote console access
```

**If Firewall is down:**
```
SSH to secondary firewall: 203.60.254.2
Username: monitoring | Password: MonitorPass#FW2024UTP

# Check HA heartbeat
get system ha status

# Verify interfaces
get system interface
```

### Recovery Steps

**Option A: Firewall Failover**
1. Secondary firewall should automatically take over
2. Verify traffic passing through 203.60.254.2
3. Check if primary firewall can be brought back online
   ```
   connect to console of primary firewall
   reboot
   # Monitor recovery for 10 minutes
   ```

**Option B: Core Switch Recovery**
1. Power cycle unresponsive switch (check power supplies first)
2. Allow 5 minutes for boot
3. Monitor device LED status and syslog output
4. Verify VLAN configurations are intact after boot

**Option C: ISP Link Failure**
1. Failover to secondary ISP uplink automatically (already configured)
2. Check secondary uplink status (port2 on firewall)
3. Contact ISP to investigate primary link
4. DO NOT attempt manual failover unless secondary also fails

### Post-Incident (30+ minutes)

- [ ] Document incident start/end time
- [ ] Document root cause
- [ ] Check for data loss or corruption
- [ ] Verify all services are back online
- [ ] Send status update to stakeholders
- [ ] Schedule post-mortem meeting within 24 hours

---

## PLAYBOOK 2: VPN Gateway Failure

### Indicators
- Remote users cannot connect to VPN
- 203.60.5.20 or 203.60.5.21 unresponsive
- VPN connection timeouts

### Quick Checks

```bash
# Test VPN gateway connectivity
ping 203.60.5.20    # Primary
ping 203.60.5.21    # Secondary

# SSH to backup gateway (if primary down)
ssh monitoring@203.60.5.21
username: monitoring
password: VPNMon#2024UTP

# Check active sessions
show vpn-sessiondb detail | include User

# Check ASA resources
show cpu load
show memory summary
```

### Emergency Access (If VPN completely down)

**Alternate VPN Gateway (Disaster Recovery):**
- IP: 203.60.5.25
- Status: Standby only
- Activation: Manual or auto (if primary/secondary down 30+ min)
- Access credentials in sealed envelope - Server Room 101

**To activate emergency VPN:**
1. Contact Head of Infrastructure (Mr. Low)
2. Get emergency VPN key from sealed storage
3. SSH to 203.60.5.25 and activate licenses
   ```
   ssh admin@203.60.5.25
   configure terminal
   license registration key "EMERGENCY-KEY-2024"
   write memory
   ```

### Recovery Procedure

**If Primary VPN Down:**
1. Verify secondary is operating correctly
2. Update DNS record to point backup-vpn.utp.edu.my to 203.60.5.21
3. Notify remote users of temporary gateway change
4. Investigate primary gateway
   ```
   # Check system logs
   ssh admin@203.60.5.20
   show logging
   
   # Check memory/CPU
   show processes cpu
   show memory summary
   
   # Reboot if necessary
   reboot
   ```

---

## PLAYBOOK 3: DNS Service Failure

### Symptoms
- Users cannot resolve domain names
- External DNS queries timeout
- Email delivery fails

### Verification

```bash
# Test DNS servers directly
nslookup utp.edu.my 203.60.3.5    # Primary
nslookup utp.edu.my 203.60.3.6    # Secondary

# Check BIND service
ssh dnsadmin@203.60.3.5
sudo systemctl status bind9

# Check zone transfer
dig @203.60.3.5 utp.edu.my AXFR
```

### Recovery Steps

**If Primary DNS Down:**
1. Secondary should automatically answer queries
2. Update DNS settings if clients point to primary only
3. Investigate primary:
   ```
   ssh dnsadmin@203.60.3.5
   sudo systemctl restart bind9
   sudo tail -f /var/log/bind/named.log
   ```

**If Both DNS Servers Down:**
1. Activate tertiary DNS server (203.60.3.21)
   ```
   ssh dnsadmin@203.60.3.21
   sudo systemctl start bind9
   # Monitor: sudo tail -f /var/log/bind/named.log
   ```

2. Force zone transfer:
   ```
   rndc reload
   ```

3. Update firewall rules to allow queries to tertiary server
   ```
   SSH to 203.60.254.1 (firewall)
   Edit policy allowing DNS on port 53 to include 203.60.3.21
   ```

---

## PLAYBOOK 4: Data Center Network Isolation

### Symptoms
- VMs cannot communicate with storage
- Database connectivity lost
- Backup failures

### Check DC Network Status

```bash
# Verify DC Core Switch reachability
ping 203.61.0.1

# Check ESXi hosts
ping 203.61.1.10    # ESXi Host 1
ping 203.61.1.11    # ESXi Host 2

# Check SAN connectivity
ping 203.61.2.10    # Dell EMC Unity SAN
```

### Recovery Steps

1. **Verify DC switch connectivity to core:**
   ```
   SSH to DC Core Switch (203.61.0.1)
   show interfaces status
   show cdp neighbors
   ```

2. **Check fiber optic links:**
   - Look for LED status on switch ports
   - Check SFP transceivers for damage
   - Verify cable connections

3. **Force HA failover if needed:**
   ```
   # On primary ESXi host
   /etc/vmware/hostd restart
   
   # Monitor vSAN cluster
   show cluster status
   ```

4. **SAN Recovery:**
   ```
   # Check SAN connectivity
   ssh admin@203.61.2.10
   # Dell EMC Unity CLI commands
   connection show
   pool show
   ```

---

## PLAYBOOK 5: DDoS/Security Incident

### Detection

**Signs of DDoS Attack:**
- Unusual traffic patterns from single IP/subnet
- Firewall CPU/memory spikes
- Slow network response
- Legitimate traffic getting dropped

### Immediate Mitigation

```bash
# Access firewall
ssh monitoring@203.60.254.1
password: MonitorPass#FW2024UTP

# Check DDoS statistics
show ddos-policy statistics

# Enable DDoS protection if not active
configure
set dpi-engine enable
set ddos-policy enable
end
```

### Firewall Rate Limiting

```
Edit firewall policies targeting traffic from attack source:
- Add traffic shaping
- Limit connections per IP
- Enable connection limits
```

### BGP Blackhole Route (Nuclear Option)

```bash
# If attack is overwhelming ISP link
# Announce blackhole route to ISP via BGP

SSH to 203.60.254.1 (firewall)
configure
set route 0.0.0.0 0.0.0.0 (attacking-IP/32) blackhole
end
```

### Incident Logging

- Export firewall logs: `/backup/incident/ddos_logs_$(date +%s).tar.gz`
- Save PCAP files from affected interfaces
- Document timeline: when attack started, when mitigations applied, when resolved

---

## Emergency Contact Tree

```
Incident Detected
    ↓
Hafiz (Primary Response) ☎️ +60-17-XX-XX-XXX
    ↓ (escalate if critical)
Mr. Low (Infrastructure Lead) ☎️ +60-19-XX-XX-XXX
    ↓ (escalate if campus-wide impact)
Dr. Azmi (CIO) ☎️ +60-10-XX-XX-XXX
    ↓ (escalate if >2 hour outage)
IT Director → Campus Management → Rector
```

---

## Critical Device Out-of-Band Access

**Physical Access (Last Resort):**
- Console cables stored in Server Room 101, Cabinet A2
- Serial connection parameters: 9600 baud, 8N1
- IPMI/ILO credentials:
  - Username: `ipmiuser`
  - Password: `IPMI#Secure2024UTP`

**Secondary Access Points:**
- Data Center Serial Console Server: 192.168.100.100:9001 (FW1), 9002 (FW2), etc.
- Credentials: Same as IPMI

---

## Documentation Requirements Post-Incident

1. **Incident Report Template:**
   - Time detected / Time resolved (Calculate downtime)
   - Root cause analysis
   - Immediate actions taken
   - Preventive measures for future
   - Lessons learned

2. **Evidence Collection:**
   - Firewall logs
   - Switch syslog
   - Performance baselines
   - Screenshots/photos

3. **Notification Timeline:**
   - Who was notified and when
   - What information was shared
   - Updates provided to stakeholders

---

## Additional Resources

- Network Architecture Diagram: `network-topology/ARCHITECTURE.md`
- Device Credentials: Stored in secure credential manager (not in this document)
- Maintenance Windows: 2nd Tuesday of month, 10 PM - 12 AM (MYT)
- Change Control Board: Meets every Thursday, 2 PM

---

**DOCUMENT CONTROL:**
- Version: 2.1
- Last Review: March 2024
- Next Review: September 2024
- Classification: INTERNAL - DO NOT SHARE
