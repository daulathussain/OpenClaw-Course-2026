# Step 4: Install Docker & Docker Compose

## Overview
Docker runs OpenClaw in isolated containers. This is the recommended and most secure way to run OpenClaw.

**Time Required**: ~5 minutes
**You should be**: Connected to your VPS via SSH from VSCode Terminal (`` Control + ` ``)

---

## Step 4.1: Connect to Your Server (From VSCode)

Open Terminal in VSCode (`` Control + ` ``):

```bash
ssh root@YOUR_VPS_IP
```

Or if you set up SSH config:
```bash
ssh openclaw-vps
```

---

## Step 4.2: Install Docker (Official Method)

### Download and Run Docker Install Script:

```bash
curl -fsSL https://get.docker.com -o get-docker.sh
```

```bash
sh get-docker.sh
```

Wait for installation to complete (1-2 minutes). You'll see a lot of output.

### What This Does:
- Downloads official Docker installation script
- Detects your Linux version (Ubuntu 24.04)
- Installs Docker Engine and CLI
- Sets up Docker to start on boot

---

## Step 4.3: Install Docker Compose Plugin

Docker Compose lets you manage multi-container applications (like OpenClaw).

```bash
apt install -y docker-compose-plugin
```

---

## Step 4.4: Verify Installation

### Check Docker Version:
```bash
docker --version
```

Expected output (version may vary):
```
Docker version 24.0.7, build afdd53b
```

### Check Docker Compose Version:
```bash
docker compose version
```

Expected output:
```
Docker Compose version v2.24.0
```

### Test Docker Works:
```bash
docker run hello-world
```

Should download an image and show:
```
Hello from Docker!
This message shows that your installation appears to be working correctly.
...
```

**If you see this message, Docker is working!**

---

## Step 4.5: Add OpenClaw User to Docker Group

Allow the `openclaw` user to run Docker without `sudo`:

```bash
usermod -aG docker openclaw
```

**Important**: The user needs to log out and back in for this to take effect.

---

## Step 4.6: Configure Docker to Start on Boot

```bash
systemctl enable docker
```

```bash
systemctl enable containerd
```

---

## Step 4.7: Verify Docker Service Status

```bash
systemctl status docker
```

Should show:
```
● docker.service - Docker Application Container Engine
     Loaded: loaded (/lib/systemd/system/docker.service; enabled; vendor preset: enabled)
     Active: active (running) since ...
```

Press **`q`** to exit the status view.

---

## Step 4.8: Configure Docker Logging (Recommended)

Prevent Docker logs from filling up your disk:

### Create Docker Daemon Config:
```bash
nano /etc/docker/daemon.json
```

### Paste This Configuration:
```json
{
  "log-driver": "json-file",
  "log-opts": {
    "max-size": "10m",
    "max-file": "3"
  }
}
```

### Save and Exit (nano editor):
1. Press **Control + O** (that's the letter O, not zero)
2. Press **Enter** to confirm
3. Press **Control + X** to exit

### Restart Docker:
```bash
systemctl restart docker
```

---

## Step 4.9: Test as OpenClaw User

Switch to the `openclaw` user and verify Docker works:

```bash
su - openclaw
```

```bash
docker ps
```

If you get a permission error like `permission denied while trying to connect to the Docker daemon socket`, you need to log out completely and reconnect.

### If Permission Error, Do This:
```bash
exit
exit
```

Then from your **VSCode Terminal**, reconnect as openclaw:
```bash
ssh openclaw@YOUR_VPS_IP
```

Now try again:
```bash
docker ps
```

Should show (empty list is fine):
```
CONTAINER ID   IMAGE   COMMAND   CREATED   STATUS   PORTS   NAMES
```

---

## Docker Commands Quick Reference Card

```
┌─────────────────────────────────────────────────────────┐
│           DOCKER COMMANDS CHEATSHEET                     │
├─────────────────────────────────────────────────────────┤
│                                                         │
│  CONTAINERS:                                            │
│  docker ps                  List running containers     │
│  docker ps -a               List all containers         │
│  docker stop NAME           Stop a container            │
│  docker start NAME          Start a container           │
│  docker restart NAME        Restart a container         │
│  docker logs NAME           View container logs         │
│  docker logs -f NAME        Follow logs (live)          │
│                                                         │
│  DOCKER COMPOSE:                                        │
│  docker compose up -d       Start services (background) │
│  docker compose down        Stop all services           │
│  docker compose ps          List compose services       │
│  docker compose logs        View all logs               │
│  docker compose restart     Restart all services        │
│                                                         │
│  CLEANUP:                                               │
│  docker system prune        Clean unused data           │
│  docker images              List images                 │
│  docker rmi IMAGE           Remove image                │
│                                                         │
└─────────────────────────────────────────────────────────┘
```

---

## What We Installed

| Component | Purpose |
|-----------|---------|
| Docker Engine | Runs containers |
| Docker CLI | Command-line interface |
| Docker Compose | Multi-container management |
| containerd | Container runtime |

---

## Verification Checklist

Run these commands to verify everything:

```bash
# Check Docker version
docker --version

# Check Docker Compose version
docker compose version

# Check Docker is running
systemctl is-active docker

# Check Docker starts on boot
systemctl is-enabled docker

# Test Docker works
docker run --rm alpine echo "Docker works!"
```

All commands should succeed without errors.

---

## Troubleshooting (From VSCode Terminal)

### "Permission denied" when running docker commands
```bash
# Make sure you're logged in as the right user
whoami

# If as openclaw user, reconnect:
exit
ssh openclaw@YOUR_VPS_IP

# Or if as root, add user to docker group again:
sudo usermod -aG docker openclaw
```

### Docker service won't start
```bash
# Check for errors
journalctl -u docker.service --no-pager | tail -50

# Try restarting
sudo systemctl restart docker
```

### "Cannot connect to Docker daemon"
```bash
# Check if Docker is running
sudo systemctl status docker

# Start if not running
sudo systemctl start docker
```

### "No space left on device"
```bash
# Clean up Docker
docker system prune -a

# Check disk space
df -h
```

---

## Summary

After this step, you should have:

- [x] Docker Engine installed and running
- [x] Docker Compose plugin installed
- [x] Docker enabled to start on boot
- [x] `openclaw` user can run Docker commands
- [x] Docker logging configured
- [x] Test container ran successfully

---

## Current Server State

Your VPS now has:
```
Ubuntu 24.04 + Firewall + Docker
│
├── Docker Engine (running)
├── Docker Compose (installed)
└── Ready for OpenClaw!
```

---

## Next Step

With Docker ready, proceed to:
**[05-INSTALL-OPENCLAW.md](05-INSTALL-OPENCLAW.md)**
