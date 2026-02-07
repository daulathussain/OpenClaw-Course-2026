# OpenClaw VPS Setup - Complete Beginner's Guide

## Project Overview

You want to build a **global OpenClaw service** that:

1. Runs on Hostinger VPS with Docker
2. Has a custom domain with SSL certificate
3. Provides real-time streaming/live view of AI decision-making
4. Can connect to any frontend application
5. Shows step-by-step progress as OpenClaw works

---

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────────┐
│                        YOUR SETUP                                │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  ┌──────────────────┐         ┌──────────────────────────────┐  │
│  │   Frontend App   │ ──────> │     Hostinger VPS Server     │  │
│  │  (OpenClaw-App)  │ WebSocket│                              │  │
│  │                  │ <────── │  ┌────────────────────────┐  │  │
│  │  - React/Next.js │   REST  │  │   Docker Environment   │  │  │
│  │  - Real-time UI  │         │  │                        │  │  │
│  │  - Live Progress │         │  │  ┌──────────────────┐  │  │  │
│  └──────────────────┘         │  │  │ OpenClaw Gateway │  │  │  │
│                               │  │  │   Port: 18789    │  │  │  │
│                               │  │  └──────────────────┘  │  │  │
│                               │  │                        │  │  │
│                               │  │  ┌──────────────────┐  │  │  │
│                               │  │  │  Nginx Reverse   │  │  │  │
│                               │  │  │  Proxy + SSL     │  │  │  │
│                               │  │  │   Port: 443      │  │  │  │
│                               │  │  └──────────────────┘  │  │  │
│                               │  └────────────────────────┘  │  │
│                               │                              │  │
│                               │  Domain: openclaw.yourdomain │  │
│                               │  SSL: Let's Encrypt          │  │
│                               └──────────────────────────────┘  │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

---

## PHASE 1: BUY HOSTINGER VPS (Step-by-Step)

### Step 1.1: Go to Hostinger Website

1. Open your browser
2. Go to: **https://www.hostg.xyz/aff_c?offer_id=6&aff_id=139422**

### Step 1.2: Choose VPS Plan

**Recommended Plan: KVM 2** (for OpenClaw)

| Feature   | KVM 1 (Basic) | KVM 2 (Recommended) | KVM 4 (Better) |
| --------- | ------------- | ------------------- | -------------- |
| RAM       | 4 GB          | 8 GB                | 16 GB          |
| CPU       | 1 vCPU        | 2 vCPU              | 4 vCPU         |
| Storage   | 50 GB NVMe    | 100 GB NVMe         | 200 GB NVMe    |
| Bandwidth | 1 TB          | 2 TB                | 4 TB           |
| Price     | ~$5.99/mo     | ~$9.99/mo           | ~$15.99/mo     |

**Why KVM 2?**

- OpenClaw needs minimum 2GB RAM (4GB recommended)
- Docker containers need extra resources
- AI processing requires decent CPU
- You'll have room for growth

### Step 1.3: Purchase Process

1. Click "Add to Cart" on KVM 2
2. Choose billing period (12 months is cheaper per month)
3. Create Hostinger account or login
4. Complete payment (Credit Card / PayPal)

### Step 1.4: VPS Configuration (After Purchase)

1. Go to Hostinger Dashboard → hPanel
2. Click "VPS" in left menu
3. Click "Setup" on your new VPS
4. **Choose OS**: Ubuntu 24.04 LTS (64-bit)
5. **Set Root Password**: Create a STRONG password (save it!)
6. **Set Hostname**: openclaw-server
7. Click "Continue" and wait for setup (~5 minutes)

### Step 1.5: Get Your VPS Details

After setup, note down:

- **IP Address**: xxx.xxx.xxx.xxx
- **Root Password**: (what you created)
- **SSH Port**: 22 (default)

---

## PHASE 2: CONNECT TO YOUR VPS

### Step 2.1: Install SSH Client

**On Windows:**

- Download and install PuTTY: https://www.putty.org/
- Or use Windows Terminal (built-in on Windows 10/11)

**On Mac/Linux:**

- Terminal is already installed (use it directly)

### Step 2.2: Connect via SSH

**Using Terminal (Mac/Linux/Windows Terminal):**

