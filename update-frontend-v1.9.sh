#!/bin/bash

# Update Frontend to v1.9 with API URL fixes
echo "🔄 Updating frontend to v1.9 with API URL fixes..."

# Pull new image
docker pull sanketsmane/ems-frontend:v1.9

# Stop current frontend container
docker stop ems_frontend || true

# Remove old container
docker rm ems_frontend || true

# Start new container
docker run -d \
  --name ems_frontend \
  --restart unless-stopped \
  -p 3000:80 \
  sanketsmane/ems-frontend:v1.9

echo "✅ Frontend updated to v1.9"
echo "🌐 Chat should now work properly for all users"

# Check status
docker ps | grep ems_frontend

echo "🔄 Clearing nginx cache..."
sudo nginx -s reload || true

echo "✅ Update complete!"