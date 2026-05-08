#!/usr/bin/env python3
"""
UTP Network Health Monitor
Automated monitoring script for critical infrastructure
Created: Hafiz - IT Infrastructure Support
Last Modified: 2024-03-15

WARNING: This script contains credentials and should NOT be shared publicly
"""

import requests
import paramiko
import json
import time
import smtplib
from datetime import datetime
from requests.auth import HTTPBasicAuth
from email.mime.text import MIMEText
from email.mime.multipart import MIMEMultipart

# ============================================
# CONFIGURATION - DO NOT SHARE
# ============================================

FIREWALL_CREDENTIALS = {
    'primary': {
        'host': '203.60.254.1',
        'username': 'monitoring',
        'password': 'MonitorPass#FW2024UTP'
    },
    'secondary': {
        'host': '203.60.254.2',
        'username': 'monitoring',
        'password': 'MonitorPass#FW2024UTP'
    }
}

SWITCH_CREDENTIALS = {
    'core1': {
        'host': '203.60.0.1',
        'username': 'netadmin',
        'password': 'CoreSwitch@2024UTP',
        'secret': 'EnableSecret#Core01'
    },
    'core2': {
        'host': '203.60.0.2',
        'username': 'netadmin',
        'password': 'CoreSwitch@2024UTP',
        'secret': 'EnableSecret#Core02'
    }
}

SNMP_CONFIG = {
    'community': 'UTP-SNMP-RO-2024',
    'version': 2,
    'timeout': 5
}

EMAIL_CONFIG = {
    'smtp_server': 'mail.utp.edu.my',
    'smtp_port': 587,
    'sender': 'network-monitor@utp.edu.my',
    'password': 'MailPass#Monitor2024',
    'recipients': [
        'hafiz.rahman@utp.edu.my',
        'it-infrastructure@utp.edu.my',
        'mr.low@utp.edu.my'
    ]
}

MONITORING_THRESHOLDS = {
    'cpu_threshold': 80,
    'memory_threshold': 85,
    'interface_errors': 100,
    'packet_loss_threshold': 5.0,
    'latency_threshold': 100  # ms
}

# ============================================
# FIREWALL MONITORING
# ============================================

def check_firewall_ha_status():
    """Check HA status between primary and secondary firewall"""
    try:
        url = f"https://{FIREWALL_CREDENTIALS['primary']['host']}/api/v2/monitor/system/ha-status"
        auth = HTTPBasicAuth(
            FIREWALL_CREDENTIALS['primary']['username'],
            FIREWALL_CREDENTIALS['primary']['password']
        )
        
        response = requests.get(url, auth=auth, verify=False, timeout=10)
        data = response.json()
        
        ha_status = {
            'primary_status': data.get('results', {}).get('master_serial'),
            'secondary_status': data.get('results', {}).get('slave_serial'),
            'ha_mode': 'Active-Active' if data.get('results', {}).get('ha_mode') == 'a-a' else 'Active-Passive',
            'sync_status': data.get('results', {}).get('sync_status'),
            'primary_uptime': data.get('results', {}).get('master_uptime'),
            'secondary_uptime': data.get('results', {}).get('slave_uptime')
        }
        
        return ha_status
    except Exception as e:
        return {'error': str(e), 'status': 'FAILED'}

def check_firewall_policies():
    """Verify firewall policy counts and status"""
    try:
        url = f"https://{FIREWALL_CREDENTIALS['primary']['host']}/api/v2/cmdb/firewall/policy"
        auth = HTTPBasicAuth(
            FIREWALL_CREDENTIALS['primary']['username'],
            FIREWALL_CREDENTIALS['primary']['password']
        )
        
        response = requests.get(url, auth=auth, verify=False, timeout=10)
        policies = response.json()
        
        policy_count = len(policies.get('results', []))
        disabled_policies = sum(1 for p in policies.get('results', []) if p.get('status') == 'disable')
        
        return {
            'total_policies': policy_count,
            'enabled_policies': policy_count - disabled_policies,
            'disabled_policies': disabled_policies
        }
    except Exception as e:
        return {'error': str(e)}

# ============================================
# SWITCH MONITORING
# ============================================

def get_switch_cpu_memory(host, username, password, secret):
    """SSH into Cisco switch and get CPU/Memory utilization"""
    try:
        ssh = paramiko.SSHClient()
        ssh.set_missing_host_key_policy(paramiko.AutoAddPolicy())
        ssh.connect(host, username=username, password=password, timeout=15)
        
        # Enter enable mode
        channel = ssh.invoke_shell()
        channel.send("enable\n")
        time.sleep(0.5)
        channel.send(f"{secret}\n")
        time.sleep(0.5)
        
        # Get CPU utilization
        channel.send("show processes cpu | include CPU utilization\n")
        time.sleep(1)
        output = channel.recv(1024).decode()
        
        # Get Memory utilization
        channel.send("show processes memory | include Total\n")
        time.sleep(1)
        mem_output = channel.recv(1024).decode()
        
        ssh.close()
        
        return {
            'host': host,
            'cpu_output': output,
            'memory_output': mem_output
        }
    except Exception as e:
        return {'error': str(e), 'host': host}

