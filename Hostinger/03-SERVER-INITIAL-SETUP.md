# Step 3: Initial Server Setup (Security & Basics)

## Overview
Before installing OpenClaw, we need to secure and prepare your server.

**Time Required**: ~10 minutes
**You should be**: Connected to your VPS via SSH from VSCode Terminal (`` Control + ` ``)

---

## Step 3.1: Update Your Server

First, update all system packages to the latest versions.

### In Your VSCode Terminal (connected to VPS):

```bash
apt update
```

Wait for it to complete (you'll see package lists being downloaded), then:

```bash
apt upgrade -y
```

This might take 2-5 minutes. You'll see lots of text scrolling - that's normal!

### What These Commands Do:
- `apt update` - Downloads the list of available updates
- `apt upgrade -y` - Installs all updates (`-y` means "yes to all")

---

## Step 3.2: Create a Non-Root User (Security Best Practice)

Running everything as `root` is risky. Let's create a regular user.

### Create the User:

```bash
adduser openclaw
```

### You'll Be Asked (type responses and press Enter):

```
New password: [type a secure password]
Retype new password: [type same password again]
Full Name []: [press Enter to skip]
Room Number []: [press Enter to skip]
Work Phone []: [press Enter to skip]
Home Phone []: [press Enter to skip]
Other []: [press Enter to skip]
Is the information correct? [Y/n]: Y
```

**TIP:** Save this password somewhere safe on your Mac (like Apple Notes, Keychain, or 1Password)!

### Give User Admin Privileges:

```bash
usermod -aG sudo openclaw
```

This lets the `openclaw` user run admin commands using `sudo`.

---

## Step 3.3: Set Up Firewall (UFW)

UFW (Uncomplicated Firewall) protects your server from unauthorized access.

### Run Each Command One by One:

```bash
# Allow SSH (so you don't lock yourself out!)
ufw allow OpenSSH
```

```bash
# Allow HTTP (port 80) for web traffic
ufw allow 80/tcp
```

```bash
# Allow HTTPS (port 443) for secure web traffic
ufw allow 443/tcp
```

```bash
# Allow OpenClaw Gateway port
ufw allow 18789/tcp
```

```bash
# Enable the firewall
ufw enable
```

### When Asked:
```
Command may disrupt existing ssh connections. Proceed with operation (y|n)?
```

**Type: `y`** and press **Enter**

### Verify Firewall Status:

```bash
ufw status
```

Should show:
```
Status: active

To                         Action      From
--                         ------      ----
OpenSSH                    ALLOW       Anywhere
80/tcp                     ALLOW       Anywhere
443/tcp                    ALLOW       Anywhere
18789/tcp                  ALLOW       Anywhere
OpenSSH (v6)               ALLOW       Anywhere (v6)
80/tcp (v6)                ALLOW       Anywhere (v6)
443/tcp (v6)               ALLOW       Anywhere (v6)
18789/tcp (v6)             ALLOW       Anywhere (v6)
```

---

## Step 3.4: Install Essential Packages

Install tools you'll need throughout the setup:

```bash
apt install -y curl wget git nano unzip software-properties-common ca-certificates gnupg lsb-release
```

This installs everything in one command. Wait for it to complete.

### What Each Package Does:

| Package | Purpose |
|---------|---------|
| `curl` | Download files from URLs |
| `wget` | Alternative file downloader |
| `git` | Clone repositories (for OpenClaw) |
| `nano` | Simple text editor |
| `unzip` | Extract zip files |
| Others | System utilities for Docker & SSL |

---

## Step 3.5: Set Timezone

Set your server's timezone for correct timestamps:

### Check Current Timezone:
```bash
timedatectl
```

### Set to UTC (Recommended for servers):
```bash
timedatectl set-timezone UTC
```

### Or Set to Your Local Timezone:
```bash
# List available timezones (scroll with arrow keys, press 'q' to quit)
timedatectl list-timezones

# Common timezone examples:
timedatectl set-timezone America/New_York
timedatectl set-timezone America/Los_Angeles
timedatectl set-timezone Europe/London
timedatectl set-timezone Asia/Kolkata
```

### Verify:
```bash
date
```

---

## Step 3.6: Configure Automatic Security Updates

Keep your server automatically updated with security patches:

```bash
apt install -y unattended-upgrades
```

```bash
dpkg-reconfigure -plow unattended-upgrades
```

When a dialog appears, use arrow keys to select **"Yes"** and press **Enter**.

---

## Step 3.7: Test Your New User

Before proceeding, verify the `openclaw` user works:

### Switch to the New User:
```bash
su - openclaw
```

Your prompt will change from `root@openclaw-server:~#` to `openclaw@openclaw-server:~$`

### Verify Sudo Access:
```bash
sudo whoami
```

Enter the password you created for `openclaw` user when prompted.

Should output:
```
root
```

This confirms `openclaw` can run admin commands.

### Go Back to Root:
```bash
exit
```

---

## Step 3.8: Set Up SSH Keys for Passwordless Login

This is more secure than password login and more convenient.

### On Your Local Machine (Open a NEW Terminal in VSCode!)

Press **`` Control + Shift + ` ``** to open a new terminal in VSCode (don't close the VPS connection).

Or click the **+** icon in the terminal panel.

### Check if You Already Have SSH Keys:
```bash
ls -la ~/.ssh/
```

If you see `id_ed25519` or `id_rsa` files, you already have keys. Skip to "Copy Key to Server".

### Generate New SSH Key (if you don't have one):
```bash
ssh-keygen -t ed25519 -C "your-email@example.com"
```

When prompted:
- **File location**: Press **Enter** for default
- **Passphrase**: Enter a passphrase (optional but recommended) or press **Enter** for none

### Copy Your Public Key to Server:
```bash
ssh-copy-id root@YOUR_VPS_IP
```

Enter your VPS root password when prompted.

You should see:
```
Number of key(s) added: 1
```

### Also Copy Key for OpenClaw User:
```bash
ssh-copy-id openclaw@YOUR_VPS_IP
```

Enter the openclaw user password when prompted.

### Test Passwordless Login:
```bash
ssh root@YOUR_VPS_IP
```

You should connect without being asked for password!

---

## Step 3.9: Server Status Check

Make sure you're connected to your VPS, then run these commands:

### Check Disk Space:
```bash
df -h
```

Look for `/` row - should show plenty of free space:
```
Filesystem      Size  Used Avail Use% Mounted on
/dev/sda1       100G  2.5G   97G   3% /
```

### Check Memory:
```bash
free -h
```

Should show ~8GB total (KVM 2 plan):
```
              total        used        free
Mem:          7.8Gi       500Mi       7.0Gi
```

### Check CPU:
```bash
nproc
```

Should show `2` (2 vCPU cores on KVM 2).

### Check Ubuntu Version:
```bash
lsb_release -a
```

Should show Ubuntu 24.04.

---

## Quick Commands Reference Card (VSCode)

```
┌─────────────────────────────────────────────────────────┐
│           SERVER SETUP COMMANDS CHEATSHEET              │
├─────────────────────────────────────────────────────────┤
│                                                         │
│  UPDATE SYSTEM:     apt update && apt upgrade -y       │
│                                                         │
│  CHECK DISK:        df -h                              │
│  CHECK MEMORY:      free -h                            │
│  CHECK CPU:         nproc                              │
│                                                         │
│  FIREWALL STATUS:   ufw status                         │
│  ADD FIREWALL RULE: ufw allow PORT/tcp                 │
│                                                         │
│  SWITCH USER:       su - username                      │
│  BACK TO ROOT:      exit                               │
│                                                         │
│  EDIT FILE:         nano filename                      │
│  SAVE IN NANO:      Control + O, then Enter            │
│  EXIT NANO:         Control + X                        │
│                                                         │
│  VSCODE SHORTCUTS:                                     │
│  New Terminal:      Control + Shift + `                │
│  Toggle Terminal:   Control + `                        │
│  Clear Screen:      Command + K                        │
│                                                         │
└─────────────────────────────────────────────────────────┘
```

---

## Summary - What We Did

| Task | Command | Status |
|------|---------|--------|
| Updated system | `apt update && apt upgrade -y` | Done |
| Created `openclaw` user | `adduser openclaw` | Done |
| Gave sudo access | `usermod -aG sudo openclaw` | Done |
| Configured firewall | `ufw allow ...` & `ufw enable` | Done |
| Installed packages | `apt install -y ...` | Done |
| Set timezone | `timedatectl set-timezone ...` | Done |
| Auto security updates | `unattended-upgrades` | Done |
| SSH keys from Mac | `ssh-keygen` + `ssh-copy-id` | Done |

---

## Troubleshooting (VSCode Terminal)

### "sudo: command not found"
```bash
apt install sudo
```

### Locked out after enabling firewall
1. Go to Hostinger Dashboard
2. Click on your VPS
3. Use "Console" feature to access server directly
4. Run: `ufw allow OpenSSH && ufw reload`

### Forgot openclaw user password
As root:
```bash
passwd openclaw
```
Enter new password twice.

### SSH key not working
```bash
# In local VSCode terminal, check permissions
chmod 700 ~/.ssh
chmod 600 ~/.ssh/id_ed25519
chmod 644 ~/.ssh/id_ed25519.pub

# Try verbose mode to see what's happening
ssh -v root@YOUR_VPS_IP
```

---

## What You Should Have Now

After completing this step:

- [x] Updated Ubuntu 24.04 system
- [x] Non-root user `openclaw` with sudo access
- [x] Firewall allowing only required ports (22, 80, 443, 18789)
- [x] Essential tools installed
- [x] Timezone configured
- [x] Automatic security updates enabled
- [x] SSH key authentication configured

---

## Connecting Options (From VSCode Terminal)

From now on, you can connect as either user:

**As root:**
```bash
ssh root@YOUR_VPS_IP
```

**As openclaw (recommended for daily use):**
```bash
ssh openclaw@YOUR_VPS_IP
```

**If you set up SSH config (from step 2.8):**
```bash
ssh openclaw-vps
```

---

## If You Get Locked Out

1. Go to Hostinger Dashboard
2. Click on your VPS
3. Click "Settings" → "Change Root Password"
4. Use the new password to reconnect from VSCode

---

## Next Step

With your server secured and prepared, proceed to:
**[04-INSTALL-DOCKER.md](04-INSTALL-DOCKER.md)**
