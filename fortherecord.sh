#!/bin/bash

# Enhanced DNS Record Enumeration Script with Issue Detection
# Usage: ./fortherecord.sh domain.com [ip_range_start] [ip_range_end]

DOMAIN=$1
IP_START=$2
IP_END=$3
OUTPUT_FILE="dns_enum_$(echo $DOMAIN | tr '.' '_')_$(date +%Y%m%d_%H%M%S).md"

# Enhanced colors and formatting
RED='\033[0;31m'
BLACK='\033[0;30m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
BOLD='\033[1m'
NC='\033[0m' # No Color

# Background colors for critical issues
BG_RED='\033[41m'
BG_YELLOW='\033[43m'
BG_GREEN='\033[42m'

# Unicode symbols
CHECK_MARK="✅"
CROSS_MARK="❌"
WARNING_SIGN="⚠️"
INFO_SIGN="ℹ️"
SECURITY_SHIELD="🛡️"
DANGER_SIGN="🚨"

# Issue tracking
ISSUES_FOUND=()
CRITICAL_ISSUES=()
WARNINGS=()

# Animation function
animate_intro() {
    local text="$1"
    local delay=${2:-0.03}
    
    for (( i=0; i<${#text}; i++ )); do
        echo -n "${text:$i:1}"
        sleep "$delay"
    done
    echo ""
}

# Animated banner function
# Animated banner function
show_animated_banner() {
    echo ""
    
    # ASCII Art for "FOR THE RECORD"
    # Colors: Cyan, Magenta, Yellow
    
    # FOR
    echo -e "${CYAN}${BOLD}"
    echo "  ______ ____  _____"
    echo " |  ____/ __ \|  __ \\"
    echo " | |__ | |  | | |__) |"
    echo " |  __|| |  | |  _  /"
    echo " | |   | |__| | | \ \\"
    echo " |_|    \____/|_|  \_\\"
    echo -e "${NC}"
    sleep 0.1

    # THE
    echo -e "${PURPLE}${BOLD}"
    echo "   _______ _    _ ______"
    echo "  |__   __| |  | |  ____|"
    echo "     | |  | |__| | |__"
    echo "     | |  |  __  |  __|"
    echo "     | |  | |  | | |____"
    echo "     |_|  |_|  |_|______|"
    echo -e "${NC}"
    sleep 0.1

    # RECORD
    echo -e "${YELLOW}${BOLD}"
    echo "   _____  ______ _____ ____  _____  _____"
    echo "  |  __ \|  ____/ ____/ __ \|  __ \|  __ \\"
    echo "  | |__) | |__ | |   | |  | | |__) | |  | |"
    echo "  |  _  /|  __|| |   | |  | |  _  /| |  | |"
    echo "  | | \ \| |___| |___| |__| | | \ \| |__| |"
    echo "  |_|  \_\______\_____\____/|_|  \_\_____/"
    echo -e "${NC}"
    sleep 0.1
    

    echo ""
    # Retro Green Subtitle
    animate_intro "${GREEN}                      Nice UI for dig                           ${NC}" 0.02
    echo -e "${WHITE}                                      @synt4x and Gemini${NC}"
    echo ""
    
    # Animated loading dots
    echo -n -e "${GREEN}${BOLD}Initializing"
    for i in {1..3}; do
        echo -n "."
        sleep 0.3
    done
    echo -e " Ready!${NC}"
    sleep 0.5
}

# Function to print fancy headers
print_header() {
    echo ""
    echo -e "${BOLD}${CYAN}╔══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${BOLD}${CYAN}║${NC} ${WHITE}$1${NC} ${CYAN}║${NC}"
    echo -e "${BOLD}${CYAN}╚══════════════════════════════════════════════════════════════╝${NC}"
    echo ""
}

# Function to print section headers
print_section() {
    echo ""
    echo -e "${BOLD}${BLUE}▶ $1${NC}"
    echo -e "${BLUE}────────────────────────────────────────────────────────────${NC}"
}

# Enhanced status functions
print_success() {
    echo -e "${GREEN}${CHECK_MARK} $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}${WARNING_SIGN} $1${NC}"
    WARNINGS+=("$1")
}

print_error() {
    echo -e "${RED}${CROSS_MARK} $1${NC}"
}

print_critical() {
    echo -e "${BG_YELLOW}${BLACK}⚠️ ISSUE: $1 ⚠️${NC}"
    CRITICAL_ISSUES+=("$1")
}

print_security_issue() {
    echo -e "${RED}${SECURITY_SHIELD} SECURITY ISSUE: $1${NC}"
    ISSUES_FOUND+=("$1")
}

print_info() {
    echo -e "${CYAN}${INFO_SIGN} $1${NC}"
}

print_record() {
    local record="$1"
    echo -e "${WHITE}   Record: ${NC}$record"
}

# Check if domain is provided
if [ -z "$DOMAIN" ]; then
    print_error "Usage: $0 <domain> [ip_range_start] [ip_range_end]"
    print_error "Example: $0 example.com 192.168.1.1 192.168.1.254"
    exit 1
fi

# Show animated banner
show_animated_banner

print_info "Target Domain: ${BOLD}$DOMAIN${NC}"
print_info "Output File: ${BOLD}$OUTPUT_FILE${NC}"
print_info "Analysis Started: ${BOLD}$(date)${NC}"

# Initialize markdown file with fancy formatting
cat > "$OUTPUT_FILE" << EOF
# 🔍 DNS Security Analysis Report

## 📋 Executive Summary

| Field | Value |
|-------|-------|
| **Target Domain** | \`$DOMAIN\` |
| **Analysis Date** | $(date) |
| **Analyst** | ForTheRecord DNS Analyzer |
| **Scope** | DNS Records & Security Configuration |

---

EOF

# Enhanced dig function with security analysis
run_dig() {
    local record_type=$1
    local query=$2
    local description=$3
    local is_security_critical=${4:-false}
    
    print_section "Analyzing $record_type Records"
    
    echo "## 📊 $record_type Records" >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"
    echo "**Description:** $description" >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"
    
    result=$(dig "$query" "$record_type" +short 2>/dev/null)
    full_result=$(dig "$query" "$record_type" 2>/dev/null)
    
    if [ -n "$result" ]; then
        print_success "Found $record_type records"
        echo "### ✅ Records Found" >> "$OUTPUT_FILE"
        echo "" >> "$OUTPUT_FILE"
        echo '```dns' >> "$OUTPUT_FILE"
        echo "$result" >> "$OUTPUT_FILE"
        echo '```' >> "$OUTPUT_FILE"
        
        # Security analysis for specific record types
        case $record_type in
            "TXT")
                analyze_txt_records "$result"
                ;;
            "MX")
                analyze_mx_records "$result"
                ;;
            "A"|"AAAA")
                analyze_ip_records "$result" "$record_type"
                ;;
            "CAA")
                analyze_caa_records "$result"
                ;;
        esac
        
    else
        if [ "$is_security_critical" = true ]; then
            print_critical "No $record_type records found - Security Risk!"
        else
            print_warning "No $record_type records found"
        fi
        echo "### ❌ No Records Found" >> "$OUTPUT_FILE"
        echo "" >> "$OUTPUT_FILE"
        echo "> **Status:** No $record_type records discovered" >> "$OUTPUT_FILE"
        
        # Special handling for missing security-critical records
        if [ "$record_type" = "CAA" ]; then
            print_security_issue "Missing CAA records - Certificate authority not restricted!"
            echo "" >> "$OUTPUT_FILE"
            echo "**🚨 Security Impact:** Without CAA records, any Certificate Authority can issue certificates for this domain!" >> "$OUTPUT_FILE"
        fi
    fi
    
    echo "" >> "$OUTPUT_FILE"
    echo "<details>" >> "$OUTPUT_FILE"
    echo "<summary>🔧 Technical Details</summary>" >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"
    echo '```bash' >> "$OUTPUT_FILE"
    echo "# Command executed:" >> "$OUTPUT_FILE"
    echo "dig $query $record_type" >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"
    echo "# Full output:" >> "$OUTPUT_FILE"
    echo "$full_result" >> "$OUTPUT_FILE"
    echo '```' >> "$OUTPUT_FILE"
    echo "</details>" >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"
    echo "---" >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"
}

