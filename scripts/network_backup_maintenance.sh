#!/bin/bash

################################################################################
# UTP Network Infrastructure Backup & Maintenance Script
# 
# Purpose: Automated daily backup and maintenance of critical network devices
# Created: Hafiz Bin Abdul Rahman (IT Infrastructure Support)
# Last Modified: 2024-03-15
#
# WARNING: Contains credentials and sensitive configuration paths
# DO NOT COMMIT TO PUBLIC REPOSITORIES
################################################################################

set -e

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
BACKUP_DIR="/backup/network-configs"
ARCHIVE_DIR="/archive/network-configs"
LOG_FILE="/var/log/network-maintenance.log"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
EMAIL_ADMIN="hafiz.rahman@utp.edu.my"
EMAIL_TEAM="it-infrastructure@utp.edu.my"

# Device credentials (stored separately in production)
declare -A DEVICE_CREDS=(
    [fw_primary]="203.60.254.1:admin:AdminPass#UTP2024\$Secure"
    [fw_secondary]="203.60.254.2:admin:AdminPass#UTP2024\$Secure"
    [core_sw1]="203.60.0.1:netadmin:CoreSwitch@2024UTP"
    [core_sw2]="203.60.0.2:netadmin:CoreSwitch@2024UTP"
    [dns_primary]="203.60.3.5:dnsadmin:DNSAdmin#2024UTP"
    [dns_secondary]="203.60.3.6:dnsadmin:DNSAdmin#2024UTP"
)

# SNMP Community String
SNMP_RO_COMMUNITY="UTP-SNMP-RO-2024"
SNMP_RW_COMMUNITY="UTP-SNMP-RW-2024"

