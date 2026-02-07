# Step 6: Domain & SSL Certificate Setup

## Overview

Now we'll configure your domain and add a free SSL certificate for secure HTTPS connections.

**Time Required**: ~15-20 minutes (including DNS propagation)

---

## Step 6.1: Buy a Domain (If You Don't Have One)

### In Hostinger Dashboard:

1. Log in to https://www.hostg.xyz/aff_c?offer_id=6&aff_id=139422
2. Click **"Domains"** in the left sidebar
3. Click **"Register a new domain"**
4. Search for your desired domain name

### Suggested Domain Names:

```
yourbrand-ai.com
yourbrand-assistant.com
ai.yourbrand.com
openclaw.yourbrand.com
```

### Pricing:

| Extension | Price/Year |
| --------- | ---------- |
| .com      | ~$9-15     |
| .net      | ~$10-15    |
| .io       | ~$25-40    |
| .ai       | ~$50-80    |

### Complete Purchase:

1. Add domain to cart
2. Complete payment
3. Domain will appear in your dashboard

---

## Step 6.2: Configure DNS Records

### Go to DNS Settings:

1. In Hostinger Dashboard, click **"Domains"**
2. Click on your domain name
3. Click **"DNS / Nameservers"**
4. Click **"Manage DNS"**

### Add These DNS Records:

**Record 1: Root Domain**
| Field | Value |
|-------|-------|
| Type | A |
| Name | @ |
| Points to | YOUR_VPS_IP |
| TTL | 3600 |

**Record 2: API Subdomain**
| Field | Value |
|-------|-------|
| Type | A |
| Name | api |
| Points to | YOUR_VPS_IP |
| TTL | 3600 |

**Record 3: OpenClaw Subdomain**
| Field | Value |
|-------|-------|
| Type | A |
| Name | openclaw |
| Points to | YOUR_VPS_IP |
| TTL | 3600 |

**Record 4: WWW Subdomain (Optional)**
| Field | Value |
|-------|-------|
| Type | A |
| Name | www |
| Points to | YOUR_VPS_IP |
| TTL | 3600 |

### Example with Real IP:

If your VPS IP is `185.199.123.45`:

```
Type: A, Name: @, Points to: 185.199.123.45
Type: A, Name: api, Points to: 185.199.123.45
Type: A, Name: openclaw, Points to: 185.199.123.45
```

### Save Changes:

Click **"Save"** after adding each record.

---

## Step 6.3: Wait for DNS Propagation

DNS changes take time to spread across the internet.

### Check DNS Propagation:

1. Go to: https://dnschecker.org
2. Enter: `openclaw.yourdomain.com`
3. Check if it shows your VPS IP

**Typical wait time**: 5-30 minutes (can take up to 48 hours in rare cases)

### Test from Command Line:

```bash
# On your local computer
nslookup openclaw.yourdomain.com

# Or
dig openclaw.yourdomain.com
```

Should return your VPS IP address.

---

## Step 6.4: Install Nginx (Reverse Proxy)

### Connect to Your VPS:

```bash
ssh openclaw@YOUR_VPS_IP
```

### Install Nginx:

```bash
sudo apt install -y nginx
```

### Start Nginx:

```bash
sudo systemctl start nginx
sudo systemctl enable nginx
```

### Verify Nginx is Running:

```bash
sudo systemctl status nginx
```

Should show `active (running)`.

---

## Step 6.5: Install Certbot (For SSL)

Certbot automatically gets free SSL certificates from Let's Encrypt.

```bash
sudo apt install -y certbot python3-certbot-nginx
```

---

## Step 6.6: Create Nginx Configuration

### Create Configuration File:

```bash
sudo nano /etc/nginx/sites-available/openclaw
```

### Paste This Configuration:

**Replace `yourdomain.com` with your actual domain!**

```nginx
# OpenClaw API Server
server {
    listen 80;
    server_name openclaw.yourdomain.com api.yourdomain.com;

    # Increase buffer sizes for WebSocket
    proxy_buffer_size 128k;
    proxy_buffers 4 256k;
    proxy_busy_buffers_size 256k;

    location / {
        proxy_pass http://127.0.0.1:18789;
        proxy_http_version 1.1;

        # WebSocket support
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";

        # Standard proxy headers
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;

        # Timeout settings for long-running AI requests
        proxy_connect_timeout 60s;
        proxy_send_timeout 300s;
        proxy_read_timeout 300s;

        # WebSocket keep-alive
        proxy_socket_keepalive on;
    }

    # Health check endpoint (no auth required)
    location /api/health {
        proxy_pass http://127.0.0.1:18789/api/health;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
    }
}
```

### Save and Exit:

- Press `Ctrl + O`, then Enter to save
- Press `Ctrl + X` to exit

---

## Step 6.7: Enable the Site

### Create Symbolic Link:

```bash
sudo ln -s /etc/nginx/sites-available/openclaw /etc/nginx/sites-enabled/
```

### Remove Default Site (Optional):

```bash
sudo rm /etc/nginx/sites-enabled/default
```

### Test Configuration:

```bash
sudo nginx -t
```

Should show:

```
nginx: the configuration file /etc/nginx/nginx.conf syntax is ok
nginx: configuration file /etc/nginx/nginx.conf test is successful
```

### Restart Nginx:

```bash
sudo systemctl restart nginx
```

---

## Step 6.8: Get SSL Certificate

### Run Certbot:

