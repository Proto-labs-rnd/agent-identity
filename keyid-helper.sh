#!/bin/bash
# KeyID Helper for Proto
# Wrapper script for common KeyID operations via MCP Server
# 
# NOTE: This script documents the EXPECTED usage once KeyID MCP Server
# is integrated into OpenClaw. Currently, it shows the patterns Proto should use.
#
# Integration: Add to OpenClaw MCP config:
# {
#   "mcpServers": {
#     "keyid": {
#       "command": "npx",
#       "args": ["-y", "@keyid/agent-kit"]
#     }
#   }
# }

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo "================================"
echo "KeyID Helper for Proto"
echo "================================"
echo ""

# Function to show usage
show_usage() {
    cat << 'EOF'
Usage: keyid-helper.sh <command> [options]

Commands:
  provision           Create a new email identity
  inbox               List received emails
  send <to> <subject> Send an email
  otp                 Extract verification codes
  phone               Request a phone number
  wait [seconds]      Wait for incoming message
  delete              Delete an identity
  help                Show this help

Examples:
  keyid-helper.sh provision              # Create email
  keyid-helper.sh inbox                  # Check emails
  keyid-helper.sh send user@example.com "Hello"  # Send email
  keyid-helper.sh otp                    # Get verification codes

EOF
}

# Function to document MCP tool calls
document_mcp_call() {
    local tool_name=$1
    local params=$2
    
    cat << EOF

${BLUE}MCP Tool Call (via OpenClaw):${NC}
  Tool: ${tool_name}
  Params: ${params}

${YELLOW}Once KeyID is integrated, call this from OpenClaw:${NC}
  @keyid ${tool_name} ${params}

EOF
}

# Main script
case "${1:-help}" in
  provision)
    echo "${GREEN}[PROVISION]${NC} Creating new email identity..."
    document_mcp_call "provision_identity" "{}"
    echo "${YELLOW}Expected output:${NC}"
    echo "  email: xxxx.xxxx@xxx.xxx"
    echo "  identity_id: xxx-xxx-xxx"
    echo "  Ed25519 keypair generated"
    ;;
    
  inbox)
    echo "${GREEN}[INBOX]${NC} Listing received emails..."
    document_mcp_call "inbox" "{}"
    echo "${YELLOW}Expected output:${NC}"
    echo "  List of emails with:"
    echo "  - from, to, subject"
    echo "  - timestamp"
    echo "  - body preview"
    ;;
    
  send)
    if [ $# -lt 3 ]; then
        echo "❌ Usage: keyid-helper.sh send <to> <subject> <body>"
        exit 1
    fi
    echo "${GREEN}[SEND]${NC} Sending email..."
    document_mcp_call "send" "{\"to\": \"$2\", \"subject\": \"$3\", \"body\": \"...\"}"
    echo "${YELLOW}Expected output:${NC}"
    echo "  message_id: xxx-xxx-xxx"
    echo "  status: sent"
    ;;
    
  otp)
    echo "${GREEN}[OTP]${NC} Extracting verification codes..."
    document_mcp_call "get_verification_codes" "{}"
    echo "${YELLOW}Expected output:${NC}"
    echo "  codes: ['123456', '789012']"
    echo "  sources: ['email', 'sms']"
    ;;
    
  phone)
    echo "${GREEN}[PHONE]${NC} Requesting phone number..."
    document_mcp_call "request_phone_number" "{}"
    echo "${YELLOW}Expected output:${NC}"
    echo "  phone_number: +1xxx xxx xxxx"
    echo "  country: US"
    echo "  capabilities: ['sms', 'voice']"
    ;;
    
  wait)
    local duration=${2:-30}
    echo "${GREEN}[WAIT]${NC} Waiting for incoming message..."
    document_mcp_call "wait_for_message" "{\"timeout\": ${duration}}"
    echo "${YELLOW}Expected output:${NC}"
    echo "  message: { from, subject, body }"
    echo "  received_at: timestamp"
    ;;
    
  delete)
    echo "${GREEN}[DELETE]${NC} Deleting identity..."
    document_mcp_call "delete_identity" "{}"
    echo "${YELLOW}Expected output:${NC}"
    echo "  status: deleted"
    echo "  identity_id: xxx-xxx-xxx"
    echo "  ⚠️  This action is IRREVERSIBLE"
    ;;
    
  examples)
    cat << 'EOF'
================================
KeyID Usage Examples for Proto
================================

Example 1: Create Reddit Account
--------------------------------
1. provision_identity() → Get email
2. Signup on Reddit with email
3. wait_for_message() → Wait for verification email
4. get_verification_codes() → Extract verification code
5. Verify email on Reddit

Example 2: Test Multiple Platforms
-----------------------------------
1. provision_identity() → Create identity
2. signup on Platform A with email
3. wait_for_message()
4. get_verification_codes()
5. delete_identity() → Cleanup
6. Repeat for Platform B, C, D...

Example 3: Automated Verification Flow
----------------------------------------
1. provision_identity()
2. call signup API of platform
3. wait_for_message(timeout=60)
4. extract OTP
5. submit OTP to platform
6. verify success
7. delete_identity()

EOF
    ;;
    
  help|--help|-h)
    show_usage
    ;;
    
  *)
    echo "❌ Unknown command: $1"
    echo ""
    show_usage
    exit 1
    ;;
esac

echo ""
echo "================================"
echo "✅ KeyID patterns documented"
echo "================================"