################################################################################
# LOGGING FUNCTIONS
################################################################################

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} [$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} [$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} [$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

################################################################################
# FIREWALL BACKUP FUNCTIONS
################################################################################

backup_fortigate() {
    local device_name=$1
    local ip=$2
    local username=$3
    local password=$4
    
    log "Backing up Fortigate device: $device_name ($ip)"
    
    try {
        # Create backup via SSH
        sshpass -p "$password" ssh -o StrictHostKeyChecking=no \
            "$username@$ip" \
            "execute backup config tftp utp-backup-$device_name-$TIMESTAMP.conf 203.60.3.20" \
            >> "$LOG_FILE" 2>&1
        
        if [ $? -eq 0 ]; then
            log_success "Fortigate backup completed: $device_name"
            return 0
        else
            log_error "Fortigate backup failed: $device_name"
            return 1
        fi
    } catch {
        log_error "Exception during Fortigate backup: $device_name"
        return 1
    }
}

backup_fortigate_via_api() {
    local ip=$1
    local api_token=$2
    local device_name=$3
    
    log "Backing up Fortigate via API: $device_name"
    
    curl -s -k -X POST \
        "https://$ip/api/v2/monitor/system/backup/config" \
        -H "Authorization: Bearer $api_token" \
        --data-raw "{\"scope\":\"global\"}" \
        -o "$BACKUP_DIR/fortigate_${device_name}_${TIMESTAMP}.backup"
    
    if [ -f "$BACKUP_DIR/fortigate_${device_name}_${TIMESTAMP}.backup" ]; then
        log_success "Fortigate API backup: $device_name"
        return 0
    else
        log_error "Fortigate API backup failed: $device_name"
        return 1
    fi
}

################################################################################
# CISCO SWITCH BACKUP FUNCTIONS
################################################################################

backup_cisco_running_config() {
    local device_name=$1
    local ip=$2
    local username=$3
    local password=$4
    local enable_secret=$5
    
    log "Backing up Cisco device: $device_name ($ip)"
    
    # Create expect script for interactive SSH session
    expect << EOF
        set timeout 30
        
        spawn ssh -o StrictHostKeyChecking=no "$username@$ip"
        expect "Password:"
        send "$password\r"
        expect "$device_name>"
        
        send "enable\r"
        expect "Password:"
        send "$enable_secret\r"
        expect "$device_name#"
        
        send "copy running-config tftp\r"
        expect "Address or name of remote host"
        send "203.60.3.20\r"
        expect "Destination filename"
        send "cisco_${device_name}_${TIMESTAMP}.conf\r"
        expect "bytes copied in"
        
        send "exit\r"
EOF

    if [ $? -eq 0 ]; then
        log_success "Cisco backup completed: $device_name"
        return 0
    else
        log_error "Cisco backup failed: $device_name"
        return 1
    fi
}

################################################################################
# DNS CONFIGURATION BACKUP
################################################################################

backup_dns_zones() {
    log "Backing up DNS zone files"
    
    local dns_primary="203.60.3.5"
    local dns_user="dnsadmin"
    local dns_pass="DNSAdmin#2024UTP"
    
    sshpass -p "$dns_pass" scp -r -o StrictHostKeyChecking=no \
        "$dns_user@$dns_primary:/var/lib/bind/db.*" \
        "$BACKUP_DIR/dns_zones_$TIMESTAMP/" 2>/dev/null
    
    if [ -d "$BACKUP_DIR/dns_zones_$TIMESTAMP/" ]; then
        log_success "DNS zones backup completed"
        return 0
    else
        log_error "DNS zones backup failed"
        return 1
    fi
}

################################################################################
# FIREWALL RULE EXTRACTION
################################################################################

extract_firewall_rules() {
    log "Extracting firewall rules for documentation"
    
    local fw_ip="203.60.254.1"
    local username="monitoring"
    local password="MonitorPass#FW2024UTP"
    
    # Extract via API
    curl -s -k -X GET \
        "https://$fw_ip/api/v2/cmdb/firewall/policy" \
        --basic -u "$username:$password" \
        | jq '.' > "$BACKUP_DIR/firewall_policies_${TIMESTAMP}.json"
    
    if [ -f "$BACKUP_DIR/firewall_policies_${TIMESTAMP}.json" ]; then
        log_success "Firewall rules extraction completed"
        return 0
    else
        log_error "Firewall rules extraction failed"
        return 1
    fi
}

################################################################################
# NETWORK DEVICE HEALTH CHECK
################################################################################

check_device_health() {
    local device_name=$1
    local ip=$2
    
    log "Health check: $device_name ($ip)"
    
    # Ping test
    if ping -c 2 -W 2 "$ip" > /dev/null 2>&1; then
        log_success "$device_name is reachable"
        
        # SNMP uptime check
        uptime=$(snmpget -v 2c -c "$SNMP_RO_COMMUNITY" "$ip" 1.3.6.1.2.1.1.3.0 2>/dev/null)
        if [ -n "$uptime" ]; then
            log "  Device uptime: $uptime"
            return 0
        fi
    else
        log_error "$device_name is NOT reachable - ALERT"
        return 1
    fi
}

################################################################################
# CERTIFICATE MONITORING
################################################################################

check_ssl_certificates() {
    log "Checking SSL certificates"
    
    local devices=(
        "203.60.254.1:443:fw_primary"
        "203.60.3.5:443:dns_primary"
        "203.60.5.20:443:vpn_gateway_1"
    )
    
    for device_info in "${devices[@]}"; do
        IFS=':' read -r ip port device_name <<< "$device_info"
        
        expiry_date=$(echo | openssl s_client -servername "$device_name" -connect "$ip:$port" 2>/dev/null | \
            openssl x509 -noout -enddate 2>/dev/null | cut -d= -f2)
        
        if [ -n "$expiry_date" ]; then
            log "  $device_name: Certificate expires $expiry_date"
        else
            log_warning "  $device_name: Could not verify certificate"
        fi
    done
}

################################################################################
# ARCHIVE ROTATION
################################################################################

cleanup_old_backups() {
    log "Cleaning up old backup files (>30 days)"
    
    find "$BACKUP_DIR" -type f -mtime +30 -exec mv {} "$ARCHIVE_DIR" \; 2>/dev/null
    find "$ARCHIVE_DIR" -type f -mtime +90 -delete 2>/dev/null
    
    log_success "Backup cleanup completed"
}

################################################################################
# SNMP CONFIGURATION CHECK
################################################################################

verify_snmp_access() {
    log "Verifying SNMP access to devices"
    
    local devices=(
        "203.60.0.1:Core-Switch-1"
        "203.60.0.2:Core-Switch-2"
        "203.60.254.1:Firewall-Primary"
        "203.60.254.2:Firewall-Secondary"
    )
    
    for device_info in "${devices[@]}"; do
        IFS=':' read -r ip device_name <<< "$device_info"
        
        result=$(snmpget -v 2c -c "$SNMP_RO_COMMUNITY" "$ip" 1.3.6.1.2.1.1.1.0 2>&1)
        
        if [[ $result == *"No response"* ]] || [ -z "$result" ]; then
            log_error "SNMP access failed: $device_name ($ip)"
        else
            log "  SNMP OK: $device_name"
        fi
    done
}

################################################################################
# MAIN EXECUTION
################################################################################

main() {
    log "=========================================="
    log "UTP Network Maintenance Script Started"
    log "=========================================="
    
    # Create backup directories if they don't exist
    mkdir -p "$BACKUP_DIR" "$ARCHIVE_DIR"
    
    # Health checks
    log ""
    log "Starting health checks..."
    check_device_health "Firewall Primary" "203.60.254.1"
    check_device_health "Firewall Secondary" "203.60.254.2"
    check_device_health "Core Switch 1" "203.60.0.1"
    check_device_health "Core Switch 2" "203.60.0.2"
    
    # Backup operations
    log ""
    log "Starting backup operations..."
    
    backup_fortigate_via_api "203.60.254.1" "api_token_primary" "FW-Primary"
    backup_fortigate_via_api "203.60.254.2" "api_token_secondary" "FW-Secondary"
    
    backup_dns_zones
    extract_firewall_rules
    
    # Certificate checks
    log ""
    log "Checking SSL certificates..."
    check_ssl_certificates
    
    # SNMP verification
    log ""
    log "Verifying SNMP access..."
    verify_snmp_access
    
    # Cleanup old backups
    log ""
    cleanup_old_backups
    
    log ""
    log_success "=========================================="
    log_success "UTP Network Maintenance Script Completed"
    log_success "=========================================="
    
    # Send report email
    mail -s "UTP Network Maintenance Report - $TIMESTAMP" "$EMAIL_TEAM" < "$LOG_FILE"
}

# Run main function
main "$@"
