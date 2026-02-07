# Step 2: How to Connect to Your VPS Server

## Overview
Now that you have a VPS, you need to connect to it using SSH (Secure Shell).

**We'll use VSCode's built-in terminal** - this is convenient because you can have your code and terminal in the same window!

---

## What is SSH?

SSH is a secure way to connect to and control your server remotely. Think of it like a secure phone call to your server where you can type commands.

---

## Step 2.1: Open Terminal in VSCode

VSCode has a built-in terminal that works perfectly for SSH connections.

### Method 1: Keyboard Shortcut (Fastest)
Press **`` Control + ` ``** (Control + backtick key)

The backtick key is located below the **Esc** key on your keyboard: **`**

### Method 2: Menu
1. Click **View** in the top menu bar
2. Click **Terminal**

### Method 3: Command Palette
1. Press **`Command (⌘) + Shift + P`**
2. Type **"Terminal: Create New Terminal"**
3. Press **Enter**

### What You'll See:
A terminal panel will open at the bottom of VSCode showing:
```
yourmacname@Your-MacBook ~ %
```

This is your command line inside VSCode. You're ready to connect!

---

## Step 2.2: Connect to Your VPS

### Type This Command in VSCode Terminal:

```bash
ssh root@YOUR_VPS_IP_ADDRESS
```

**Replace `YOUR_VPS_IP_ADDRESS` with your actual IP from Hostinger!**

### Example:
```bash
ssh root@185.199.123.45
```

Press **Enter**.

---

## Step 2.3: First Connection - Security Prompt

The first time you connect, you'll see a security message:

```
The authenticity of host '185.199.123.45 (185.199.123.45)' can't be established.
ED25519 key fingerprint is SHA256:xxxxxxxxxxxxxxxxxxxxxxxxxxx.
This key is not known by any other names.
Are you sure you want to continue connecting (yes/no/[fingerprint])?
```

**Type: `yes`** and press **Enter**

This is completely normal! It's asking if you trust this server.

---

## Step 2.4: Enter Your Password

You'll see:
```
root@185.199.123.45's password:
```

**Type your root password** (the one you created in Hostinger)

**IMPORTANT:** You won't see any characters as you type - no dots, no asterisks, nothing! This is a security feature. Just type your password and press **Enter**.

---

## Step 2.5: Success! You're Connected

If successful, you'll see:
```
Welcome to Ubuntu 24.04 LTS (GNU/Linux 6.5.0-xx-generic x86_64)

 * Documentation:  https://help.ubuntu.com
 * Management:     https://landscape.canonical.com
 * Support:        https://ubuntu.com/advantage

Last login: Mon Feb 3 10:00:00 2026 from xxx.xxx.xxx.xxx
root@openclaw-server:~#
```

**Congratulations! You're now connected to your VPS from VSCode!**

The `root@openclaw-server:~#` prompt means you're controlling your VPS server.

---

## Step 2.6: Verify Connection

Run these commands to verify:

### Check Server Hostname:
```bash
hostname
```
Output: `openclaw-server`

### Check Server Info:
```bash
uname -a
```
Output: `Linux openclaw-server 6.5.0-xx-generic #xx-Ubuntu SMP ... x86_64 GNU/Linux`

### Check Server IP (from server side):
```bash
curl -4 ifconfig.me
```
Output: Your VPS IP address

---

## Step 2.7: VSCode Terminal Tips

