#!/bin/bash

# EMS AWS Connection Troubleshooter
echo "🔍 EMS AWS Connection Troubleshooter"
echo "===================================="

PEM_KEY="/Users/sanketmane/Downloads/newformo.pem"
SERVER_IP="13.127.103.171"
SERVER_USER="ubuntu"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

print_status() { echo -e "${GREEN}✅ $1${NC}"; }
print_info() { echo -e "${BLUE}ℹ️ $1${NC}"; }
print_warning() { echo -e "${YELLOW}⚠️ $1${NC}"; }
print_error() { echo -e "${RED}❌ $1${NC}"; }

# Step 1: Check PEM key
print_info "Checking PEM key..."
if [ -f "$PEM_KEY" ]; then
    print_status "PEM key exists at $PEM_KEY"
    chmod 400 "$PEM_KEY"
    print_status "Set correct permissions (400)"
    
    # Check PEM key format
    if openssl rsa -in "$PEM_KEY" -check -noout 2>/dev/null; then
        print_status "PEM key format is valid"
    else
        print_warning "PEM key format might be invalid or encrypted"
    fi
else
    print_error "PEM key not found at $PEM_KEY"
    exit 1
fi

# Step 2: Test network connectivity
print_info "Testing network connectivity..."
if ping -c 3 "$SERVER_IP" >/dev/null 2>&1; then
    print_status "Server is reachable via ping"
else
    print_warning "Server is not responding to ping (might be normal due to security groups)"
fi

# Step 3: Test SSH port
print_info "Testing SSH port (22)..."
if nc -z -w5 "$SERVER_IP" 22 2>/dev/null; then
    print_status "SSH port (22) is open"
else
    print_error "SSH port (22) is not accessible"
    echo "  This could mean:"
    echo "  - Security group doesn't allow SSH from your IP"
    echo "  - Server is not running"
    echo "  - Wrong IP address"
fi

# Step 4: Try different SSH approaches
print_info "Attempting SSH connections with different options..."

echo "Attempt 1: Basic SSH..."
ssh -i "$PEM_KEY" -o ConnectTimeout=10 -o StrictHostKeyChecking=no "$SERVER_USER@$SERVER_IP" "echo 'SSH Success'" 2>&1 | head -5

echo "Attempt 2: SSH with verbose output..."
ssh -i "$PEM_KEY" -o ConnectTimeout=10 -o StrictHostKeyChecking=no -v "$SERVER_USER@$SERVER_IP" "echo 'SSH Success'" 2>&1 | head -10

echo "Attempt 3: SSH with different user (ec2-user)..."
ssh -i "$PEM_KEY" -o ConnectTimeout=10 -o StrictHostKeyChecking=no "ec2-user@$SERVER_IP" "echo 'SSH Success'" 2>&1 | head -5

# Step 5: Check AWS CLI if available
if command -v aws &> /dev/null; then
    print_info "Checking AWS instance status..."
    aws ec2 describe-instances --filters "Name=ip-address,Values=$SERVER_IP" --query 'Reservations[*].Instances[*].[State.Name,PublicIpAddress,KeyName]' --output table 2>/dev/null || print_warning "AWS CLI not configured or no access"
fi

# Step 6: Manual deployment option
echo ""
print_info "Manual Deployment Option:"
echo "If SSH connection fails, you can manually deploy by:"
echo ""
echo "1. Connect to your AWS server via AWS Console (Systems Manager Session Manager)"
echo "2. Run these commands on the server:"
echo ""
cat << 'MANUAL_COMMANDS'
# Update system
sudo apt update && sudo apt upgrade -y

# Install Docker
sudo apt install -y docker.io docker-compose
sudo systemctl start docker
sudo systemctl enable docker
sudo usermod -aG docker ubuntu

# Install nginx
sudo apt install -y nginx
sudo systemctl enable nginx

# Stop existing containers
sudo docker-compose down --remove-orphans 2>/dev/null || true
sudo docker system prune -f

# Pull latest images
sudo docker pull sanketsmane/ems-backend:latest
sudo docker pull sanketsmane/ems-frontend:latest

# Create docker-compose.yml
cat > docker-compose.yml << 'EOF'
version: '3.8'
services:
  backend:
    image: sanketsmane/ems-backend:latest
    container_name: ems-backend-prod
    restart: unless-stopped
    ports:
      - "8000:8000"
    environment:
      - NODE_ENV=production
      - PORT=8000
      - MONGODB_URI=mongodb+srv://hackable3030:f9pZaA7rmlUkQ97N@cluster0.o6vez6l.mongodb.net/formonex-production?retryWrites=true&w=majority&appName=Cluster0
      - JWT_SECRET=FORMONEX07SANKET01NITIN07EMS_PRODUCTION_2025
      - JWT_EXPIRE=7d
      - EMAIL_ENABLED=true
      - EMAIL_HOST=smtp.gmail.com
      - EMAIL_PORT=587
      - EMAIL_USER=formonexsolutions@gmail.com
      - EMAIL_PASS=hnkn kucq biqt fovt
      - EMAIL_FROM=formonexsolutions@gmail.com
      - FRONTEND_URL=https://ems.formonex.in
      - CORS_ORIGIN=https://ems.formonex.in,http://ems.formonex.in
      - CLOUDINARY_CLOUD_NAME=dr7mlwdso
      - CLOUDINARY_API_KEY=564439426461569
      - CLOUDINARY_API_SECRET=yH7p_TOyWeEQjCfRaxwxxLc0FG0
    networks:
      - ems-network
    volumes:
      - backend_uploads:/app/uploads
  frontend:
    image: sanketsmane/ems-frontend:latest
    container_name: ems-frontend-prod
    restart: unless-stopped
    ports:
      - "8080:80"
    depends_on:
      - backend
    networks:
      - ems-network
networks:
  ems-network:
volumes:
  backend_uploads:
EOF

# Deploy
sudo docker-compose up -d

# Configure nginx
sudo tee /etc/nginx/sites-available/ems > /dev/null << 'NGINX_EOF'
server {
    listen 80;
    server_name ems.formonex.in;
    
    location /api/ {
        proxy_pass http://localhost:8000/api/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_buffering off;
    }
    
    location / {
        proxy_pass http://localhost:8080;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
NGINX_EOF

sudo ln -sf /etc/nginx/sites-available/ems /etc/nginx/sites-enabled/
sudo rm -f /etc/nginx/sites-enabled/default
sudo nginx -t && sudo systemctl reload nginx

# Fix users
sleep 30
sudo docker exec ems-backend-prod node -e "
const mongoose = require('mongoose');
const User = require('./models/User');
mongoose.connect('mongodb+srv://hackable3030:f9pZaA7rmlUkQ97N@cluster0.o6vez6l.mongodb.net/formonex-production?retryWrites=true&w=majority&appName=Cluster0').then(async () => {
  await User.updateMany({}, {\$set: {isApproved: true, isActive: true}});
  console.log('Users fixed');
  process.exit(0);
}).catch(console.error);
"

echo "Deployment completed!"
MANUAL_COMMANDS

echo ""
print_info "Alternative: Use AWS Systems Manager Session Manager"
echo "1. Go to AWS Console > Systems Manager > Session Manager"
echo "2. Select your instance and click 'Start session'"
echo "3. Run the commands above in the session"

echo ""
print_warning "Common SSH Issues:"
echo "• Security group doesn't allow SSH (port 22) from your IP"
echo "• Wrong PEM key for this instance"
echo "• Instance is stopped or terminated"
echo "• Wrong username (try 'ec2-user' instead of 'ubuntu')"
echo "• VPC/subnet network ACLs blocking connections"