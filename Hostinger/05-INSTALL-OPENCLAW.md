# Step 5: Install OpenClaw with Docker

## Overview
Now we'll install OpenClaw using Docker. This is the core of your AI assistant service.

**Time Required**: ~10-15 minutes

---

## Step 5.1: Connect as OpenClaw User

```bash
ssh openclaw@YOUR_VPS_IP
```

---

## Step 5.2: Clone OpenClaw Repository

### Navigate to Home Directory:
```bash
cd ~
```

### Clone the Repository:
```bash
git clone https://github.com/openclaw/openclaw.git
```

### Enter the Directory:
```bash
cd openclaw
```

### Check Files:
```bash
ls -la
```

You should see files including:
- `docker-setup.sh`
- `docker-compose.yml`
- `Dockerfile`
- Various source files

---

## Step 5.3: Run Docker Setup Script

### Start the Setup:
```bash
./docker-setup.sh
```

This script will:
1. Build the Docker image
2. Launch the onboarding wizard
3. Configure your AI provider
4. Start the gateway

---

## Step 5.4: Onboarding Wizard - Step by Step

### Welcome Screen:
```
╔═══════════════════════════════════════════════════════════╗
║                                                           ║
║   🦞 Welcome to OpenClaw!                                 ║
║                                                           ║
║   Let's set up your personal AI assistant.                ║
║                                                           ║
╚═══════════════════════════════════════════════════════════╝
```

Press Enter to continue.

### Step A: Gateway Mode

```
How do you want to run the Gateway?

  > Local (this machine only)
    LAN (accessible from local network)
    Public (accessible from internet)
```

**Select: "LAN"** (use arrow keys, press Enter)

This allows connections from other devices on your network and via your domain.

### Step B: Choose AI Provider

```
Which AI provider do you want to use?

  > Anthropic (Claude)
    OpenAI (GPT)
    Local Models (Ollama)
    Custom Provider
```

**Select: "OpenAI (GPT)"** (as you requested)

### Step C: Enter OpenAI API Key

```
Enter your OpenAI API Key:
> sk-xxxxxxxxxxxxxxxxxxxxxxxxxx
```

**How to Get OpenAI API Key:**
1. Go to: https://platform.openai.com/
2. Sign up or log in
3. Go to: https://platform.openai.com/api-keys
4. Click "Create new secret key"
5. Copy the key (starts with `sk-`)
6. Paste it here

**Note**: You'll need to add billing to your OpenAI account for API usage.

### Step D: Choose Model

```
Which OpenAI model do you want to use?

  > gpt-4o (Recommended)
    gpt-4-turbo
    gpt-4
    gpt-3.5-turbo
```

**Select: "gpt-4o"** (best balance of capability and cost)

### Step E: Gateway Token

The wizard will generate a secure token:
```
Your Gateway Token: ocgw_xxxxxxxxxxxxxxxxxxxxxxxxxxxx

IMPORTANT: Save this token! You'll need it to connect clients.
```

**SAVE THIS TOKEN!** Write it down or copy it somewhere safe.

### Step F: Start Gateway

```
Start the OpenClaw Gateway now?

  > Yes
    No
```

**Select: "Yes"**

---

## Step 5.5: Verify OpenClaw is Running

### Check Container Status:
```bash
docker compose ps
```

Should show:
```
NAME                IMAGE            COMMAND           STATUS          PORTS
openclaw-gateway    openclaw:local   "node dist/..."   Up 2 minutes    0.0.0.0:18789->18789/tcp
```

### Check Logs:
```bash
docker compose logs openclaw-gateway
```

Should show startup messages without errors.

---

## Step 5.6: Get Your Gateway Token (If You Lost It)

```bash
cat ~/.openclaw/.env | grep OPENCLAW_GATEWAY_TOKEN
```

Or:
```bash
docker compose run --rm openclaw-cli dashboard --no-open
```

---

## Step 5.7: Access OpenClaw Dashboard

### Via IP Address:
Open in browser:
```
http://YOUR_VPS_IP:18789
```

### What You'll See:
- OpenClaw Control UI
- Status information
- Connected devices
- Session history

---

## Step 5.8: Test OpenClaw via CLI

### Run a Test Query:
```bash
docker compose run --rm openclaw-cli chat "Hello, what can you do?"
```

