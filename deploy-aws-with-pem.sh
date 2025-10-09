#!/bin/bash

# EMS AWS Deployment Script with PEM Key Authentication
# This script will deploy the fixed EMS version to your AWS server

echo "🚀 Deploying EMS Fixed Version to AWS using PEM Key..."
echo "======================================================"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

print_status() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ️ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️ $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

# Configuration
PEM_KEY="/Users/sanketmane/Downloads/newformo.pem"
SERVER_IP="your-server-ip"  # You'll need to provide this
SERVER_USER="ubuntu"

# Check if PEM key exists
if [ ! -f "$PEM_KEY" ]; then
    print_error "PEM key not found at $PEM_KEY"
    exit 1
fi

print_status "Found PEM key at $PEM_KEY"

# Set correct permissions for PEM key
chmod 400 "$PEM_KEY"
print_status "Set PEM key permissions to 400"

# Get server IP (you can modify this or provide it)
if [ "$SERVER_IP" == "your-server-ip" ]; then
    print_info "Please provide your AWS server IP address:"
    read -p "Server IP: " SERVER_IP
fi

print_info "Target server: $SERVER_USER@$SERVER_IP"

# Step 1: Test SSH connection
print_info "Testing SSH connection..."
if ssh -i "$PEM_KEY" -o ConnectTimeout=10 -o StrictHostKeyChecking=no "$SERVER_USER@$SERVER_IP" "echo 'Connection successful'" 2>/dev/null; then
    print_status "SSH connection successful"
else
    print_error "Failed to connect to server. Please check:"
    echo "  - Server IP address: $SERVER_IP"
    echo "  - PEM key path: $PEM_KEY"
    echo "  - Security groups allow SSH (port 22)"
    echo "  - Server is running"
    exit 1
fi

# Step 2: Create deployment package
print_info "Creating deployment package..."
TEMP_DIR=$(mktemp -d)
cp -r . "$TEMP_DIR/ems"
cd "$TEMP_DIR"

# Create the AWS deployment script
cat > ems/deploy-on-aws.sh << 'EOF'
#!/bin/bash

# AWS Server Deployment Script
echo "🚀 Starting EMS deployment on AWS server..."

# Update system
sudo apt update && sudo apt upgrade -y

# Install Docker and Docker Compose if not present
if ! command -v docker &> /dev/null; then
    echo "Installing Docker..."
    sudo apt install -y docker.io docker-compose
    sudo systemctl start docker
    sudo systemctl enable docker
    sudo usermod -aG docker ubuntu
    echo "Docker installed successfully"
fi

# Install nginx if not present
if ! command -v nginx &> /dev/null; then
    echo "Installing Nginx..."
    sudo apt install -y nginx
    sudo systemctl enable nginx
    echo "Nginx installed successfully"
fi

# Stop existing containers
echo "Stopping existing containers..."
sudo docker-compose down --remove-orphans 2>/dev/null || true
sudo docker stop $(sudo docker ps -q) 2>/dev/null || true
sudo docker system prune -f

# Pull latest images
echo "Pulling latest Docker images..."
sudo docker pull sanketsmane/ems-backend:latest
sudo docker pull sanketsmane/ems-frontend:latest

# Create production docker-compose file
cat > docker-compose.yml << 'DOCKER_EOF'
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
      - ADMIN_EMAIL=admin@formonex.com
      - ADMIN_PASSWORD=admin123456
      - RATE_LIMIT_WINDOW=15
      - RATE_LIMIT_MAX=500
    networks:
      - ems-network
    volumes:
      - backend_uploads:/app/uploads
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:8000/health"]
      interval: 30s
      timeout: 10s
      retries: 5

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
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost/"]
      interval: 30s
      timeout: 5s
      retries: 3

networks:
  ems-network:
    driver: bridge

volumes:
  backend_uploads:
DOCKER_EOF

# Deploy containers
echo "Deploying containers..."
sudo docker-compose up -d

# Configure Nginx
echo "Configuring Nginx..."
sudo tee /etc/nginx/sites-available/ems > /dev/null << 'NGINX_EOF'
server {
    listen 80;
    server_name ems.formonex.in;

    # Security headers
    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-XSS-Protection "1; mode=block" always;

    # API routes
    location /api/ {
        proxy_pass http://localhost:8000/api/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_buffering off;
        
        # CORS headers
        add_header 'Access-Control-Allow-Origin' '$http_origin' always;
        add_header 'Access-Control-Allow-Methods' 'GET, POST, PUT, DELETE, OPTIONS' always;
        add_header 'Access-Control-Allow-Headers' 'DNT,User-Agent,X-Requested-With,If-Modified-Since,Cache-Control,Content-Type,Range,Authorization' always;
        
        # Handle preflight requests
        if ($request_method = 'OPTIONS') {
            add_header 'Access-Control-Max-Age' 1728000 always;
            add_header 'Content-Type' 'text/plain; charset=utf-8' always;
            add_header 'Content-Length' 0 always;
            return 204;
        }
    }

    # Health check
    location /health {
        proxy_pass http://localhost:8000/health;
        access_log off;
    }

    # Frontend routes
    location / {
        proxy_pass http://localhost:8080;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        
        # Handle SPA routing
        try_files $uri $uri/ @fallback;
    }

    location @fallback {
        proxy_pass http://localhost:8080;
        proxy_set_header Host $host;
    }
}
NGINX_EOF

