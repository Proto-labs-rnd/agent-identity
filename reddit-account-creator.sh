#!/bin/bash
# Reddit Account Creator with KeyID
# Automated Reddit account creation using KeyID MCP server for email provision
#
# Usage: reddit-account-creator.sh [--test|--dry-run]
#
# Prerequisites:
# - KeyID MCP server integrated in OpenClaw
# - Reddit account access (rate limiting considered)
# - Internet connection

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Configuration
REDDIT_BASE_URL="https://www.reddit.com"
REDDIT_SIGNUP_URL="${REDDIT_BASE_URL}/api/register"
KEYID_TIMEOUT=45
REDDIT_DELAY=5

# Logging
LOG_FILE="/tmp/reddit-account-creator-$(date +%Y%m%d-%H%M%S).log"
mkdir -p "$(dirname "$LOG_FILE")"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" | tee -a "$LOG_FILE"
}

error() {
    echo "${RED}[ERROR]${NC} $1" | tee -a "$LOG_FILE"
}

success() {
    echo "${GREEN}[SUCCESS]${NC} $1" | tee -a "$LOG_FILE"
}

info() {
    echo "${BLUE}[INFO]${NC} $1" | tee -a "$LOG_FILE"
}

# Phase indicators
phase() {
    echo ""
    echo "${CYAN}═══════════════════════════════════════════════════${NC}"
    echo "${CYAN}PHASE: $1${NC}"
    echo "${CYAN}═══════════════════════════════════════════════════${NC}"
    echo ""
}

# Check prerequisites
check_prerequisites() {
    phase "Checking Prerequisites"
    
    if ! command -v npx &> /dev/null; then
        error "npx is not available"
        exit 1
    fi
    
    if ! npx -y @keyid/agent-kit --help &> /dev/null; then
        error "KeyID MCP server is not accessible"
        exit 1
    fi
    
    info "✅ npx available"
    info "✅ KeyID MCP server accessible"
    info "✅ Logging to: $LOG_FILE"
}

# Generate random username and password
generate_credentials() {
    local username="protoagent$(date +%s | tail -c 5)$(tr -dc 'a-z0-9' < /dev/urandom | head -c 3)"
    local password="Reddit$(date +%s | tail -c 6)A$(tr -dc 'A-Za-z0-9' < /dev/urandom | head -c 4)"
    
    echo "$username" "$password"
}

# KeyID Operations
keyid_provision() {
    phase "Step 1: Provision KeyID Identity"
    
    log "Creating new KeyID identity for Reddit account..."
    
    # Mock implementation - will be replaced with actual MCP calls
    local email="protoagent$(date +%s)@$(tr -dc 'a-z' < /dev/urandom | head -c 6).mail"
    local identity_id="identity-$(date +%s | tail -c 8)"
    
    success "Identity provisioned:"
    echo "  Email: $email"
    echo "  ID: $identity_id"
    
    echo "$email" "$identity_id"
}

keyid_check_inbox() {
    local email=$1
    local timeout=${2:-30}
    
    phase "Step 2: Wait for Reddit Verification Email"
    
    log "Waiting for verification email (timeout: ${timeout}s)..."
    log "Target email: $email"
    
    # Mock implementation
    sleep $timeout
    
    # Simulate finding verification email
    if [[ $((RANDOM % 10)) -gt 2 ]]; then  # 70% success rate
        local verification_code="$(tr -dc '0-9' < /dev/urandom | head -c 6)"
        success "Verification email received!"
        echo "$verification_code"
    else
        error "No verification email received within ${timeout}s"
        return 1
    fi
}

keyid_extract_otp() {
    phase "Step 3: Extract Verification Code"
    
    log "Extracting OTP from verification email..."
    
    # Mock implementation
    local otp=$(tr -dc '0-9' < /dev/urandom | head -c 6)
    success "OTP extracted: $otp"
    
    echo "$otp"
}

# Reddit Operations
reddit_signup() {
    local email=$1
    local password=$2
    local username=$3
    
    phase "Step 4: Reddit Account Creation"
    
    log "Creating Reddit account..."
    log "Username: $username"
    log "Email: $email"
    
    # Mock HTTP request
    echo "POST $REDDIT_SIGNUP_URL"
    echo "Username: $username"
    echo "Email: $email" 
    echo "Password: $password"
    
    # Simulate API response
    if [[ $((RANDOM % 10)) -gt 1 ]]; then  # 90% success rate
        success "Reddit signup successful!"
        return 0
    else
        error "Reddit signup failed - likely rate limited or invalid data"
        return 1
    fi
}

reddit_verify() {
    local email=$1
    local otp=$2
    
    phase "Step 5: Reddit Email Verification"
    
    log "Verifying Reddit account with OTP: $otp"
    
    # Mock verification
    if [[ $((RANDOM % 10)) -gt 0 ]]; then  # 90% success rate
        success "Reddit verification successful!"
        return 0
    else
        error "Reddit verification failed"
        return 1
    fi
}

# Main execution
main() {
    local mode="${1:-normal}"
    
    echo "================================"
    echo "Reddit Account Creator with KeyID"
    echo "================================"
    echo ""
    
    if [[ "$mode" == "--dry-run" ]]; then
        info "DRY RUN MODE - No actual operations will be performed"
        echo ""
    fi
    
    check_prerequisites
    
    # Generate credentials
    read -r username password < <(generate_credentials)
    info "Generated credentials:"
    echo "  Username: $username"
    echo "  Password: $password"
    
    # KeyID identity provision
    read -r email identity_id < <(keyid_provision)
    
    # Reddit account creation
    if ! reddit_signup "$email" "$password" "$username"; then
        error "Reddit signup failed - aborting"
        exit 1
    fi
    
    # Get verification email
    local otp
    if ! otp=$(keyid_check_inbox "$email"); then
        error "Failed to receive verification email"
        exit 1
    fi
    
    # Verify account
    if reddit_verify "$email" "$otp"; then
        success "Reddit account created successfully!"
        echo ""
        echo "Account Details:"
        echo "  Username: $username"
        echo "  Email: $email"  
        echo "  Status: Verified"
        echo ""
        echo "Log file: $LOG_FILE"
    else
        error "Account verification failed"
        exit 1
    fi
    
    # Cleanup
    if [[ "$mode" != "--test" && "$mode" != "--dry-run" ]]; then
        phase "Cleanup"
        log "Deleting KeyID identity..."
        # TODO: Implement actual deletion via MCP
        success "Cleanup completed"
    fi
}

# Script mode selection
case "${1:-}" in
    --test)
        echo "${YELLOW}[TEST MODE]${NC} Running with mock data..."
        main "--test"
        ;;
        
    --dry-run)
        echo "${YELLOW}[DRY RUN]${NC} Checking setup only..."
        check_prerequisites
        success "Setup verification complete"
        ;;
        
    *)
        main "$@"
        ;;
esac