# ============================================
# VPN MONITORING
# ============================================

def check_vpn_sessions():
    """Query VPN concentrator for active sessions"""
    try:
        # SSH to VPN gateway
        ssh = paramiko.SSHClient()
        ssh.set_missing_host_key_policy(paramiko.AutoAddPolicy())
        ssh.connect('203.60.5.20', username='monitoring', password='VPNMon#2024UTP', timeout=15)
        
        channel = ssh.invoke_shell()
        channel.send("show vpn-sessiondb detail\n")
        time.sleep(2)
        
        output = channel.recv(4096).decode()
        
        # Parse active session count
        session_count = output.count('Session ID')
        
        ssh.close()
        
        return {
            'vpn_gateway': '203.60.5.20',
            'active_sessions': session_count,
            'timestamp': datetime.now().isoformat()
        }
    except Exception as e:
        return {'error': str(e)}

# ============================================
# NETWORK HEALTH CHECK
# ============================================

def ping_critical_hosts():
    """Ping critical infrastructure hosts"""
    critical_hosts = {
        'Primary_Firewall': '203.60.254.1',
        'Secondary_Firewall': '203.60.254.2',
        'Core_Switch_1': '203.60.0.1',
        'Core_Switch_2': '203.60.0.2',
        'Primary_DNS': '203.60.3.5',
        'Secondary_DNS': '203.60.3.6',
        'Mail_Server': '203.60.5.10',
        'VPN_Gateway_1': '203.60.5.20',
        'VPN_Gateway_2': '203.60.5.21',
        'DC_Core': '203.61.0.1',
        'ESXi_Host_1': '203.61.1.10',
        'ESXi_Host_2': '203.61.1.11'
    }
    
    results = {}
    for name, ip in critical_hosts.items():
        try:
            response = os.system(f"ping -c 1 -W 2 {ip} > /dev/null 2>&1")
            results[name] = 'UP' if response == 0 else 'DOWN'
        except:
            results[name] = 'UNKNOWN'
    
    return results

# ============================================
# ALERT SYSTEM
# ============================================

def send_alert_email(subject, body, severity='CRITICAL'):
    """Send alert email to infrastructure team"""
    try:
        msg = MIMEMultipart()
        msg['From'] = EMAIL_CONFIG['sender']
        msg['To'] = ', '.join(EMAIL_CONFIG['recipients'])
        msg['Subject'] = f"[{severity}] {subject}"
        
        email_body = f"""
        ALERT TIMESTAMP: {datetime.now()}
        SEVERITY: {severity}
        
        {body}
        
        ---
        This is an automated alert from UTP Network Monitor
        """
        
        msg.attach(MIMEText(email_body, 'plain'))
        
        server = smtplib.SMTP(EMAIL_CONFIG['smtp_server'], EMAIL_CONFIG['smtp_port'])
        server.starttls()
        server.login(EMAIL_CONFIG['sender'], EMAIL_CONFIG['password'])
        server.send_message(msg)
        server.quit()
        
        return True
    except Exception as e:
        print(f"Failed to send alert: {e}")
        return False

# ============================================
# MAIN MONITORING LOOP
# ============================================

def run_monitoring():
    """Main monitoring routine"""
    print(f"[{datetime.now()}] Starting UTP Network Monitoring")
    
    # Check firewall HA status
    print("Checking Firewall HA Status...")
    ha_status = check_firewall_ha_status()
    print(json.dumps(ha_status, indent=2))
    
    # Check VPN sessions
    print("\nChecking VPN Sessions...")
    vpn_status = check_vpn_sessions()
    print(json.dumps(vpn_status, indent=2))
    
    # Ping critical hosts
    print("\nPinging Critical Hosts...")
    ping_results = ping_critical_hosts()
    for host, status in ping_results.items():
        if status == 'DOWN':
            print(f"  [ALERT] {host}: {status}")
            send_alert_email(f"{host} is DOWN", f"{host} is not responding to ping")
        else:
            print(f"  {host}: {status}")
    
    print(f"\n[{datetime.now()}] Monitoring cycle complete")

if __name__ == "__main__":
    try:
        while True:
            run_monitoring()
            time.sleep(300)  # Run every 5 minutes
    except KeyboardInterrupt:
        print("\nMonitoring stopped by user")
