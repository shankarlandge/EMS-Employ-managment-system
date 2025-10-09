# 🚀 EMS Formonex - Production Deployment Package

## 📋 **DEPLOYMENT BRIEF**

**Project:** Employee Management System (Formonex)  
**Status:** ✅ Ready for Production Deployment  
**Date:** October 8, 2025  
**Environment:** AWS EC2 Ubuntu Server  
**Domain:** https://ems.formonex.in  

---

## 🐳 **DOCKER IMAGES**

### **Latest Production Images Available on Docker Hub:**

```bash
# Backend Image (Fixed Version)
sanketsmane/ems-backend:latest
# Size: ~200MB | Node.js 20 | Production-ready

# Frontend Image (Fixed Version) 
sanketsmane/ems-frontend:latest
# Size: ~25MB | Nginx Alpine | SPA Optimized
```

### **Image Tags:**
- `latest` - Current stable production version (October 8, 2025)
- `fixed-20251003` - Timestamped version with all bug fixes

---

## ⚡ **QUICK DEPLOYMENT COMMAND**

```bash
# Pull and deploy latest images
docker pull sanketsmane/ems-backend:latest && docker pull sanketsmane/ems-frontend:latest
```

---

## 🏗️ **PRODUCTION ARCHITECTURE**

```
Internet → Nginx (Port 80) → Frontend Container (Port 8080) → Backend Container (Port 8000) → MongoDB Atlas
```

### **Port Configuration:**
- **Frontend:** 8080 → 80 (via Nginx proxy)
- **Backend:** 8000 (internal + external access)
- **Nginx:** 80 (public HTTP endpoint)

---

## 📦 **COMPLETE DOCKER COMPOSE CONFIGURATION**

```yaml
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
```

---

## 🌐 **NGINX CONFIGURATION**

**File:** `/etc/nginx/sites-available/ems`

```nginx
server {
    listen 80;
    listen [::]:80;
    server_name ems.formonex.in www.ems.formonex.in;

    # Security headers
    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-XSS-Protection "1; mode=block" always;

    # API routes - proxy to backend
    location /api/ {
        proxy_pass http://localhost:8000/api/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_buffering off;
    }

    # Health check endpoint
    location /health {
        proxy_pass http://localhost:8000/health;
        access_log off;
    }

    # Main frontend - proxy to frontend container
    location / {
        proxy_pass http://localhost:8080;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}

# Redirect www to non-www
server {
    listen 80;
    listen [::]:80;
    server_name www.ems.formonex.in;
    return 301 http://ems.formonex.in$request_uri;
}
```

---

## 🚀 **DEPLOYMENT STEPS**

### **1. Server Preparation**
```bash
# Update system
sudo apt update && sudo apt upgrade -y

# Install Docker & Nginx
sudo apt install -y docker.io docker-compose nginx curl
sudo systemctl start docker && sudo systemctl enable docker
sudo systemctl enable nginx
```

### **2. Deploy Application**
```bash
# Clean existing containers
sudo docker-compose down --remove-orphans
sudo docker system prune -f

# Pull latest images
sudo docker pull sanketsmane/ems-backend:latest
sudo docker pull sanketsmane/ems-frontend:latest

# Deploy with docker-compose.yml (provided above)
sudo docker-compose up -d
```

### **3. Configure Nginx**
```bash
# Create nginx config (content above)
sudo nano /etc/nginx/sites-available/ems

# Enable site
sudo ln -sf /etc/nginx/sites-available/ems /etc/nginx/sites-enabled/
sudo rm -f /etc/nginx/sites-enabled/default

# Test and reload
sudo nginx -t && sudo systemctl reload nginx
```

