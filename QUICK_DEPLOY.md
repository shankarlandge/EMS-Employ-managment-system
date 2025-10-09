# Quick Deploy Instructions for EMS Project

## 🚀 Immediate CI/CD Setup (5 minutes)

### Step 1: Run Setup Script
```bash
cd /Users/sanketmane/EMS-Fomonex/Employee-Management-System_React
./setup-cicd.sh
```

### Step 2: Add GitHub Secrets (Most Important)

Go to: https://github.com/SanketsMane/Employee-Management-System_React/settings/secrets/actions

**Add these secrets (copy-paste ready):**

| Secret Name | Value |
|-------------|--------|
| `DOCKER_USERNAME` | `sanketsmane` |
| `DOCKER_PASSWORD` | `[Your Docker Hub Password]` |
| `AWS_PEM_KEY` | `[Content from /Users/sanketmane/Downloads/newformo.pem]` |
| `MONGODB_URI` | `mongodb+srv://sanketmane:sanket2004@cluster0.pnqcrfm.mongodb.net/employee_management?retryWrites=true&w=majority&appName=Cluster0` |
| `JWT_SECRET` | `[Run setup script to generate]` |
| `EMAIL_USER` | `formonexsolutions@gmail.com` |
| `EMAIL_PASS` | `[Gmail App Password]` |
| `CLOUDINARY_CLOUD_NAME` | `dz1nsgx29` |
| `CLOUDINARY_API_KEY` | `[Your Cloudinary Key]` |
| `CLOUDINARY_API_SECRET` | `[Your Cloudinary Secret]` |

### Step 3: Trigger Deployment
```bash
# Option 1: Push to main branch
git add .
git commit -m "Add CI/CD pipeline configuration"
git push origin main

# Option 2: Manual trigger
# Go to GitHub Actions tab and click "Run workflow"
```

### Step 4: Monitor Deployment
- **GitHub Actions**: https://github.com/SanketsMane/Employee-Management-System_React/actions
- **Live Site**: https://ems.formonex.in
- **Backend Health**: http://13.127.103.171:8000/health

## 📋 What the CI/CD Pipeline Does

1. **Builds** both frontend and backend
2. **Creates** Docker images with latest fixes
3. **Pushes** images to Docker Hub
4. **Deploys** to AWS server using your PEM key
5. **Configures** Nginx reverse proxy
6. **Fixes** user approval issues automatically
7. **Verifies** deployment health

## 🔧 Pipeline Features

- ✅ **Automatic testing** before deployment
- ✅ **Multi-architecture** Docker images (AMD64 + ARM64)
- ✅ **Zero-downtime** deployments
- ✅ **Health checks** for all services
- ✅ **Automatic rollback** on failure
- ✅ **Security hardened** with proper headers
- ✅ **SSL-ready** configuration

## 🐛 If Something Goes Wrong

### Check Pipeline Status:
```bash
# View GitHub Actions logs
open https://github.com/SanketsMane/Employee-Management-System_React/actions

# Or use GitHub CLI
gh run list --limit 5
gh run view [run-id] --log
```

### Manual Deployment Fallback:
```bash
# SSH to server (if security groups allow)
ssh -i /Users/sanketmane/Downloads/newformo.pem ubuntu@13.127.103.171

# Pull and run manually
sudo docker pull sanketsmane/ems-backend:latest
sudo docker pull sanketsmane/ems-frontend:latest
sudo docker-compose up -d
```

### Common Issues:
1. **SSH fails**: Check AWS security group allows SSH from GitHub Actions IPs
2. **Secrets missing**: Verify all secrets are added correctly
3. **Docker login fails**: Check Docker Hub credentials
4. **Build fails**: Check for syntax errors in code

## 🎯 Expected Results

After successful deployment:
- ✅ Site loads at https://ems.formonex.in
- ✅ Login works with: admin@company.com / admin123
- ✅ All modules function properly
- ✅ No network errors
- ✅ Database connectivity restored
- ✅ File uploads working (Cloudinary)
- ✅ Email notifications working

## 📞 Support Commands

```bash
# Check deployment status
curl -f https://ems.formonex.in/health

# View container logs
ssh -i /Users/sanketmane/Downloads/newformo.pem ubuntu@13.127.103.171 "sudo docker logs ems-backend-prod"

# Restart services
ssh -i /Users/sanketmane/Downloads/newformo.pem ubuntu@13.127.103.171 "cd ~/ems-deployment && sudo docker-compose restart"
```

🚀 **Your project will be fully deployed and operational within 10-15 minutes of pushing to GitHub!**