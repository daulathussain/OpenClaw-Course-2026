# Step 1: How to Buy Hostinger VPS - Complete Beginner Guide

## Overview

This guide walks you through purchasing a Hostinger VPS server from scratch.

---

## Step 1.1: Go to Hostinger Website

1. Open your web browser (Chrome, Firefox, Safari, Edge)
2. Go to: **https://www.hostg.xyz/aff_c?offer_id=6&aff_id=139422**
3. Click on **"VPS Hosting"** in the top menu

Or go directly to: **https://www.hostg.xyz/aff_c?offer_id=6&aff_id=139422**

---

## Step 1.2: Choose Your VPS Plan

You'll see several plans. Here's what I recommend:

### Recommended: KVM 2 Plan (~$9.99/month)

| Feature      | KVM 2 (Your Choice) |
| ------------ | ------------------- |
| vCPU         | 2 cores             |
| RAM          | 8 GB                |
| NVMe Storage | 100 GB              |
| Bandwidth    | 2 TB                |
| Dedicated IP | Yes                 |

**Why KVM 2?**

- OpenClaw needs at least 4GB RAM (8GB gives you headroom)
- Docker containers use extra resources
- 2 vCPU handles AI processing better
- Room to grow if you add more services

### How to Select:

1. Find **"KVM 2"** plan on the page
2. Click **"Add to Cart"** button
3. You'll be taken to the checkout page

---

## Step 1.3: Choose Billing Period

On the checkout page, select your billing period:

| Period    | Price/Month | Total   | Savings   |
| --------- | ----------- | ------- | --------- |
| 1 Month   | ~$13.99     | $13.99  | None      |
| 12 Months | ~$9.99      | $119.88 | ~$48/year |
| 24 Months | ~$7.99      | $191.76 | ~$144/2yr |
| 48 Months | ~$5.99      | $287.52 | ~$384/4yr |

**Recommendation**: Start with **12 months** - good balance of savings and commitment.

---

## Step 1.4: Create Hostinger Account

If you don't have an account:

1. Click **"Create Account"**
2. Enter your email address
3. Create a strong password
4. Or sign up with Google/Facebook

If you have an account:

1. Click **"Log In"**
2. Enter your credentials

---

## Step 1.5: Complete Payment

### Payment Options Available:

- Credit Card (Visa, MasterCard, American Express)
- PayPal
- Google Pay
- Cryptocurrency (Bitcoin, Ethereum)
- Bank Transfer (some regions)

### Steps:

1. Select your payment method
2. Enter payment details
3. Review your order:
   - VPS KVM 2
   - Billing period
   - Total amount
4. Click **"Submit Secure Payment"**

### After Payment:

- You'll receive a confirmation email
- You'll be redirected to your Hostinger Dashboard (hPanel)

---

## Step 1.6: Access Your VPS Dashboard

1. Go to **https://www.hostg.xyz/aff_c?offer_id=6&aff_id=139422** and log in
2. Click on **"VPS"** in the left sidebar
3. You'll see your new VPS listed (may say "Setting up...")
4. Wait 2-5 minutes for initial setup

---

## Step 1.7: Configure Your VPS (IMPORTANT!)

Once VPS shows as "Active":

1. Click on your VPS to open it
2. Click **"Setup"** or **"Operating System"**

### Choose Operating System:

```
Select: Ubuntu 24.04 LTS (64-bit)
```

**Why Ubuntu 24.04?**

- Long-term support (LTS) until 2029
- Best compatibility with Docker and OpenClaw
- Most tutorials and help available online

### Set Root Password:

```
Create a STRONG password like: MyVps#2024!Secure
```

**IMPORTANT**: Write this password down! You'll need it to connect.

### Set Hostname:

```
Enter: openclaw-server
```

### Click "Continue" and Wait:

- Setup takes 3-5 minutes
- Status will change from "Installing" to "Running"

---

## Step 1.8: Get Your VPS Information

After setup completes, go to your VPS dashboard and find:

### Information You Need (Write These Down!):

| Item              | Where to Find     | Your Value             |
| ----------------- | ----------------- | ---------------------- |
| **IP Address**    | VPS Overview page | **\*\***\_\_\_**\*\*** |
| **Root Password** | You created it    | **\*\***\_\_\_**\*\*** |
| **SSH Port**      | Usually 22        | 22                     |
| **Username**      | Default           | root                   |

### Example:

```
IP Address: 185.199.123.45
Username: root
Password: MyVps#2024!Secure
Port: 22
```

---

## Step 1.9: (Optional) Buy a Domain

While on Hostinger:

1. Click **"Domains"** in left sidebar
2. Click **"Register a new domain"**
3. Search for your desired domain name

### Suggested Domain Names:

- `yourbrand-ai.com`
- `yourbrand-openclaw.com`
- `ai-assistant.yourbrand.com`

### Pricing:

- `.com` domains: ~$9-15/year
- `.ai` domains: ~$50-80/year
- `.io` domains: ~$25-40/year

### After Purchase:

1. Domain will appear in your Hostinger Dashboard
2. We'll configure DNS later in the setup

---

## What You Should Have Now

After completing this step, you should have:

- [ ] Hostinger account created
- [ ] VPS KVM 2 purchased and active
- [ ] Ubuntu 24.04 installed
- [ ] Root password saved
- [ ] VPS IP address noted
- [ ] (Optional) Domain name purchased

---

## Common Issues & Solutions

### "VPS stuck on Installing"

- Wait up to 10 minutes
- If still stuck, contact Hostinger support chat

### "Forgot root password"

- Go to VPS dashboard
- Click "Settings" → "Change Root Password"
- Set a new password

### "Can't find VPS IP"

- Go to VPS dashboard
- Look for "IP Address" or "Server Details" section

---

## Next Step

Once you have your VPS ready with:

- IP Address
- Root Password
- Ubuntu 24.04 installed

Proceed to: **[02-CONNECT-TO-VPS.md](02-CONNECT-TO-VPS.md)**

---

## Need Help?

- **Hostinger Support**: 24/7 live chat on their website
- **Response Time**: Usually within 5 minutes
- Click the chat bubble on Hostinger website