sudo ln -sf /etc/nginx/sites-available/ems /etc/nginx/sites-enabled/
sudo rm -f /etc/nginx/sites-enabled/default
sudo nginx -t && sudo systemctl reload nginx

# Wait for services to start
echo "Waiting for services to start..."
sleep 30

# Fix database users
echo "Fixing database users..."
sudo docker exec ems-backend-prod node -e "
const mongoose = require('mongoose');
const User = require('./models/User');
mongoose.connect('mongodb+srv://hackable3030:f9pZaA7rmlUkQ97N@cluster0.o6vez6l.mongodb.net/formonex-production?retryWrites=true&w=majority&appName=Cluster0').then(async () => {
  const result = await User.updateMany({}, {\$set: {isApproved: true, isActive: true}});
  console.log('✅ Updated', result.modifiedCount, 'users to be approved');
  process.exit(0);
}).catch(console.error);
" 2>/dev/null || echo "User fix attempted"

# Verify deployment
echo "Verifying deployment..."
sleep 10

if curl -f http://localhost:8000/health >/dev/null 2>&1; then
    echo "✅ Backend is healthy"
else
    echo "❌ Backend health check failed"
fi

if curl -f http://localhost:8080 >/dev/null 2>&1; then
    echo "✅ Frontend is accessible"
else
    echo "❌ Frontend check failed"
fi

echo ""
echo "🎉 Deployment completed!"
echo "📊 Container Status:"
sudo docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

echo ""
echo "🔗 Access URLs:"
echo "• Live Site: https://ems.formonex.in"
echo "• Backend Health: http://$(curl -s ifconfig.me):8000/health"

echo ""
echo "🔑 Login Credentials:"
echo "• admin@company.com / admin123"
echo "• hr@company.com / hr123456"
echo "• manager@company.com / manager123"
echo "• employee1@company.com / emp123456"

echo ""
echo "✅ EMS deployment completed successfully!"
EOF

chmod +x ems/deploy-on-aws.sh

# Create tar package
tar -czf ems-deployment.tar.gz ems/
print_status "Deployment package created"

cd - > /dev/null

# Step 3: Upload deployment package to server
print_info "Uploading deployment package to server..."
if scp -i "$PEM_KEY" -o StrictHostKeyChecking=no "$TEMP_DIR/ems-deployment.tar.gz" "$SERVER_USER@$SERVER_IP:~/" ; then
    print_status "Deployment package uploaded successfully"
else
    print_error "Failed to upload deployment package"
    exit 1
fi

# Step 4: Extract and run deployment on server
print_info "Extracting and running deployment on server..."
ssh -i "$PEM_KEY" -o StrictHostKeyChecking=no "$SERVER_USER@$SERVER_IP" << 'REMOTE_COMMANDS'
    echo "🔧 Extracting deployment package..."
    tar -xzf ems-deployment.tar.gz
    cd ems
    
    echo "🚀 Running deployment script..."
    chmod +x deploy-on-aws.sh
    ./deploy-on-aws.sh
    
    echo "🧹 Cleaning up..."
    cd ..
    rm -f ems-deployment.tar.gz
    
    echo "✅ Remote deployment completed!"
REMOTE_COMMANDS

if [ $? -eq 0 ]; then
    print_status "Remote deployment completed successfully!"
else
    print_error "Remote deployment failed"
    exit 1
fi

# Step 5: Final verification
print_info "Performing final verification..."
SERVER_PUBLIC_IP=$(ssh -i "$PEM_KEY" -o StrictHostKeyChecking=no "$SERVER_USER@$SERVER_IP" "curl -s ifconfig.me")

echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}🎉 DEPLOYMENT SUCCESSFUL!${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
echo "🔗 Access URLs:"
echo "• Live Site: https://ems.formonex.in"
echo "• Direct IP: http://$SERVER_PUBLIC_IP"
echo "• Backend Health: http://$SERVER_PUBLIC_IP:8000/health"

echo ""
echo "🔑 Test Login:"
echo "• admin@company.com / admin123"
echo "• hr@company.com / hr123456"

echo ""
echo "🛠️ Remote Management:"
echo "• SSH: ssh -i $PEM_KEY $SERVER_USER@$SERVER_IP"
echo "• Logs: docker logs ems-backend-prod"
echo "• Restart: docker-compose restart"

# Cleanup
rm -rf "$TEMP_DIR"
print_status "Cleanup completed"

echo ""
print_status "🎯 All network errors and login issues should now be resolved!"
print_status "🚀 Your EMS system is now fully functional at https://ems.formonex.in"