```bash
ssh root@YOUR_VPS_IP_ADDRESS
```

**Using PuTTY (Windows):**

1. Open PuTTY
2. Host Name: YOUR_VPS_IP_ADDRESS
3. Port: 22
4. Click "Open"
5. Login as: root
6. Password: (your root password)

### Step 2.3: First Login - You'll See

```
Welcome to Ubuntu 24.04 LTS
root@openclaw-server:~#
```

**Congratulations! You're now connected to your VPS!**

---

## PHASE 3: INITIAL SERVER SETUP

### Step 3.1: Update System

```bash
apt update && apt upgrade -y
```

### Step 3.2: Create Non-Root User (Security Best Practice)

```bash
adduser openclaw
usermod -aG sudo openclaw
```

- Enter a password when prompted
- Press Enter for all other questions

### Step 3.3: Enable Firewall

```bash
ufw allow OpenSSH
ufw allow 80/tcp
ufw allow 443/tcp
ufw allow 18789/tcp
ufw enable
```

Type `y` when asked to proceed.

### Step 3.4: Install Essential Packages

```bash
apt install -y curl wget git nano unzip software-properties-common
```

---

## PHASE 4: INSTALL DOCKER

### Step 4.1: Install Docker

```bash
curl -fsSL https://get.docker.com -o get-docker.sh
sh get-docker.sh
```

### Step 4.2: Install Docker Compose

```bash
apt install -y docker-compose-plugin
```

### Step 4.3: Add User to Docker Group

```bash
usermod -aG docker openclaw
```

### Step 4.4: Verify Installation

```bash
docker --version
docker compose version
```

You should see version numbers like:

```
Docker version 24.x.x
Docker Compose version v2.x.x
```

---

## PHASE 5: INSTALL OPENCLAW

### Step 5.1: Switch to OpenClaw User

```bash
su - openclaw
```

### Step 5.2: Clone OpenClaw Repository

```bash
git clone https://github.com/openclaw/openclaw.git
cd openclaw
```

### Step 5.3: Run Docker Setup

```bash
./docker-setup.sh
```

### Step 5.4: During Onboarding Wizard

1. **Gateway Mode**: Select "LAN" (for external access)
2. **AI Provider**: Choose "Anthropic API Key" or "OpenAI API Key"
3. **API Key**: Paste your AI provider API key
4. Follow remaining prompts

### Step 5.5: Verify OpenClaw is Running

```bash
docker compose ps
```

You should see:

```
NAME                STATUS
openclaw-gateway    Up (running)
```

### Step 5.6: Get Gateway Token (Save This!)

```bash
cat ~/.openclaw/.env | grep OPENCLAW_GATEWAY_TOKEN
```

---

## PHASE 6: DOMAIN & SSL SETUP

### Step 6.1: Buy/Configure Domain at Hostinger

**If you don't have a domain:**

1. Go to Hostinger Dashboard
2. Click "Domains" → "Register New Domain"
3. Search for your desired domain
4. Purchase it

**If you already have a domain:**

1. Go to Hostinger Dashboard
2. Click "Domains" → Your domain
3. Click "DNS / Nameservers"

### Step 6.2: Add DNS Records

Add these DNS records:

| Type | Name     | Value       | TTL  |
| ---- | -------- | ----------- | ---- |
| A    | @        | YOUR_VPS_IP | 3600 |
| A    | api      | YOUR_VPS_IP | 3600 |
| A    | openclaw | YOUR_VPS_IP | 3600 |

Wait 5-30 minutes for DNS propagation.

### Step 6.3: Install Nginx (Reverse Proxy)

```bash
sudo apt install -y nginx
```

### Step 6.4: Install Certbot (SSL)

```bash
sudo apt install -y certbot python3-certbot-nginx
```

### Step 6.5: Create Nginx Configuration

```bash
sudo nano /etc/nginx/sites-available/openclaw
```

Paste this configuration:

```nginx
server {
    listen 80;
    server_name openclaw.yourdomain.com;

    location / {
        proxy_pass http://127.0.0.1:18789;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;

        # WebSocket support
        proxy_read_timeout 86400;
        proxy_send_timeout 86400;
    }
}
```

