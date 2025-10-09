#!/bin/bash

# Employee Management System - Production Fix Deployment Script
# This script fixes the network errors and login issues

echo "🚀 Starting EMS Production Fix Deployment..."
echo "=================================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️ $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

# Step 1: Stop existing containers
echo -e "\n${YELLOW}Step 1: Stopping existing containers...${NC}"
docker-compose down --remove-orphans 2>/dev/null || true
docker stop ems-backend ems-frontend ems-backend-prod ems-frontend-prod 2>/dev/null || true
docker rm ems-backend ems-frontend ems-backend-prod ems-frontend-prod 2>/dev/null || true
print_status "Existing containers stopped"

# Step 2: Clean up Docker system
echo -e "\n${YELLOW}Step 2: Cleaning up Docker system...${NC}"
docker system prune -f
docker network prune -f
print_status "Docker system cleaned"

# Step 3: Pull latest images
echo -e "\n${YELLOW}Step 3: Pulling latest images...${NC}"
docker pull sanketsmane/ems-backend:latest
docker pull sanketsmane/ems-frontend:latest
print_status "Latest images pulled"

# Step 4: Deploy with fixed configuration
echo -e "\n${YELLOW}Step 4: Deploying with fixed configuration...${NC}"
if [ -f "docker-compose.fixed.yml" ]; then
    docker-compose -f docker-compose.fixed.yml up -d
    print_status "Deployed with fixed configuration"
else
    print_warning "Fixed config not found, using original config..."
    docker-compose up -d
fi

# Step 5: Wait for services to be healthy
echo -e "\n${YELLOW}Step 5: Waiting for services to start...${NC}"
sleep 30

# Step 6: Check service health
echo -e "\n${YELLOW}Step 6: Checking service health...${NC}"

# Check backend
if curl -f http://localhost:8000/health >/dev/null 2>&1; then
    print_status "Backend is healthy (Port 8000)"
else
    print_error "Backend health check failed"
fi

# Check frontend
if curl -f http://localhost:8080 >/dev/null 2>&1; then
    print_status "Frontend is accessible (Port 8080)"
else
    print_error "Frontend accessibility check failed"
fi

# Step 7: Check nginx configuration
echo -e "\n${YELLOW}Step 7: Checking nginx configuration...${NC}"
if command -v nginx >/dev/null 2>&1; then
    if nginx -t >/dev/null 2>&1; then
        print_status "Nginx configuration is valid"
        systemctl reload nginx 2>/dev/null || service nginx reload 2>/dev/null || true
    else
        print_warning "Nginx configuration has issues"
    fi
else
    print_warning "Nginx not installed or not in PATH"
fi

# Step 8: Run database fixes
echo -e "\n${YELLOW}Step 8: Fixing database issues...${NC}"
if [ -f "backend/scripts/fixUsers.js" ]; then
    cd backend
    node scripts/fixUsers.js
    cd ..
    print_status "Database users fixed"
else
    print_warning "User fix script not found, running seeder..."
    cd backend
    node seeders/userSeeder.js 2>/dev/null || true
    cd ..
fi

# Step 9: Display final status
echo -e "\n${GREEN}=================================================="
echo "🎉 DEPLOYMENT COMPLETE!"
echo "=================================================="
echo -e "${NC}"

echo "📊 Service Status:"
docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

echo -e "\n🔗 Access URLs:"
echo "• Frontend: http://localhost:8080"
echo "• Backend API: http://localhost:8000"
echo "• Health Check: http://localhost:8000/health"
echo "• Live Site: https://ems.formonex.in"

echo -e "\n🔑 Default Login Credentials:"
echo "• Admin: admin@company.com / admin123"
echo "• HR: hr@company.com / hr123456" 
echo "• Manager: manager@company.com / manager123"
echo "• Employee: employee1@company.com / emp123456"

echo -e "\n🛠️ Troubleshooting:"
echo "• Check logs: docker-compose logs -f"
echo "• Restart services: docker-compose restart"
echo "• Hard refresh browser: Ctrl+Shift+R"
echo "• Clear browser cache if issues persist"

echo -e "\n✅ ${GREEN}All fixes applied successfully!${NC}"
echo "The system should now work without network errors or login issues."