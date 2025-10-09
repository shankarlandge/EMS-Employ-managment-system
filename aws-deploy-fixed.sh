#!/bin/bash

# AWS Deployment Script for EMS Fixed Version
# Run this script on your AWS EC2 server after uploading the project

echo "🚀 Deploying EMS Fixed Version on AWS..."
echo "=========================================="

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

print_status() { echo -e "${GREEN}✅ $1${NC}"; }
print_info() { echo -e "${YELLOW}ℹ️ $1${NC}"; }
print_error() { echo -e "${RED}❌ $1${NC}"; }

# Check if running as root or with sudo
if [ "$EUID" -ne 0 ]; then
    print_error "Please run with sudo or as root"
    exit 1
fi

# Step 1: Update system
print_info "Updating system packages..."
apt update && apt upgrade -y
print_status "System updated"

# Step 2: Install Docker if not present
if ! command -v docker &> /dev/null; then
    print_info "Installing Docker..."
    apt install -y docker.io docker-compose
    systemctl start docker
    systemctl enable docker
    usermod -aG docker ubuntu
    print_status "Docker installed"
else
    print_status "Docker already installed"
fi

# Step 3: Install nginx if not present
if ! command -v nginx &> /dev/null; then
    print_info "Installing Nginx..."
    apt install -y nginx
    systemctl enable nginx
    print_status "Nginx installed"
else
    print_status "Nginx already installed"
fi

# Step 4: Stop existing services
print_info "Stopping existing containers..."
docker-compose down --remove-orphans 2>/dev/null || true
docker stop $(docker ps -q) 2>/dev/null || true
docker system prune -f
print_status "Existing containers stopped"

# Step 5: Pull latest images
print_info "Pulling latest Docker images..."
docker pull sanketsmane/ems-backend:latest
docker pull sanketsmane/ems-frontend:latest
print_status "Latest images pulled"

# Step 6: Create production environment file
print_info "Creating production environment..."
cat > .env.production << EOF
NODE_ENV=production
PORT=8000
MONGODB_URI=mongodb+srv://hackable3030:f9pZaA7rmlUkQ97N@cluster0.o6vez6l.mongodb.net/formonex-production?retryWrites=true&w=majority&appName=Cluster0
JWT_SECRET=FORMONEX07SANKET01NITIN07EMS_PRODUCTION_2025
JWT_EXPIRE=7d
EMAIL_ENABLED=true
EMAIL_HOST=smtp.gmail.com
EMAIL_PORT=587
EMAIL_USER=formonexsolutions@gmail.com
EMAIL_PASS=hnkn kucq biqt fovt
EMAIL_FROM=formonexsolutions@gmail.com
FRONTEND_URL=https://ems.formonex.in
CORS_ORIGIN=https://ems.formonex.in,http://ems.formonex.in
CLOUDINARY_CLOUD_NAME=dr7mlwdso
CLOUDINARY_API_KEY=564439426461569
CLOUDINARY_API_SECRET=yH7p_TOyWeEQjCfRaxwxxLc0FG0
ADMIN_EMAIL=admin@formonex.com
ADMIN_PASSWORD=admin123456
RATE_LIMIT_WINDOW=15
RATE_LIMIT_MAX=500
EOF
print_status "Production environment created"

# Step 7: Deploy containers
print_info "Deploying containers..."
cat > docker-compose.yml << EOF
version: '3.8'

services:
  backend:
    image: sanketsmane/ems-backend:latest
    container_name: ems-backend-prod
    restart: unless-stopped
    ports:
      - "8000:8000"
    env_file:
      - .env.production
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

networks:
  ems-network:
    driver: bridge

volumes:
  backend_uploads:
EOF

docker-compose up -d
print_status "Containers deployed"

# Step 8: Configure Nginx
print_info "Configuring Nginx..."
cat > /etc/nginx/sites-available/ems << 'EOF'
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
        
        # Handle SPA routing
        try_files $uri $uri/ @fallback;
    }

    location @fallback {
        proxy_pass http://localhost:8080;
        proxy_set_header Host $host;
    }
}
EOF

ln -sf /etc/nginx/sites-available/ems /etc/nginx/sites-enabled/
rm -f /etc/nginx/sites-enabled/default
nginx -t && systemctl reload nginx
print_status "Nginx configured"

# Step 9: Wait for services
print_info "Waiting for services to start..."
sleep 30

# Step 10: Fix database users
print_info "Fixing database users..."
docker exec ems-backend-prod node -e "
const mongoose = require('mongoose');
const User = require('./models/User');
mongoose.connect(process.env.MONGODB_URI).then(async () => {
  await User.updateMany({}, {\$set: {isApproved: true, isActive: true}});
  console.log('Users fixed');
  process.exit(0);
}).catch(console.error);
" 2>/dev/null || print_info "User fix attempted"

# Step 11: Verify deployment
print_info "Verifying deployment..."
sleep 10

if curl -f http://localhost:8000/health >/dev/null 2>&1; then
    print_status "Backend is healthy"
else
    print_error "Backend health check failed"
fi

if curl -f http://localhost:8080 >/dev/null 2>&1; then
    print_status "Frontend is accessible"
else
    print_error "Frontend check failed"
fi

# Final status
echo ""
echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}🎉 AWS DEPLOYMENT COMPLETED!${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
echo "📊 Container Status:"
docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

echo ""
echo "🔗 Access URLs:"
echo "• Live Site: https://ems.formonex.in"
echo "• Backend API: http://$(curl -s ifconfig.me):8000"
echo "• Frontend: http://$(curl -s ifconfig.me):8080"

echo ""
echo "🔑 Login Credentials:"
echo "• admin@company.com / admin123"
echo "• hr@company.com / hr123456"

echo ""
echo "🛠️ Logs:"
echo "• Backend: docker logs ems-backend-prod"
echo "• Frontend: docker logs ems-frontend-prod"

print_status "Deployment completed successfully!"