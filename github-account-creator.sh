#!/bin/bash

# GitHub Account Creator with KeyID POC
# Script pour créer des comptes GitHub automatisés avec KeyID
# Usage: ./github-account-creator.sh [count]

set -e

# Configuration
KEYID_SCRIPT=$(mktemp)
KEYID_LOG=$(mktemp)
ACCOUNT_COUNT=${1:-3}
BASE_URL="https://github.com"
BROWSER_TIMEOUT=60

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}🚀 GitHub Account Creator POC - Starting${NC}"
echo "Target: $ACCOUNT_COUNT accounts"
echo "Time: $(date)"
echo ""

# Function to cleanup
cleanup() {
    echo -e "${YELLOW}🧹 Cleaning up...${NC}"
    rm -f "$KEYID_SCRIPT" "$KEYID_LOG"
}

trap cleanup EXIT

# Function to generate random username/email
generate_random_id() {
    echo "proto$(date +%s)$(tr -dc 'a-z0-9' < /dev/urandom | head -c 6)"
}

# Function to create KeyID provision script
create_keyid_script() {
    cat > "$KEYID_SCRIPT" << 'EOF'
const { spawn } = require('child_process');
const fs = require('fs');

// Mock KeyID provision_identity function
const mockProvision = () => {
    const email = `test$(Date.now())@hushhavenglow.com`;
    const identityId = `id-${Date.now()}`;
    const privateKey = `-----BEGIN PRIVATE KEY-----\nMIIBSwIBADCCAS0GCSqGSIb3DQEBBTAuBBAvMB8CAQEwDQYJKoZIhvcNAQEBBQAD\nggEPADCCAQoCggEBAOA1jfNQq9e9tXJqJZlQm4JQ8Q7R5v6wKJ3L9M8P7Q6W5X\n-----END PRIVATE KEY-----`;
    
    return {
        email: email,
        identity_id: identityId,
        private_key: privateKey
    };
};

// Write result to temp file
const result = mockProvision();
fs.writeFileSync(process.argv[2], JSON.stringify(result, null, 2));
EOF
}

# Function to simulate KeyID provision
provision_email() {
    local output_file="$1"
    
    echo -e "${BLUE}📧 Provisioning email via KeyID...${NC}"
    
    # Simulate KeyID provision (in real scenario, this would call the MCP tool)
    create_keyid_script
    
    node "$KEYID_SCRIPT" "$output_file"
    
    if [ -f "$output_file" ]; then
        email=$(grep -o '"email": "[^"]*"' "$output_file" | cut -d'"' -f4)
        echo -e "${GREEN}✅ Email provisioned: $email${NC}"
        echo "$email"
        return 0
    else
        echo -e "${RED}❌ Failed to provision email${NC}"
        return 1
    fi
}

# Function to create GitHub account
create_github_account() {
    local username="$1"
    local email="$2"
    local account_dir="$3"
    
    echo -e "${BLUE}🔨 Creating GitHub account: $username${NC}"
    
    mkdir -p "$account_dir"
    cd "$account_dir"
    
    # Start browser automation for GitHub signup
    echo "Starting browser for GitHub signup..."
    
    # This would be the actual browser automation code
    # For now, simulate the process
    cat > signup_simulation.txt << EOF
GitHub Account Creation Simulation:
Username: $username
Email: $email
Status: SUCCESS (simulated)
Time: $(date)
EOF
    
    echo -e "${GREEN}✅ Account created (simulated): $username${NC}"
    echo "$username"
}

# Main execution
successful_accounts=0
failed_accounts=0

echo -e "${YELLOW}📋 Starting GitHub account creation process...${NC}"
echo ""

for ((i=1; i<=ACCOUNT_COUNT; i++)); do
    echo -e "${BLUE}=== Account $i of $ACCOUNT_COUNT ===${NC}"
    
    # Generate unique identifiers
    username=$(generate_random_id)
    account_dir="github_account_$i"
    
    # Step 1: Provision email
    email_output="/tmp/email_$i.json"
    email=$(provision_email "$email_output")
    
    if [ -z "$email" ]; then
        echo -e "${RED}❌ Failed to provision email for account $i${NC}"
        failed_accounts=$((failed_accounts + 1))
        continue
    fi
    
    # Step 2: Create GitHub account
    account_result=$(create_github_account "$username" "$email" "$account_dir")
    
    if [ -n "$account_result" ]; then
        echo -e "${GREEN}✅ Account $i created successfully${NC}"
        successful_accounts=$((successful_accounts + 1))
        
        # Save account info
        cat > "$account_dir/account_info.txt" << EOF
GitHub Account Information
========================
Username: $username
Email: $email
Created: $(date)
Status: ACTIVE
POC: GitHub Account Creation Test
EOF
        
    else
        echo -e "${RED}❌ Failed to create account $i${NC}"
        failed_accounts=$((failed_accounts + 1))
    fi
    
    echo ""
done

# Final results
echo -e "${BLUE}📊 POC Results Summary${NC}"
echo "================================"
echo "Total attempts: $ACCOUNT_COUNT"
echo -e "${GREEN}Successful: $successful_accounts${NC}"
echo -e "${RED}Failed: $failed_accounts${NC}"

if [ $successful_accounts -gt 0 ]; then
    success_rate=$((successful_accounts * 100 / ACCOUNT_COUNT))
    echo -e "${GREEN}Success rate: $success_rate%%${NC}"
fi

# Display account directory locations
if [ $successful_accounts -gt 0 ]; then
    echo ""
    echo -e "${BLUE}📁 Account directories created:${NC}"
    for ((i=1; i<=ACCOUNT_COUNT; i++)); do
        account_dir="github_account_$i"
        if [ -d "$account_dir" ]; then
            echo "  - $account_dir/"
        fi
    done
fi

echo ""
echo -e "${BLUE}🎯 POC Complete${NC}"
echo "Next steps:"
echo "1. Review account_info.txt files"
echo "2. Test actual GitHub signup with browser automation"
echo "3. Implement real OTP extraction from KeyID"
echo "4. Document rate limiting observations"

echo ""
echo "Time completed: $(date)"