# Security analysis functions
analyze_txt_records() {
    local txt_records="$1"
    
    # Check for SPF
    if echo "$txt_records" | grep -q "v=spf1"; then
        print_success "SPF record found"
        
        # Highlight SPF record
        local spf_record=$(echo "$txt_records" | grep "v=spf1")
        local highlighted_spf="$spf_record"
        
        # Highlight issues
        if [[ "$spf_record" == *"-all"* ]]; then
             highlighted_spf=${highlighted_spf//-all/${GREEN}-all${NC}}
        elif [[ "$spf_record" == *"~all"* ]]; then
             highlighted_spf=${highlighted_spf//~all/${YELLOW}~all${NC}}
        elif [[ "$spf_record" == *"?all"* ]]; then
             highlighted_spf=${highlighted_spf//?all/${RED}?all${NC}}
        elif [[ "$spf_record" == *"+all"* ]]; then
             highlighted_spf=${highlighted_spf//+all/${BG_RED}+all${NC}}
        fi
        
        print_record "$highlighted_spf"
        
        # Analyze SPF security
        if echo "$txt_records" | grep -q "~all\|?all"; then
            print_warning "SPF policy is not strict (softfail/neutral)"
        elif echo "$txt_records" | grep -q "-all"; then
            print_success "SPF policy is strict (hardfail)"
        else
            print_security_issue "SPF record missing enforcement policy"
        fi
    else
        print_security_issue "No SPF record found - Email spoofing possible"
    fi
    
    # Check for sensitive information in TXT records
    if echo "$txt_records" | grep -qi "password\|key\|secret\|token"; then
        print_critical "Potential sensitive information in TXT records!"
    fi
}

analyze_mx_records() {
    local mx_records="$1"
    
    if [ -n "$mx_records" ]; then
        print_success "Mail servers configured"
        print_record "$mx_records"
        
        # Check for common security issues
        mx_count=$(echo "$mx_records" | wc -l)
        if [ "$mx_count" -eq 1 ]; then
            print_warning "Single MX record - No redundancy"
        fi
    fi
}

analyze_ip_records() {
    local ip_records="$1"
    local record_type="$2"
    
    # Check for private IP exposure
    if echo "$ip_records" | grep -E "^10\.|^172\.(1[6-9]|2[0-9]|3[01])\.|^192\.168\."; then
        print_security_issue "Private IP addresses exposed in $record_type records"
    fi
    
    # Count IPs for load balancing analysis
    ip_count=$(echo "$ip_records" | wc -l)
    if [ "$ip_count" -gt 1 ]; then
        print_success "Multiple IPs found - Load balancing/redundancy detected"
    fi
}

analyze_caa_records() {
    local caa_records="$1"
    
    if [ -n "$caa_records" ]; then
        print_success "CAA records found - Certificate authority restrictions in place"
        print_record "$caa_records"
        
        # Check for specific CA restrictions
        if echo "$caa_records" | grep -q "letsencrypt"; then
            print_info "Let's Encrypt authorized"
        fi
        if echo "$caa_records" | grep -q "digicert\|symantec"; then
            print_info "Commercial CA authorized"
        fi
    fi
}

# Enhanced security record checking
check_security_records() {
    print_header "EMAIL SECURITY ANALYSIS"
    
    echo "## 🛡️ Email Security Configuration" >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"
    
    # SPF Analysis
    print_section "SPF (Sender Policy Framework) Analysis"
    echo "### 📧 SPF Records" >> "$OUTPUT_FILE"
    echo '```dns' >> "$OUTPUT_FILE"
    spf_records=$(dig "$DOMAIN" TXT +short 2>/dev/null | grep "v=spf1")
    if [ -n "$spf_records" ]; then
        echo "$spf_records" >> "$OUTPUT_FILE"
        print_success "SPF record found"
        
        # Highlight SPF record for display
        local highlighted_spf="$spf_records"
        if [[ "$spf_records" == *"-all"* ]]; then
             highlighted_spf=${highlighted_spf//-all/${GREEN}-all${NC}}
        elif [[ "$spf_records" == *"~all"* ]]; then
             highlighted_spf=${highlighted_spf//~all/${YELLOW}~all${NC}}
        elif [[ "$spf_records" == *"?all"* ]]; then
             highlighted_spf=${highlighted_spf//?all/${RED}?all${NC}}
        fi
        print_record "$highlighted_spf"
        
        # Detailed SPF analysis
        if echo "$spf_records" | grep -q "\-all"; then
            print_success "SPF configured with strict policy (-all)"
            echo "" >> "$OUTPUT_FILE"
            echo '```' >> "$OUTPUT_FILE"
            echo "**✅ Security Status:** GOOD - Strict SPF policy" >> "$OUTPUT_FILE"
        elif echo "$spf_records" | grep -q "\~all"; then
            print_warning "SPF configured with soft fail (~all)"
            echo "" >> "$OUTPUT_FILE"
            echo '```' >> "$OUTPUT_FILE"
            echo "**⚠️ Security Status:** MODERATE - Soft fail policy" >> "$OUTPUT_FILE"
        else
            print_security_issue "SPF record exists but lacks proper enforcement"
            echo "" >> "$OUTPUT_FILE"
            echo '```' >> "$OUTPUT_FILE"
            echo "**❌ Security Status:** WEAK - No enforcement mechanism" >> "$OUTPUT_FILE"
        fi
    else
        print_critical "No SPF record found - Email spoofing possible!"
        echo "No SPF records found" >> "$OUTPUT_FILE"
        echo '```' >> "$OUTPUT_FILE"
        echo "**⚠️ Security Status:** ISSUE - No SPF protection" >> "$OUTPUT_FILE"
    fi
    echo "" >> "$OUTPUT_FILE"
    
    # DMARC Analysis
    print_section "DMARC (Domain-based Message Authentication) Analysis"
    echo "### 🔒 DMARC Records" >> "$OUTPUT_FILE"
    echo '```dns' >> "$OUTPUT_FILE"
    dmarc_records=$(dig "_dmarc.$DOMAIN" TXT +short 2>/dev/null)
    if [ -n "$dmarc_records" ]; then
        echo "$dmarc_records" >> "$OUTPUT_FILE"
        print_success "DMARC record found"
        
        # Highlight DMARC record
        local highlighted_dmarc="$dmarc_records"
        if [[ "$dmarc_records" == *"p=reject"* ]]; then
             highlighted_dmarc=${highlighted_dmarc//p=reject/${GREEN}p=reject${NC}}
        elif [[ "$dmarc_records" == *"p=quarantine"* ]]; then
             highlighted_dmarc=${highlighted_dmarc//p=quarantine/${YELLOW}p=quarantine${NC}}
        elif [[ "$dmarc_records" == *"p=none"* ]]; then
             highlighted_dmarc=${highlighted_dmarc//p=none/${RED}p=none${NC}}
        fi
        print_record "$highlighted_dmarc"
        
        # DMARC policy analysis
        if echo "$dmarc_records" | grep -q "p=reject"; then
            print_success "DMARC configured with strict policy (reject)"
            echo "" >> "$OUTPUT_FILE"
            echo '```' >> "$OUTPUT_FILE"
            echo "**✅ Security Status:** EXCELLENT - Reject policy" >> "$OUTPUT_FILE"
        elif echo "$dmarc_records" | grep -q "p=quarantine"; then
            print_success "DMARC configured with quarantine policy"
            echo "" >> "$OUTPUT_FILE"
            echo '```' >> "$OUTPUT_FILE"
            echo "**✅ Security Status:** GOOD - Quarantine policy" >> "$OUTPUT_FILE"
        elif echo "$dmarc_records" | grep -q "p=none"; then
            print_warning "DMARC in monitoring mode only (p=none)"
            echo "" >> "$OUTPUT_FILE"
            echo '```' >> "$OUTPUT_FILE"
            echo "**⚠️ Security Status:** MONITORING - No enforcement" >> "$OUTPUT_FILE"
        fi
    else
        print_critical "No DMARC record found - Advanced email attacks possible!"
        echo "No DMARC records found" >> "$OUTPUT_FILE"
        echo '```' >> "$OUTPUT_FILE"
        echo "**⚠️ Security Status:** ISSUE - No DMARC protection" >> "$OUTPUT_FILE"
    fi
    echo "" >> "$OUTPUT_FILE"
    
    # DKIM Check
    print_section "DKIM Analysis"
    echo "### 🔑 DKIM Records" >> "$OUTPUT_FILE"
    echo "Checking common DKIM selectors..." >> "$OUTPUT_FILE"
    echo '```dns' >> "$OUTPUT_FILE"
    
    dkim_found=false
    for selector in "default" "google" "k1" "s1" "s2" "selector1" "selector2" "dkim"; do
            dkim_result=$(dig "${selector}._domainkey.${DOMAIN}" TXT +short 2>/dev/null)
        if [ -n "$dkim_result" ]; then
            echo "${selector}._domainkey.${DOMAIN}: $dkim_result" >> "$OUTPUT_FILE"
            print_success "DKIM selector found: $selector"
            dkim_found=true
        fi
    done
    
    if [ "$dkim_found" = true ]; then
        echo "" >> "$OUTPUT_FILE"
        echo '```' >> "$OUTPUT_FILE"
        echo "**✅ Security Status:** GOOD - DKIM records found" >> "$OUTPUT_FILE"
    else
        print_warning "No common DKIM selectors found (this might be normal if using custom selectors)"
        echo "No common DKIM selectors found" >> "$OUTPUT_FILE"
        echo '```' >> "$OUTPUT_FILE"
        echo "**⚠️ Security Status:** UNKNOWN - No common DKIM selectors found" >> "$OUTPUT_FILE"
    fi
}

# Main execution
print_header "STARTING DNS ENUMERATION"

# Standard records
run_dig "A" "$DOMAIN" "IPv4 Address" true
run_dig "AAAA" "$DOMAIN" "IPv6 Address"
run_dig "MX" "$DOMAIN" "Mail Exchange Records" true
run_dig "TXT" "$DOMAIN" "Text Records (SPF, Verification)" true
run_dig "NS" "$DOMAIN" "Name Servers"
run_dig "SOA" "$DOMAIN" "Start of Authority"
run_dig "CAA" "$DOMAIN" "Certificate Authority Authorization" true

# Security analysis
check_security_records

print_header "ANALYSIS COMPLETE"
print_success "Report saved to: $OUTPUT_FILE"
echo ""
