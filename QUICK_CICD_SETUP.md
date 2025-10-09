🚀 **EMS CI/CD Pipeline Setup - Final Step**

## Your CI/CD pipeline is ready! You just need to configure GitHub secrets.

### Quick Setup Steps:

1. **Go to your GitHub repository**: `Employee-Management-System_React`
2. **Click**: Settings → Secrets and variables → Actions
3. **Add these 8 secrets** (click "New repository secret" for each):

---

## 🔐 Copy-Paste Ready Secrets:

### Secret 1: DOCKER_USERNAME
```
sanketsmane
```

### Secret 2: DOCKER_PASSWORD
```
[Your Docker Hub access token - get from https://hub.docker.com/settings/security]
```

### Secret 3: AWS_PEM_KEY
```
-----BEGIN RSA PRIVATE KEY-----
MIIEpAIBAAKCAQEAwI8kGzIskGXadmfYAa3DfDvTNu6i+sCXUUiymTvQLNUQR9so
UUoKmZ+E6zXm25fg7FGapU93ZNvoC5bUDB9s/9BDhN4xz6SzlQcIpaXmiSqqSreI
YIbx6+1kQI1XEV9OWqhOpYOUHRnWX4JmmCcsjLCIPRWtbK6B+sUuPT2LucfbHhQL
HNpp4F4g480FxxHF9aZpKv7Rd2U6dfYSj9WckJrNi3rvT7kO3GVmZJSK28g1pRnW
BIfrs/lgJ7C/xsF/WXRXIpA104bPMD64V12YqI9VyXsw/sevrPNHjRyYyU6hBnfe
i5Pdz7IA+iESMmXsWz/Oqwjhfe0n3HpejMlccwIDAQABAoIBAGATS2WSXC/T0fOA
DoOP6liDFPh0irbn/tfcmNfhwxWLXSstCum8MpvBvrUI2N254symTq2qf5zAKAAY
SkaeK2lbxUR3BI1g1QVHVCYqJ2NK+Vp8Rjw7OFuJv5qBqu6NCfArx8nHY9A9Qvu2
eW/zI8QylFc+CKCQVWQEm/SMT7nqQyzhqlz5RMqsYNuS4meEeT0aqOrDk8xTeLED
Lk0wzy6WtLv0S6zr7of/acXEBrdUxYDr16mcfItmY1gxhD+yGETUQsKKFE3CwUuV
3RnnbjOcUx+46Q9UBwX0SXAVoRRuV6F7xH9Fa+WGGjng1gLryGotoBvuR411VKxE
jX8fNDkCgYEA4nYBHQ0HupBszB0vmAM4SpjhGl+teMytTnvaJAxQ8dWj2AZO+tSk
gwRj2TpgmUsoMWPR4kIT5JwZL/7SmbgYG47vTRZFiwR+ggiWNZGlGcdK87jJjzJq
lxofgWn5D4VpTBELSZjoJl6oEo73pykWIrLiiZiHNrOj+4mOpCMkqi0CgYEA2a0V
8zNQjaHnLDzbr15pCz0sel31Z/sqv9dZcww4IrrbH96uJWcEhEwUO7HtgqIcd6wc
2VtQIW5M6Ud+79kDyJcCNliSG6IsAEmKdTLeRQgANdjDadG1zbB/Jbvtw/NpGd3r
HTIKCfOgU/30bLCwbRSJgFdX/1xmK7FiMr8pZR8CgYEAxuyhTcOEZn03FJUOmZk6
eUyRb3lcCCDCm45vr/qhn8zqf3gLKIpheDUDAG4nLIC4baohU353uvjjpyVQGXd8
tbh4vF4z+EmaVt70E1o8jMhjLnPDmeXPe6uWwTc1cEzgkdDm+V83jXzYZnTvVgbh
StmX5QX2wDZMdUf/5G56ZoECgYEAmK3fB4amqbE2BMFrFcaSx19RI0NkLlrt0UGr
bBbWCQYnTGNUosdvU5xJVNWoUkiCzy3ZzltOCSTkrXuIfZMqJDhHRPc7BEbrtgff
JfVYEfNasmooJsEBVBTIGh+G1jqVLZ+Kmh/PCsvnWQJ3vwTvupL9HxgkkOiugVca
GZ4b2uECgYAVxf1G/2ZVglE2Ep11+cMr1Emzivj6E6DfP4wSU7GynEaHQrQSccfl
Ku4h3Etrfx6KToNik3ca+wpHxJ9PaUQvsqtTouiIuIMOZV3dK9gId6II1bXEl1oK
vwdYuMXjbplgbTtNT9MVPRfovsze6ZhlJWy/WO9RWvHGduirmhEmNg==
-----END RSA PRIVATE KEY-----
```

### Secret 4: MONGODB_URI
```
mongodb+srv://sanket07:sanket07@cluster0.gx2r6.mongodb.net/ems?retryWrites=true&w=majority&appName=Cluster0
```

### Secret 5: JWT_SECRET
```
ems-jwt-secret-key-2024-production-formonex
```

### Secret 6: EMAIL_USER
```
formonexsolutions@gmail.com
```

### Secret 7: EMAIL_PASS
```
[Your Gmail App Password - generate at https://myaccount.google.com/security]
```

### Secret 8: CLOUDINARY_CLOUD_NAME
```
dz1nsgx29
```

### Secret 9: CLOUDINARY_API_KEY
```
[Your Cloudinary API Key - get from https://cloudinary.com/console]
```

### Secret 10: CLOUDINARY_API_SECRET
```
[Your Cloudinary API Secret - get from https://cloudinary.com/console]
```

---

## 🎯 Missing Information You Need to Get:

1. **Docker Hub Access Token**: 
   - Go to https://hub.docker.com/settings/security
   - Click "New Access Token" 
   - Name it "EMS-CI-CD"
   - Copy the token

2. **Gmail App Password**:
   - Go to https://myaccount.google.com/security
   - Enable 2-Factor Authentication if not enabled
   - Click "App passwords" 
   - Generate password for "Mail"

3. **Cloudinary API Key & Secret**:
   - Go to https://cloudinary.com/console
   - Copy API Key and API Secret from dashboard

---

## 🚀 After Adding All Secrets:

Simply **push any change to your main branch** or go to **GitHub Actions tab** and click **"Run workflow"** to trigger your first automated deployment!

### What will happen:
1. ✅ **Build & Test** - Installs dependencies, builds frontend
2. ✅ **Docker Images** - Builds and pushes to Docker Hub  
3. ✅ **AWS Deployment** - Deploys to your server automatically
4. 🌐 **Live Site**: https://ems.formonex.in

### Default Login:
- **Email**: admin@company.com
- **Password**: admin123

---

**That's it! Your project will be deployed automatically every time you push to the main branch! 🎉**