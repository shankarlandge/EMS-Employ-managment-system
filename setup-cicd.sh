#!/bin/bash

# EMS CI/CD Setup Script
# This script helps you prepare the PEM key for GitHub Secrets

echo "🚀 EMS CI/CD Setup Assistant"
echo "================================"

PEM_FILE="/Users/sanketmane/Downloads/newformo.pem"

# Check if PEM file exists
if [ ! -f "$PEM_FILE" ]; then
    echo "❌ PEM key file not found at: $PEM_FILE"
    echo "Please make sure the file exists and try again."
    exit 1
fi

echo "✅ Found PEM key file: $PEM_FILE"

# Display PEM key content for copying to GitHub Secrets
echo ""
echo "📋 Copy the following content for AWS_PEM_KEY secret:"
echo "======================================================="
cat "$PEM_FILE"
echo "======================================================="

echo ""
echo "📝 Instructions:"
echo "1. Copy the ENTIRE content above (including -----BEGIN/END----- lines)"
echo "2. Go to GitHub Repository → Settings → Secrets and variables → Actions"
echo "3. Click 'New repository secret'"
echo "4. Name: AWS_PEM_KEY"
echo "5. Value: Paste the copied content"
echo "6. Click 'Add secret'"

# Verify PEM key permissions
echo ""
echo "🔒 Checking PEM key permissions..."
PEM_PERMS=$(stat -c "%a" "$PEM_FILE" 2>/dev/null || stat -f "%A" "$PEM_FILE")
if [ "$PEM_PERMS" != "600" ]; then
    echo "⚠️  Warning: PEM key permissions are $PEM_PERMS, should be 600"
    echo "   Run: chmod 600 $PEM_FILE"
else
    echo "✅ PEM key permissions are correct (600)"
fi

# Test SSH connectivity (optional)
echo ""
echo "🔗 Testing SSH connectivity to AWS server..."
echo "Note: This might fail due to security group restrictions"
ssh -i "$PEM_FILE" -o ConnectTimeout=10 -o BatchMode=yes ubuntu@13.127.103.171 "echo 'SSH connection successful'" 2>/dev/null
if [ $? -eq 0 ]; then
    echo "✅ SSH connection successful!"
else
    echo "⚠️  SSH connection failed (this is normal if security groups restrict access)"
    echo "   The CI/CD pipeline will handle this automatically"
fi

# Generate JWT secret
echo ""
echo "🔑 Generated JWT Secret for GitHub Secrets:"
echo "==========================================="
node -e "console.log(require('crypto').randomBytes(64).toString('hex'))" 2>/dev/null || openssl rand -hex 64
echo "==========================================="
echo "Copy this value for JWT_SECRET secret"

echo ""
echo "🎉 Setup complete! Next steps:"
echo "1. Add all secrets to GitHub as shown in GITHUB_SECRETS_SETUP.md"
echo "2. Push your code to trigger the CI/CD pipeline"
echo "3. Monitor deployment at: https://github.com/SanketsMane/Employee-Management-System_React/actions"
echo ""
echo "📍 Deployment will be live at: https://ems.formonex.in"