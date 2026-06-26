# Ubuntu

# new script to install MaXX Desktop on Ubuntu 24.04

# 🦖 MaXX Interactive Desktop (SGI/IRIX) - Bare-Metal Installation Guide

Welcome to the ultimate guide to turning a standard x86_64 PC (like an Intel Core i7) into a true 90s Silicon Graphics workstation using **MaXX Interactive Desktop**. 

This checklist will take you from a blank hard drive to a fully functional IRIX clone.

---

## Phase 1: Preparation (The Tools)
- [ ] **Download the OS:** Download the latest [Ubuntu Server 24.04 LTS (x86_64)](https://ubuntu.com/download/server). *(We use the Server edition to avoid installing GNOME/GDM3 and keep the system pure and lightweight).*
- [ ] **Download a Flashing Tool:** Get [BalenaEtcher](https://etcher.balena.io/) or [Rufus](https://rufus.ie/).
- [ ] **Create the Bootable USB:** Plug in a USB flash drive (at least 8GB), open your flashing tool, select the Ubuntu ISO, and flash it to the drive.

## Phase 2: OS Installation (The Foundation)
- [ ] **Boot the PC:** Plug the USB into your target machine, turn it on, and press the Boot Menu key (usually `F12`, `F8`, or `F2`) to boot from the USB.
- [ ] **Install Ubuntu:** Follow the on-screen Ubuntu installer. 
  - *Important:* When asked to create a user, name it appropriately (e.g., `sgi`). This will be your main desktop user.
- [ ] **Enable SSH (Highly Recommended):** During the installation, check the box that says **"Install OpenSSH server"**. This will allow you to easily copy/paste commands from another computer later.
- [ ] **Finish & Reboot:** Once the installation is complete, remove the USB drive and reboot the machine.

## Phase 3: The Magic Script (OS Preparation)
- [ ] **Log In:** Log into your fresh terminal using the user you created (e.g., `sgi`).
- [ ] **Download the Script:** Fetch the preparation script from this repository:
  ```bash
  wget [https://raw.githubusercontent.com/YOUR_GITHUB_NAME/YOUR_REPO/main/maxx-desktop-installer.sh](https://raw.githubusercontent.com/YOUR_GITHUB_NAME/YOUR_REPO/main/maxx-desktop-installer.sh)