Should respond with OpenClaw's capabilities!

---

## Step 5.9: Configure for External Access

### Edit OpenClaw Configuration:
```bash
nano ~/.openclaw/config.json5
```

### Ensure Gateway Binds to All Interfaces:
```json5
{
  gateway: {
    bind: "0.0.0.0",
    port: 18789,
    cors: {
      origin: "*"
    }
  },
  ai: {
    provider: "openai",
    model: "gpt-4o"
  }
}
```

**Save**: `Ctrl + O`, Enter, `Ctrl + X`

### Restart Gateway:
```bash
docker compose restart openclaw-gateway
```

---

## Step 5.10: Configure Environment Variables

### View Current Environment:
```bash
cat ~/.openclaw/.env
```

### Edit if Needed:
```bash
nano ~/.openclaw/.env
```

### Required Variables:
```env
# OpenAI API Key
OPENAI_API_KEY=sk-your-api-key-here

# Gateway Token (auto-generated)
OPENCLAW_GATEWAY_TOKEN=ocgw_your-token-here

# Optional: Increase context
OPENAI_MAX_TOKENS=4096
```

After editing, restart:
```bash
docker compose restart openclaw-gateway
```

---

## Step 5.11: OpenClaw Directory Structure

```
~/.openclaw/
├── .env              # Environment variables (API keys, tokens)
├── config.json5      # Main configuration
├── memory/           # Persistent memory storage
├── workspace/        # Working files
└── logs/             # Log files

~/openclaw/
├── docker-compose.yml  # Docker configuration
├── Dockerfile          # Docker image definition
└── (source files)      # OpenClaw source code
```

---

## Common OpenClaw Commands

| Command | Description |
|---------|-------------|
| `docker compose up -d` | Start OpenClaw |
| `docker compose down` | Stop OpenClaw |
| `docker compose restart openclaw-gateway` | Restart gateway |
| `docker compose logs -f openclaw-gateway` | View live logs |
| `docker compose run --rm openclaw-cli devices list` | List paired devices |
| `docker compose run --rm openclaw-cli providers list` | List connected providers |

---

## Verification Checklist

```bash
# Check container is running
docker compose ps

# Check logs for errors
docker compose logs openclaw-gateway | tail -20

# Check gateway is listening
curl http://localhost:18789/api/health

# Check external access
curl http://YOUR_VPS_IP:18789/api/health
```

Expected health check response:
```json
{"status":"ok","version":"2026.1.x"}
```

---

## Troubleshooting

### Container won't start
```bash
# Check logs for errors
docker compose logs openclaw-gateway

# Rebuild if needed
docker compose down
docker compose build --no-cache
docker compose up -d
```

### "API key invalid" error
```bash
# Verify API key
cat ~/.openclaw/.env | grep API_KEY

# Update API key
nano ~/.openclaw/.env
# Save and restart
docker compose restart openclaw-gateway
```

### Can't access from browser
```bash
# Check firewall
sudo ufw status

# Ensure port is open
sudo ufw allow 18789/tcp

# Check binding
docker compose logs openclaw-gateway | grep "listening"
```

### Gateway token lost
```bash
# View token
cat ~/.openclaw/.env | grep GATEWAY_TOKEN

# Or regenerate (this invalidates old token!)
docker compose run --rm openclaw-cli gateway regenerate-token
```

---

## Summary

After this step, you should have:
- [ ] OpenClaw repository cloned
- [ ] Docker setup completed
- [ ] OpenAI API key configured
- [ ] Gateway running on port 18789
- [ ] Gateway token saved
- [ ] Dashboard accessible via browser
- [ ] Test query working

---

## What You Have Now

```
Your VPS (YOUR_VPS_IP)
│
├── OpenClaw Gateway running on port 18789
│   ├── Connected to OpenAI GPT-4o
│   ├── WebSocket endpoint: ws://YOUR_VPS_IP:18789/ws
│   └── REST API: http://YOUR_VPS_IP:18789/api/
│
└── Ready for domain & SSL setup!
```

---

## Next Step

With OpenClaw running, proceed to:
**[06-DOMAIN-SSL-SETUP.md](06-DOMAIN-SSL-SETUP.md)**