**Replace `openclaw.yourdomain.com` with your actual domain!**

### Step 6.6: Enable the Site

```bash
sudo ln -s /etc/nginx/sites-available/openclaw /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl restart nginx
```

### Step 6.7: Get SSL Certificate

```bash
sudo certbot --nginx -d openclaw.yourdomain.com
```

- Enter your email
- Agree to terms
- Choose "Redirect HTTP to HTTPS" (option 2)

**Your domain is now secured with SSL!**

---

## PHASE 7: CONFIGURE FOR EXTERNAL ACCESS

### Step 7.1: Update OpenClaw Gateway Binding

```bash
nano ~/.openclaw/config.json5
```

Ensure gateway binds to all interfaces:

```json5
{
  gateway: {
    bind: '0.0.0.0',
    port: 18789,
  },
}
```

### Step 7.2: Restart OpenClaw

```bash
cd ~/openclaw
docker compose restart openclaw-gateway
```

### Step 7.3: Test Access

Open in browser:

```
https://openclaw.yourdomain.com
```

You should see the OpenClaw Control UI!

---

## PHASE 8: API ENDPOINTS FOR FRONTEND

### Available Endpoints

| Endpoint                     | Method | Description          |
| ---------------------------- | ------ | -------------------- |
| `/api/health`                | GET    | Check server status  |
| `/api/chat`                  | POST   | Send message to AI   |
| `/api/sessions`              | GET    | List active sessions |
| `/api/sessions/:id`          | GET    | Get session details  |
| `/api/sessions/:id/messages` | GET    | Get session messages |

### WebSocket Connection

```
wss://openclaw.yourdomain.com/ws
```

### Authentication Header

```
Authorization: Bearer YOUR_GATEWAY_TOKEN
```

---

## PHASE 9: WHAT WE'LL BUILD IN FRONTEND (OpenClaw-App)

The frontend application will include:

1. **Dashboard**: Overview of all sessions
2. **Chat Interface**: Send tasks to OpenClaw
3. **Live Progress View**: Real-time streaming of AI decisions
4. **Step-by-Step Display**: Visual breakdown of actions
5. **Log Viewer**: See all AI reasoning
6. **Settings**: Configure API keys and preferences

---

## FILES WE'LL CREATE

### In `/Hostinger` Folder:

- `docker-compose.yml` - Docker configuration
- `nginx.conf` - Nginx reverse proxy config
- `.env.example` - Environment variables template
- `setup.sh` - Automated setup script
- `SETUP-PLAN.md` - This document

### In `/OpenClaw-App` Folder:

- Full React/Next.js application
- WebSocket client for real-time updates
- API integration layer
- Live progress components
- Responsive UI

---

## ESTIMATED COSTS

| Item                      | Monthly Cost          |
| ------------------------- | --------------------- |
| Hostinger VPS KVM 2       | ~$9.99                |
| Domain (.com)             | ~$12/year = $1/mo     |
| AI API (Anthropic/OpenAI) | ~$20-50 (usage based) |
| **Total**                 | **~$30-60/month**     |

---

## NEXT STEPS

After you approve this plan, I will:

1. **Create all Hostinger setup files** (Docker, Nginx, scripts)
2. **Create the Frontend application** with real-time features
3. **Provide copy-paste commands** for each step

---

## Questions Before Proceeding

1. Do you already have a Hostinger account?
2. Do you have a domain name, or need to buy one?
3. Which AI provider will you use? (Anthropic Claude / OpenAI GPT)
4. What domain name do you want to use for OpenClaw?

---

## Sources & References

- [OpenClaw Official](https://openclaw.ai/)
- [OpenClaw GitHub](https://github.com/openclaw/openclaw)
- [OpenClaw Docker Docs](https://docs.openclaw.ai/install/docker)
- [Hostinger OpenClaw Tutorial](https://www.hostinger.com/tutorials/how-to-set-up-openclaw)
- [DigitalOcean OpenClaw Guide](https://www.digitalocean.com/community/tutorials/how-to-run-openclaw)
- [Vultr OpenClaw Deployment](https://docs.vultr.com/how-to-deploy-openclaw-autonomous-ai-agent-platform)
