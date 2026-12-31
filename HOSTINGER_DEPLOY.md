# Hostinger Live Deployment Guide (via GitHub)

This repository is pre-configured to automatically build and deploy the **Fun Star Super Admin Panel** (`admin-dashboard`) to **Hostinger** whenever changes are pushed to `main`.

You can connect Hostinger using **either** Method 1 (easiest — zero passwords needed) or Method 2 (fully automatic FTP push).

---

## Method 1: Hostinger hPanel → Git (Recommended & Fastest)

Every push to `main` automatically builds the production bundle (including `.htaccess`) and updates the **`hostinger-live`** branch.

1. Log in to **Hostinger hPanel** → select your website → **Advanced** → **Git**.
2. Fill in **Create a New Repository**:
   - **Repository:** `https://github.com/prio2002/voice-chat.git`
   - **Branch:** `hostinger-live`
   - **Install Path:** leave empty (deploys to `public_html/`) or type `admin` (deploys to `yourdomain.com/admin`)
3. Click **Create**, then click **Deploy**.
4. *(Optional Auto-Update)* Click **Auto Deployment** in Hostinger hPanel, copy the **Webhook URL**, and add it in GitHub:
   - GitHub Repo → **Settings** → **Webhooks** → **Add webhook** → paste the Hostinger Webhook URL → Content type: `application/json` → **Add webhook**.

---

## Method 2: GitHub Actions → Hostinger FTP Auto-Deploy

If you prefer GitHub Actions to upload files directly into your Hostinger `public_html`:

1. In **Hostinger hPanel** → **Files** → **FTP Accounts**, note your:
   - FTP IP / Hostname (e.g., `ftp.yourdomain.com` or server IP)
   - FTP Username (e.g., `u123456789`)
   - FTP Password
2. In **GitHub** (`prio2002/voice-chat`) → **Settings** → **Secrets and variables** → **Actions** → **New repository secret**, add:
   - `HOSTINGER_FTP_SERVER` → your FTP hostname/IP
   - `HOSTINGER_FTP_USERNAME` → your FTP username
   - `HOSTINGER_FTP_PASSWORD` → your FTP password
   - *(Optional)* `HOSTINGER_FTP_DIR` → default is `./public_html/` (set `./public_html/admin/` for a subfolder)
3. Go to **GitHub Actions** → **Deploy Fun Star Admin to Hostinger** → **Run workflow** (or push to `main`).
