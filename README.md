# POS Computer Setup Scripts

Automated deployment toolkit for Windows-based POS workstations. Reduces a full POS computer setup from a manual multi-hour process to a single guided script run. Built for multi-location retail environments with 50+ endpoints.

---

## Scripts

### `INSTALL.bat` — Main deployment script
Orchestrated installer that walks through the full POS workstation setup in sequence. Handles the entire deployment pipeline with per-step error handling and graceful fallthrough — if one component fails, the rest continue.

**What it does:**
- Auto-elevates to administrator if not already running as admin
- Installs core software suite silently via MSI:
  - Mozilla Thunderbird
  - Google Chrome (with AdBlock extension pre-registered via registry)
  - OnlyOffice
  - OpenVPN (prompts for legacy or current version)
  - WinRAR (via PowerShell installer)
  - AnyDesk (silent install, autostart enabled)
- Installs and registers POS-specific software:
  - SIMManager (with registration key reference)
  - MySIMEditor (Windows XP compatibility layer applied automatically)
  - SAM4 fiscal printer driver
- Checks for Ukrainian language pack, installs if missing
- Copies 1C RDP shortcuts to the desktop
- Optionally installs the `genericDriverJsonETH` terminal service
- Renames the machine hostname (prompted)
- Creates a local `Admin` account with administrator privileges
- Applies power plan settings — disables screen timeout, sleep, and USB suspend
- Restores "This PC" desktop icon
- Cleans up temp files

---

### `generic-improved.bat` — Terminal service installer
Installs and configures the `genericDriverJsonETH` POS terminal driver as a Windows service.

**What it does:**
- Detects if the service is already installed, offers clean uninstall
- Copies the executable and failback scripts to a persistent location
- Prompts for the terminal IP address (last octet only, assumes `192.168.50.x` subnet)
- Registers the service with auto-restart on failure via `sc failure`
- Calls `find_mac.ps1` to resolve and store the terminal MAC address
- Opens TCP port 3000 in Windows Firewall (inbound + outbound)

---

### `generic-failback.bat` — Terminal service failure handler
Runs automatically on service failure. Reads the IP address from the service binary path arguments and runs a connectivity check.

---

### `find_mac.ps1` — MAC address resolver
Takes an IP address as parameter, resolves the corresponding MAC address and returns it for storage.

---

### `create_backup.ps1` — Backup script
Creates a backup of specified POS data.

---

### `WinRAR.ps1` — WinRAR installer helper
Handles WinRAR silent installation with license registration.

---

## Usage

### Full workstation deployment
```
1. Place all files and installers in the same folder
2. Run INSTALL.bat
3. Follow the prompts
```

Required installers in the same directory:
```
Thunderbird.msi
Chrome.msi
OnlyOffice.msi
OpenVPN-New.msi
OpenVPN-Old.msi
Anydesk.exe
SIMManager.exe
SAM4.exe
MySIMEditor\
1C.rdp
1C-clearCache.rdp
SMANAGER_REGISTRATION.txt
```

### Terminal service only
```
Run generic-improved.bat as Administrator
Enter the last octet of the terminal IP when prompted
```

---

## Environment

- Windows 10/11
- PowerShell 5.1+
- Administrator privileges required
- Target subnet: `192.168.50.0/24`
- Terminal service port: `3000/TCP`