### Open Multiple Terminals:
- Click the **+** icon in the terminal panel to create a new terminal
- Or press **`` Control + Shift + ` ``**

### Split Terminal:
- Click the split icon (two rectangles) in the terminal panel
- Useful for having local and VPS terminals side by side!

### Switch Between Terminals:
- Click on different terminals in the terminal panel dropdown
- Or use **`Command + ]`** and **`Command + [`**

### Rename Terminal (for clarity):
1. Right-click on the terminal tab
2. Select **"Rename"**
3. Name it "VPS Server" or "OpenClaw"

### Make Terminal Larger:
- Drag the top edge of the terminal panel upward
- Or press **`Command + J`** to toggle terminal panel

---

## Step 2.8: Keep Session Alive (Prevent Disconnects)

If your connection drops after being idle, configure SSH to send keep-alive signals.

### Option A: One-Time (Per Connection)
```bash
ssh -o ServerAliveInterval=60 -o ServerAliveCountMax=3 root@YOUR_VPS_IP
```

### Option B: Permanent (Recommended)
In your VSCode terminal, create/edit SSH config file:

```bash
nano ~/.ssh/config
```

Add these lines:
```
Host *
    ServerAliveInterval 60
    ServerAliveCountMax 3
    TCPKeepAlive yes

# Quick connect to your VPS
Host openclaw-vps
    HostName 72.62.228.207
    User root
    ServerAliveInterval 60
```

**Replace `YOUR_VPS_IP` with your actual IP!**

Save: **Control + O**, then **Enter**, then **Control + X**

### Now You Can Connect Simply By Typing:
```bash
ssh openclaw-vps
```

---

## Step 2.9: (Bonus) VSCode Remote-SSH Extension

VSCode has an extension that lets you edit files directly on your server!

### Install Extension:
1. Press **`Command + Shift + X`** to open Extensions
2. Search for **"Remote - SSH"**
3. Click **Install** on "Remote - SSH" by Microsoft

### Connect Using Extension:
1. Press **`Command + Shift + P`**
2. Type **"Remote-SSH: Connect to Host"**
3. Enter: `root@YOUR_VPS_IP`
4. Enter your password

Now you can browse and edit server files directly in VSCode!

---

## Step 2.10: Disconnect from VPS

To disconnect and return to your local Mac:

```bash
exit
```

Or press **Control + D**

You'll see:
```
Connection to 185.199.123.45 closed.
yourmacname@Your-MacBook ~ %
```

---

## Basic Terminal Commands Reference

| Command | What It Does | Example |
|---------|--------------|---------|
| `ls` | List files | `ls` |
| `ls -la` | List all files with details | `ls -la` |
| `cd` | Change directory | `cd /home` |
| `cd ..` | Go up one directory | `cd ..` |
| `pwd` | Show current directory | `pwd` |
| `mkdir` | Create folder | `mkdir myapp` |
| `nano` | Edit text file | `nano file.txt` |
| `cat` | View file contents | `cat file.txt` |
| `clear` | Clear screen | `clear` |
| `exit` | Disconnect | `exit` |

---

## VSCode Keyboard Shortcuts Reference

| Shortcut | Action |
|----------|--------|
| `` Control + ` `` | Toggle terminal |
| `` Control + Shift + ` `` | New terminal |
| `Command + J` | Toggle terminal panel |
| `Command + Shift + P` | Command palette |
| `Command + Shift + X` | Extensions |
| `Command + K` (in terminal) | Clear terminal |

---

## Troubleshooting (VSCode Terminal)

### "Connection refused"
```bash
# Check if VPS is running in Hostinger dashboard
# Wait 5 minutes for VPS to fully start
# Try again
ssh root@YOUR_VPS_IP
```

### "Connection timed out"
- Verify IP address is correct
- Check VPS status in Hostinger dashboard
- Try from different network (mobile hotspot)
```bash
# Test if port 22 is open
nc -zv YOUR_VPS_IP 22
```

### "Permission denied (publickey,password)"
- Password might be wrong
- Reset password in Hostinger dashboard → VPS → Settings → Change Root Password

### "Host key verification failed"
This happens if server was reinstalled:
```bash
ssh-keygen -R YOUR_VPS_IP
ssh root@YOUR_VPS_IP
```

### Terminal Not Opening in VSCode
1. Press `Command + Shift + P`
2. Type "Terminal: Select Default Profile"
3. Select "zsh" or "bash"
4. Try opening terminal again

### VSCode Terminal Frozen
- Press **Enter** a few times
- Press **Control + C** to cancel current operation
- Click the trash icon to kill terminal, then create new one

---

## Windows/Linux Users

<details>
<summary>Click to expand Windows instructions</summary>

### VSCode on Windows:
- Open terminal: `` Ctrl + ` ``
- New terminal: `` Ctrl + Shift + ` ``
- Connect: `ssh root@YOUR_VPS_IP`

### Alternative: Windows Terminal
1. Press **Windows Key**
2. Type **"Terminal"**
3. Type: `ssh root@YOUR_VPS_IP`

</details>

<details>
<summary>Click to expand Linux instructions</summary>

### VSCode on Linux:
- Open terminal: `` Ctrl + ` ``
- New terminal: `` Ctrl + Shift + ` ``
- Connect: `ssh root@YOUR_VPS_IP`

Process is identical to Mac.

</details>

---

## Quick Reference Card (VSCode)

```
┌─────────────────────────────────────────────────────────┐
│           VSCODE VPS CONNECTION CHEATSHEET              │
├─────────────────────────────────────────────────────────┤
│                                                         │
│  OPEN TERMINAL:     Control + `  (backtick)            │
│  NEW TERMINAL:      Control + Shift + `                │
│  TOGGLE PANEL:      Command + J                        │
│                                                         │
│  CONNECT:           ssh root@YOUR_VPS_IP               │
│  QUICK CONNECT:     ssh openclaw-vps  (if configured)  │
│                                                         │
│  DISCONNECT:        exit  (or Control + D)             │
│  CANCEL COMMAND:    Control + C                        │
│  CLEAR TERMINAL:    Command + K                        │
│                                                         │
├─────────────────────────────────────────────────────────┤
│  YOUR VPS DETAILS (fill in):                           │
│                                                         │
│  IP Address:  _______________________                  │
│  Username:    root                                     │
│  Password:    _______________________                  │
│  Port:        22                                       │
│                                                         │
└─────────────────────────────────────────────────────────┘
```

---

## What You Should Have Now

After completing this step:

- [x] Know how to open Terminal in VSCode
- [x] Successfully connected to VPS via SSH
- [x] Seeing the `root@openclaw-server:~#` prompt
- [x] Know basic commands (ls, cd, exit)
- [x] Know how to disconnect
- [x] (Optional) SSH config for quick connect
- [x] (Optional) Remote-SSH extension installed

---

## Next Step

With your SSH connection working, proceed to:
**[03-SERVER-INITIAL-SETUP.md](03-SERVER-INITIAL-SETUP.md)**
