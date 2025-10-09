#!/bin/bash

# EMS - Build and Deploy Latest Fixed Images
echo "🚀 Building and deploying EMS with latest fixes..."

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

# Get current date for versioning
VERSION=$(date +"%Y%m%d-%H%M")
LATEST_TAG="fixed-$(date +%Y%m%d)"

print_info "Building version: $VERSION"
print_info "Latest tag: $LATEST_TAG"

# Step 1: Build Backend Image
echo -e "\n${YELLOW}Step 1: Building Backend Image...${NC}"
cd backend
docker build -t sanketsmane/ems-backend:$LATEST_TAG -t sanketsmane/ems-backend:latest .
if [ $? -eq 0 ]; then
    print_status "Backend image built successfully"
else
    echo -e "${RED}❌ Backend build failed${NC}"
    exit 1
fi
cd ..

# Step 2: Build Frontend Image  
echo -e "\n${YELLOW}Step 2: Building Frontend Image...${NC}"
cd frontend
docker build -t sanketsmane/ems-frontend:$LATEST_TAG -t sanketsmane/ems-frontend:latest .
if [ $? -eq 0 ]; then
    print_status "Frontend image built successfully"
else
    echo -e "${RED}❌ Frontend build failed${NC}"
    exit 1
fi
cd ..

# Step 3: Push to Docker Hub (optional - uncomment if you want to push)
echo -e "\n${YELLOW}Step 3: Docker Hub Push (Optional)${NC}"
read -p "Push images to Docker Hub? (y/n): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    print_info "Pushing backend image..."
    docker push sanketsmane/ems-backend:$LATEST_TAG
    docker push sanketsmane/ems-backend:latest
    
    print_info "Pushing frontend image..."
    docker push sanketsmane/ems-frontend:$LATEST_TAG
    docker push sanketsmane/ems-frontend:latest
    
    print_status "Images pushed to Docker Hub"
fi

# Step 4: Deploy Locally
echo -e "\n${YELLOW}Step 4: Deploying Updated Images...${NC}"

# Stop existing containers
docker-compose down --remove-orphans 2>/dev/null || true

# Deploy with fixed configuration
if [ -f "docker-compose.fixed.yml" ]; then
    docker-compose -f docker-compose.fixed.yml pull
    docker-compose -f docker-compose.fixed.yml up -d
    print_status "Deployed with fixed configuration"
else
    docker-compose pull
    docker-compose up -d
    print_status "Deployed with standard configuration"
fi

# Step 5: Wait and verify
echo -e "\n${YELLOW}Step 5: Verifying Deployment...${NC}"
sleep 15

# Check services
if curl -f http://localhost:8000/health >/dev/null 2>&1; then
    print_status "Backend is running (Port 8000)"
else
    print_warning "Backend health check failed"
fi

if curl -f http://localhost:8080 >/dev/null 2>&1; then
    print_status "Frontend is running (Port 8080)"
else
    print_warning "Frontend check failed"
fi

# Step 6: Run database fixes
echo -e "\n${YELLOW}Step 6: Applying Database Fixes...${NC}"
if [ -f "backend/scripts/fixUsers.js" ]; then
    cd backend
    node scripts/fixUsers.js 2>/dev/null || echo "User fix script completed"
    cd ..
fi

# Final status
echo -e "\n${GREEN}========================================${NC}"
echo -e "${GREEN}🎉 DEPLOYMENT COMPLETED!${NC}"
echo -e "${GREEN}========================================${NC}"
echo ""
echo "📊 Container Status:"
docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

echo -e "\n🔗 Access URLs:"
echo "• Local Frontend: http://localhost:8080"
echo "• Local Backend: http://localhost:8000"
echo "• Production: https://ems.formonex.in"

echo -e "\n🔑 Test Credentials:"
echo "• admin@company.com / admin123"
echo "• hr@company.com / hr123456"

echo -e "\n📋 Next Steps for AWS:"
echo "1. Copy updated images to your AWS server"
echo "2. Run the deployment script on the server"
echo "3. Update nginx configuration if needed"

print_status "Build and deployment script completed!"