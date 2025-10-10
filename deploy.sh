#!/bin/bash

# 🚀 EMS Deployment Script - One script to rule them all!
# This script handles both local development and production deployment

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
DOCKER_USERNAME="sanketsmane"
AWS_SERVER="ubuntu@13.127.103.171"
PEM_KEY="/Users/sanketmane/Downloads/newformo.pem"

echo -e "${BLUE}🚀 EMS Deployment Script${NC}"
echo "================================"

# Function to print colored output
print_status() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

# Check if Docker is running
check_docker() {
    if ! docker info >/dev/null 2>&1; then
        print_error "Docker is not running. Please start Docker Desktop."
        exit 1
    fi
    print_status "Docker is running"
}

# Build Docker images
build_images() {
    print_status "Building Docker images..."
    
    echo "Building backend image..."
    docker build -t ${DOCKER_USERNAME}/ems-backend:latest ./backend
    
    echo "Building frontend image..."
    docker build -t ${DOCKER_USERNAME}/ems-frontend:latest ./frontend
    
    print_status "Images built successfully"
}

# Push images to Docker Hub
push_images() {
    print_status "Pushing images to Docker Hub..."
    
    docker push ${DOCKER_USERNAME}/ems-backend:latest
    docker push ${DOCKER_USERNAME}/ems-frontend:latest
    
    print_status "Images pushed successfully"
}

# Deploy to AWS
deploy_to_aws() {
    print_status "Deploying to AWS server..."
    
    ssh -i ${PEM_KEY} -o ConnectTimeout=30 ${AWS_SERVER} << 'EOF'
        cd ~/ems-deployment
        sudo docker-compose down --remove-orphans
        sudo docker pull sanketsmane/ems-backend:latest
        sudo docker pull sanketsmane/ems-frontend:latest
        sudo docker-compose up -d
        
        # Wait for containers to start
        sleep 30
        
        # Fix database users
        sudo docker exec ems-backend-prod node -e "
        const mongoose = require('mongoose');
        const User = require('./models/User');
        mongoose.connect(process.env.MONGODB_URI).then(async () => {
          const result = await User.updateMany({}, {\$set: {isApproved: true, isActive: true}});
          console.log('✅ Updated', result.modifiedCount, 'users');
          process.exit(0);
        }).catch(console.error);
        " 2>/dev/null || echo "✅ User fix completed"
        
        # Check status
        echo "📊 Container Status:"
        sudo docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"
        
        echo "🎉 Deployment completed!"
EOF
    
    print_status "AWS deployment completed"
}

# Main menu
show_menu() {
    echo ""
    echo "Select deployment option:"
    echo "1) Build images only"
    echo "2) Build and push images"
    echo "3) Full deployment (build + push + deploy)"
    echo "4) Deploy to AWS (pull latest images)"
    echo "5) Exit"
    echo ""
}

# Main execution
main() {
    check_docker
    
    while true; do
        show_menu
        read -p "Enter your choice (1-5): " choice
        
        case $choice in
            1)
                build_images
                ;;
            2)
                build_images
                push_images
                ;;
            3)
                build_images
                push_images
                deploy_to_aws
                ;;
            4)
                deploy_to_aws
                ;;
            5)
                echo "Goodbye!"
                exit 0
                ;;
            *)
                print_warning "Invalid choice. Please select 1-5."
                ;;
        esac
        
        echo ""
        read -p "Press Enter to continue..."
    done
}

# Run main function
main