```bash
sudo certbot --nginx -d openclaw.yourdomain.com -d api.yourdomain.com
```

**Replace with your actual domain names!**

### Follow the Prompts:

1. **Enter email address**: (for renewal notifications)
2. **Agree to terms**: Type `Y`
3. **Share email with EFF**: Type `N` (or Y if you want)
4. **Redirect HTTP to HTTPS**: Select `2` (Redirect)

### Success Message:

```
Congratulations! You have successfully enabled HTTPS on https://openclaw.yourdomain.com
```

---

## Step 6.9: Verify SSL Certificate

### Test in Browser:

Open: `https://openclaw.yourdomain.com`

You should see:

- 🔒 Lock icon in browser
- OpenClaw dashboard loading

### Test SSL Grade:

Go to: https://www.ssllabs.com/ssltest/
Enter your domain and check your SSL grade (should be A or A+).

---

## Step 6.10: Configure Auto-Renewal

Certbot automatically renews certificates, but let's verify:

### Test Renewal:

```bash
sudo certbot renew --dry-run
```

Should show success message.

### Check Renewal Timer:

```bash
sudo systemctl status certbot.timer
```

Should show `active`.

---

## Step 6.11: Final Nginx Configuration (After SSL)

Certbot modifies your config. Let's verify it looks correct:

```bash
sudo cat /etc/nginx/sites-available/openclaw
```

Should now include SSL settings like:

```nginx
server {
    listen 443 ssl;
    server_name openclaw.yourdomain.com api.yourdomain.com;

    ssl_certificate /etc/letsencrypt/live/openclaw.yourdomain.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/openclaw.yourdomain.com/privkey.pem;
    include /etc/letsencrypt/options-ssl-nginx.conf;
    ssl_dhparam /etc/letsencrypt/ssl-dhparams.pem;

    # ... rest of config
}

server {
    listen 80;
    server_name openclaw.yourdomain.com api.yourdomain.com;

    # Redirect HTTP to HTTPS
    return 301 https://$host$request_uri;
}
```

---

## Step 6.12: Update OpenClaw for HTTPS

### Edit OpenClaw Config:

```bash
nano ~/.openclaw/config.json5
```

### Update with Your Domain:

```json5
{
  gateway: {
    bind: '127.0.0.1', // Now Nginx handles external
    port: 18789,
    publicUrl: 'https://openclaw.yourdomain.com',
    cors: {
      origin: [
        'https://yourdomain.com',
        'https://openclaw.yourdomain.com',
        'https://api.yourdomain.com',
        'http://localhost:3000', // For local frontend development
      ],
    },
  },
}
```

### Restart OpenClaw:

```bash
cd ~/openclaw
docker compose restart openclaw-gateway
```

---

## Summary

Your setup now includes:

```
Internet
    │
    ▼
┌─────────────────────────────────────────┐
│         Your Domain (with SSL)          │
│  https://openclaw.yourdomain.com        │
└─────────────────────────────────────────┘
    │
    ▼
┌─────────────────────────────────────────┐
│         Nginx (Reverse Proxy)           │
│         Port 443 (HTTPS)                │
│         - SSL Termination               │
│         - WebSocket Support             │
│         - Request Forwarding            │
└─────────────────────────────────────────┘
    │
    ▼
┌─────────────────────────────────────────┐
│         OpenClaw Gateway                │
│         Port 18789 (internal)           │
│         - AI Processing                 │
│         - WebSocket Server              │
│         - REST API                      │
└─────────────────────────────────────────┘
```

---

## Endpoints Available

| Endpoint     | URL                                        |
| ------------ | ------------------------------------------ |
| Dashboard    | https://openclaw.yourdomain.com            |
| REST API     | https://openclaw.yourdomain.com/api/       |
| WebSocket    | wss://openclaw.yourdomain.com/ws           |
| Health Check | https://openclaw.yourdomain.com/api/health |

---

## Verification Checklist

- [ ] DNS records pointing to VPS IP
- [ ] Nginx installed and running
- [ ] SSL certificate installed (🔒 in browser)
- [ ] HTTP redirects to HTTPS
- [ ] Dashboard accessible at https://openclaw.yourdomain.com
- [ ] WebSocket connection works

### Test Commands:

```bash
# Test HTTPS access
curl -I https://openclaw.yourdomain.com

# Test API health
curl https://openclaw.yourdomain.com/api/health

# Test WebSocket (needs wscat)
npx wscat -c wss://openclaw.yourdomain.com/ws
```

---

## Troubleshooting

### "Connection refused"

```bash
# Check Nginx is running
sudo systemctl status nginx

# Check OpenClaw is running
docker compose ps

# Check firewall
sudo ufw status
```

### "SSL certificate error"

```bash
# Check certificate
sudo certbot certificates

# Renew if expired
sudo certbot renew
```

### "502 Bad Gateway"

```bash
# OpenClaw might not be running
docker compose ps
docker compose logs openclaw-gateway

# Restart both
docker compose restart openclaw-gateway
sudo systemctl restart nginx
```

### "WebSocket connection failed"

```bash
# Check Nginx config has WebSocket headers
sudo cat /etc/nginx/sites-available/openclaw | grep -A5 "Upgrade"
```

---

## Next Step

With domain and SSL configured, proceed to:
**[07-API-REFERENCE.md](07-API-REFERENCE.md)** - Learn the API endpoints for your frontend