### **4. Post-deployment Setup**
```bash
# Wait for services
sleep 60

# Fix database users (ensure all users are approved)
sudo docker exec ems-backend-prod node -e "
const mongoose = require('mongoose');
const User = require('./models/User');
mongoose.connect('mongodb+srv://hackable3030:f9pZaA7rmlUkQ97N@cluster0.o6vez6l.mongodb.net/formonex-production?retryWrites=true&w=majority&appName=Cluster0').then(async () => {
  await User.updateMany({}, {\$set: {isApproved: true, isActive: true}});
  console.log('✅ Users approved');
  process.exit(0);
}).catch(console.error);
"
```

---

## 🔍 **HEALTH CHECKS**

### **Backend Health:**
```bash
curl http://localhost:8000/health
# Expected: {"status":"OK","timestamp":"..."}
```

### **Frontend Health:**
```bash
curl -I http://localhost:8080
# Expected: HTTP/1.1 200 OK
```

### **Live Site:**
```bash
curl -I https://ems.formonex.in
# Expected: HTTP/1.1 200 OK
```

---

## 🔑 **DEFAULT LOGIN CREDENTIALS**

| Role | Email | Password |
|------|-------|----------|
| **Admin** | admin@company.com | admin123 |
| **HR** | hr@company.com | hr123456 |
| **Manager** | manager@company.com | manager123 |
| **Team Lead** | teamlead@company.com | lead123456 |
| **Employee** | employee1@company.com | emp123456 |

---

## 📊 **MONITORING & LOGS**

```bash
# Container status
docker ps

# Application logs
docker logs ems-backend-prod -f
docker logs ems-frontend-prod -f

# System resources
docker stats

# Nginx logs
sudo tail -f /var/log/nginx/access.log
sudo tail -f /var/log/nginx/error.log
```

---

## 🛠️ **MANAGEMENT COMMANDS**

```bash
# Restart services
sudo docker-compose restart

# Update to latest images
sudo docker-compose pull && sudo docker-compose up -d

# Stop services
sudo docker-compose down

# View service status
sudo docker-compose ps
```

---

## 🔧 **TROUBLESHOOTING**

### **Common Issues & Solutions:**

**Issue:** Containers won't start
```bash
# Check logs
docker logs ems-backend-prod
docker logs ems-frontend-prod

# Check ports
sudo netstat -tlnp | grep :8000
sudo netstat -tlnp | grep :8080
```

**Issue:** 502 Bad Gateway
```bash
# Check nginx config
sudo nginx -t

# Check backend health
curl localhost:8000/health

# Restart nginx
sudo systemctl restart nginx
```

**Issue:** Login failures
```bash
# Check database connection in backend logs
docker logs ems-backend-prod | grep -i mongodb

# Re-run user fix script
docker exec ems-backend-prod node -e "..." # (user fix script above)
```

---

## 📋 **SERVER REQUIREMENTS**

- **OS:** Ubuntu 20.04+ LTS
- **RAM:** Minimum 2GB (Recommended 4GB+)
- **Storage:** Minimum 20GB
- **CPU:** 2+ cores
- **Network:** Open ports 80, 443, 8000, 8080
- **Domain:** ems.formonex.in pointing to server IP

---

## 🎯 **SUCCESS CRITERIA**

After deployment, verify:
- ✅ https://ems.formonex.in loads correctly
- ✅ Admin login works (admin@company.com / admin123)
- ✅ Dashboard displays data
- ✅ All modules functional (Attendance, Leaves, Users, etc.)
- ✅ No network/CORS errors in browser console
- ✅ Backend health check passes
- ✅ Email notifications working

---

## 📞 **SUPPORT CONTACT**

**Developer:** Sanket Mane  
**Email:** contactsanket1@gmail.com  
**Repository:** https://github.com/SanketsMane/Employee-Management-System_React  

---

## 🔒 **SECURITY NOTES**

- All passwords are temporary - change after first login
- MongoDB connection uses Atlas (cloud) - secure by default
- JWT secrets should be rotated periodically
- Enable HTTPS/SSL certificates after deployment
- Regular security updates recommended

---

**🎉 Ready for Production Deployment!**  
*All images tested and fixes applied - October 8, 2025*