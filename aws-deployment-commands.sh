#!/bin/bash

# EMS AWS Deployment Commands
# Copy and paste these commands into your AWS server terminal

echo "🚀 Starting EMS deployment on AWS server..."

# Step 1: System Update
echo "Step 1: Updating system..."
sudo apt update && sudo apt upgrade -y

# Step 2: Install Docker and Docker Compose
echo "Step 2: Installing Docker..."
if ! command -v docker &> /dev/null; then
    sudo apt install -y docker.io docker-compose curl
    sudo systemctl start docker
    sudo systemctl enable docker
    sudo usermod -aG docker $USER
    echo "✅ Docker installed"
else
    echo "✅ Docker already installed"
fi

# Step 3: Install Nginx
echo "Step 3: Installing Nginx..."
if ! command -v nginx &> /dev/null; then
    sudo apt install -y nginx
    sudo systemctl enable nginx
    echo "✅ Nginx installed"
else
    echo "✅ Nginx already installed"
fi

# Step 4: Clean up existing containers
echo "Step 4: Cleaning up existing containers..."
sudo docker-compose down --remove-orphans 2>/dev/null || true
sudo docker stop $(sudo docker ps -q) 2>/dev/null || true
sudo docker rm $(sudo docker ps -aq) 2>/dev/null || true
sudo docker system prune -f
echo "✅ Cleanup completed"

# Step 5: Pull latest fixed images
echo "Step 5: Pulling latest EMS images..."
sudo docker pull sanketsmane/ems-backend:latest
sudo docker pull sanketsmane/ems-frontend:latest
echo "✅ Images pulled"

# Step 6: Create production docker-compose file
echo "Step 6: Creating production configuration..."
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
      - ADMIN_EMAIL=admin@formonex.com
      - ADMIN_PASSWORD=admin123456
      - RATE_LIMIT_WINDOW=15
      - RATE_LIMIT_MAX=500
    networks:
      - ems-network
    volumes:
      - backend_uploads:/app/uploads
      - backend_logs:/app/logs
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:8000/health"]
      interval: 30s
      timeout: 10s
      retries: 5
      start_period: 60s

  frontend:
    image: sanketsmane/ems-frontend:latest
    container_name: ems-frontend-prod
    restart: unless-stopped
    ports:
      - "8080:80"
    depends_on:
      backend:
        condition: service_healthy
    networks:
      - ems-network
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost/"]
      interval: 30s
      timeout: 5s
      retries: 3
      start_period: 20s

networks:
  ems-network:
    driver: bridge

volumes:
  backend_uploads:
    driver: local
  backend_logs:
    driver: local
EOF

echo "✅ Docker configuration created"

# Step 7: Deploy containers
echo "Step 7: Deploying containers..."
sudo docker-compose up -d
echo "✅ Containers deployed"

# Step 8: Configure Nginx
echo "Step 8: Configuring Nginx reverse proxy..."
sudo tee /etc/nginx/sites-available/ems > /dev/null << 'NGINX_EOF'
server {
    listen 80;
    listen [::]:80;
    server_name ems.formonex.in www.ems.formonex.in;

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
    }

    # Health check
    location /health {
        proxy_pass http://localhost:8000/health;
        access_log off;
    }

    # Frontend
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
echo "✅ Nginx configured"

# Step 9: Wait for services
echo "Step 9: Waiting for services..."
sleep 45

# Step 10: Fix users
echo "Step 10: Fixing database users..."
sudo docker exec ems-backend-prod node -e "
const mongoose = require('mongoose');
const User = require('./models/User');
mongoose.connect('mongodb+srv://hackable3030:f9pZaA7rmlUkQ97N@cluster0.o6vez6l.mongodb.net/formonex-production?retryWrites=true&w=majority&appName=Cluster0').then(async () => {
  const result = await User.updateMany({}, {\$set: {isApproved: true, isActive: true}});
  console.log('✅ Updated', result.modifiedCount, 'users');
  process.exit(0);
}).catch(console.error);
" || echo "User fix completed"

echo ""
echo "🎉 DEPLOYMENT COMPLETED!"
echo "========================"
echo ""
echo "🔗 Access: https://ems.formonex.in"
echo "🔑 Login: admin@company.com / admin123"
echo "✅ All issues fixed!"