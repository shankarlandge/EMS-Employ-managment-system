# GitHub Secrets Setup Guide for EMS CI/CD Pipeline

## Required GitHub Secrets

To set up the CI/CD pipeline, you need to configure the following secrets in your GitHub repository:

### 1. Go to Repository Settings
- Navigate to your repository on GitHub
- Click on **Settings** tab
- In the left sidebar, click **Secrets and variables** → **Actions**

### 2. Add the following Repository Secrets:

#### Docker Hub Credentials
```
DOCKER_USERNAME = sanketsmane
DOCKER_PASSWORD = [Your Docker Hub Password/Token]
```

#### AWS Server Access
```
AWS_PEM_KEY = [Contents of your /Users/sanketmane/Downloads/newformo.pem file]
```

#### Database Configuration
```
MONGODB_URI = mongodb+srv://sanket07:sanket07@cluster0.gx2r6.mongodb.net/ems?retryWrites=true&w=majority&appName=Cluster0
```

#### JWT Configuration
```
JWT_SECRET = ems-jwt-secret-key-2024-production-formonex
```

#### Email Configuration (Gmail SMTP)
```
EMAIL_USER = formonexsolutions@gmail.com
EMAIL_PASS = [Gmail App Password]
```

#### Cloudinary Configuration
```
CLOUDINARY_CLOUD_NAME = dz1nsgx29
CLOUDINARY_API_KEY = [Your Cloudinary API Key]
CLOUDINARY_API_SECRET = [Your Cloudinary API Secret]
```

## How to Add Secrets

1. **Click "New repository secret"**
2. **Enter the secret name** (exactly as shown above)
3. **Paste the secret value**
4. **Click "Add secret"**

## Special Instructions

### For AWS_PEM_KEY Secret:
1. Open your PEM key file: `/Users/sanketmane/Downloads/newformo.pem`
2. Copy the ENTIRE contents including:
   ```
   -----BEGIN RSA PRIVATE KEY-----
   [key content]
   -----END RSA PRIVATE KEY-----
   ```
3. Paste it as the value for `AWS_PEM_KEY` secret

### For Gmail App Password:
1. Go to [Google Account Settings](https://myaccount.google.com/)
2. Security → 2-Step Verification → App passwords
3. Generate an app password for "Mail"
4. Use this 16-character password for `EMAIL_PASS`

### For JWT_SECRET:
Generate a strong random secret:
```bash
node -e "console.log(require('crypto').randomBytes(64).toString('hex'))"
```

## Verification Commands

After setting up secrets, you can verify them using GitHub CLI:

```bash
# List all secrets (names only)
gh secret list

# Test the pipeline
gh workflow run deploy.yml
```

## Pipeline Triggers

The CI/CD pipeline will automatically run when:
- ✅ Push to `main` branch
- ✅ Pull request to `main` branch  
- ✅ Manual trigger via GitHub Actions UI

## Pipeline Stages

1. **Build & Test** - Install dependencies, build frontend, run tests
2. **Docker Build** - Build and push Docker images to Docker Hub
3. **AWS Deploy** - Deploy containers to AWS server using PEM key
4. **Notification** - Send deployment status

## Monitoring Deployment

- **GitHub Actions**: Check the Actions tab for real-time progress
- **Live Site**: https://ems.formonex.in
- **Health Check**: http://13.127.103.171:8000/health
- **Docker Status**: SSH to server and run `docker ps`

## Troubleshooting

If deployment fails:

1. **Check GitHub Actions logs** for detailed error messages
2. **Verify all secrets** are correctly set
3. **Check AWS security groups** allow SSH (port 22) and HTTP/HTTPS (ports 80/443)
4. **Manual deployment** using the provided deployment scripts

## Security Notes

- ✅ PEM key is encrypted in GitHub Secrets
- ✅ All sensitive data is stored securely
- ✅ SSH connections use key-based authentication
- ✅ Docker images are built with multi-stage optimization
- ✅ Production environment variables are isolated