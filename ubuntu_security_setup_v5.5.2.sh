#!/bin/bash
# ==============================================================================
# Ubuntu System Hardening & Security Suite v5.5.2
# (Tvåspråkig SV/EN + Modulära Tiles + Självtest & Quad9-lås + Offline Karta)
# ==============================================================================
# Konfigurerar / Configures (9 steg / 9 steps):
#   1. Språkval / Language Selection (Svenska / English)
#   2. StevenBlack unified hosts (/etc/hosts)
#   3. Quad9 DNS-over-TLS + valfri spärr av routerns DHCP-DNS
#   4. UFW brandvägg + Dynamisk Geoblockering + Separerad Threat Intel
#   5. NetGuard Lokal Web-UI v5.5.2 (http://127.0.0.1:8765) med:
#      - Språkflagga högst upp (🇸🇪 SV / 🇬🇧 EN)
#      - Modulära Tiles (3/4/6 lika stora boxar, drag-and-drop, bredda/minska)
#      - Självtest-tile & Tvinga Quad9 (ignorera DHCP-DNS)
#      - Dynamisk Geoblock-rullista (SE-spärr) + Offline Världskarta
#      - CSRF-token, XSS/CSP, systemd-sandboxing & auto-update timer
#   6. Nätverksöversikt / Network Overview (skrivskyddad / read-only)
#   7. ClamAV Antivirus (Lättviktig daglig clamscan + automatisk Downloads-vakt med notis, 0 MB RAM i vila)
#   8. WireGuard VPN (.conf import i NetworkManager)
#   9. Kärnhärdning / Kernel Hardening (sysctl)
#
# Inbyggd README (Svenska + Engelska):
#   - Skapas automatiskt som README.md bredvid skriptet och i /opt/netguard-ui/README.md
#   - Läs utan att installera: ./ubuntu_security_setup_v5.5.2.sh --readme
# ==============================================================================

set -euo pipefail

write_readme() {
    local dest="$1"
    cat << 'READMEEOF' > "$dest"
# Ubuntu System Hardening & Security Suite (NetGuard v5.5.2)

*(Svenska först — English version below)*

---

## 🇸🇪 Svenska

### Vad som är gjort (Sammanfattning)
Det här skriptet har byggt ett flerlagers, resurssnålt och helt lokalt säkerhetsskydd på din Ubuntu-dator — utan tunga bakgrundsdaemons, molnberoenden eller Snap-paket. Jämfört med en standardinstallation av Ubuntu har följande införts:

* **Tvåspråkigt gränssnitt (SV/EN):** Val av språk direkt i steg 1 samt snabbväxlare med flaggor (`🇸🇪 SV` / `🇬🇧 EN`) högst upp i NetGuard UI.
* **Nätverks- & domänskydd:** ~150 000+ skadliga/spårningsdomäner blockerade i `/etc/hosts` + krypterad Quad9 DNS-over-TLS med möjlighet att spärra routerns okrypterade DHCP-DNS.
* **Aktiv brandvägg & hotintelligens:** UFW (*Default Deny Incoming*) + kärnbaserade `ipset`-listor för botnät/C2 (in + ut), skannings-IP:n (enbart in) och valfria geoblockerade länder.
* **Lokal säkerhetspanel (NetGuard UI):** Härdad webbapp på `http://127.0.0.1:8765` med modulära Tiles (3/4/6 i rad, dra-och-släpp), offline världskarta, exakt *"Varför flaggad?"*-förklaring, dynamisk geoblock-rullista och inbyggd **Självtest & Quad9-lås**-ruta.
* **Lättviktigt antivirus & kärnhärdning:** Daglig `clamscan` (0 MB RAM i vila) med karantän + `.sfp`-undantag, valfri WireGuard VPN-import, `sysctl`-härdning och automatisk uppdateringstimer.

---

### Förklaring steg för steg (samma stegprincip som under installationen)

#### [Steg 1/9] Språkval / Language Selection
* **Vad det är:** Låter dig välja Svenska eller Engelska för både installationsguiden och NetGuard Web-UI.
* **Vad som gjorts:** Sparat ditt språkval i `/var/lib/netguard-ui/lang.json` (kan ändras när som helst via flaggorna högst upp i NetGuard UI).

#### [Steg 2/9] StevenBlack Unified Hosts (`/etc/hosts`)
* **Vad det är:** Lokal blocklista över 150 000+ domäner för skadlig kod, phishing, spårning och reklam.
* **Vad som gjorts:** Säkerhetskopierat `/etc/hosts` till `/var/backups/ubuntu-security-suite/` (3 senaste sparas), bevarat dina egna rader ovanför blocket och pekat blockerade domäner till `0.0.0.0`.

#### [Steg 3/9] Quad9 DNS-over-TLS & DHCP-DNS-spärr
* **Vad det är:** Krypterad DNS (DNS-over-TLS) via Quad9 med inbyggt malware-filter.
* **Vad som gjorts:** Konfigurerat `/etc/systemd/resolved.conf.d/quad9.conf` (IPv4/IPv6), valfritt satt `ignore-auto-dns yes` mot routerns DHCP-DNS samt valfritt spärrat webbläsarnas egen DNS-over-HTTPS (Firefox, Chrome, Chromium, Brave + `use-application-dns.net`). Båda kan växlas med ett klick i NetGuard UI.

#### [Steg 4/9] UFW Brandvägg, Dynamisk Geoblockering & Separerad Threat Intel
* **Vad det är:** UFW kombinerat med kärnbaserade `ipset`-tabeller (`maxelem 262144`).
* **Vad som gjorts:** Aktiverat UFW (*Default Deny Incoming*), laddat `threat_intel_v4` (IN+UT: Spamhaus DROP/EDROP + Abuse.ch Feodo), `blocklist_de_v4` (ENBART IN: Blocklist.de) och `geoblock_v4`/`geoblock_v6` (standard: RU), sparat källmetadata i `/var/lib/netguard-ui/threat_sources.json` samt aktiverat `ipset-restore.service` vid boot.

#### [Steg 5/9] NetGuard Web-UI v5.5.2 (`http://127.0.0.1:8765`), CLI & Auto-uppdatering
* **Vad det är:** Härdad lokal kontrollpanel och terminalkommandot `sudo ubuntu_security`.
* **Vad som gjorts:**
  - **Språkflaggor (`🇸🇪 SV` / `🇬🇧 EN`)** högst upp i toppmenyn.
  - **Modulära Tiles:** Välj 3, 4 eller 6 lika stora boxar i rad, dra-och-släpp, ändra bredd (`−`/`+`) och visa/dölj moduler (sparas i `/var/lib/netguard-ui/layout.json`).
  - **🧪 Självtest & Quad9-lås:** Verifierar StevenBlack, Quad9 DoT, DHCP-DNS-spärr, Geoblock, `sysctl`, timers och CSRF med ett klick — och låter dig slå på/av **Tvinga Quad9** direkt.
  - **Dynamisk Geoblockering & Offline Karta:** Rullista (med spärr mot `SE` och varning för CDN-länder) + 100 % lokal SVG-karta med klickbara ploppar.
  - **Härdning & Timer:** API-token (`X-NetGuard-Token`), CSRF/Host/Origin-koll, XSS-escaping + CSP-nonce, `systemd`-sandboxing samt `ubuntu-security-update.timer` (mån & tors 04:00).

#### [Steg 6/9] Nätverksöversikt (Skrivskyddad kontroll)
* **Vad det är:** Ren statuskontroll utan systemändringar (nätverkskort, DNS, lyssnande portar, etablerade anslutningar och UFW).

#### [Steg 7/9] ClamAV Antivirus & Automatisk Nedladdningsvakt (0 MB RAM i vila)
* **Vad det är:** Resurssnålt virusskydd utan tung bakgrundsdaemon, kombinerat med automatisk skanning av nya filer i din nedladdningsmapp.
* **Vad som gjorts:**
  - Installerat `clamav` + `libnotify-bin` och uppdaterat virussignaturerna via `freshclam`.
  - Aktiverat daglig `clamav-daily-scan.timer` (`Nice=15`, `IOSchedulingClass=idle`, exkluderar Steam/Ollama/Android/cache) med karantän i `/var/quarantine` och SHA256-undantag i `/var/lib/clamav/netguard_accepted.sfp`.
  - Aktiverat `netguard-downloads.path` som övervakar nedladdningsmappen (0 MB RAM i vila), hoppar över `.part`/`.crdownload`, visar skrivbordsnotisen *"Söker igenom fil \"<namn>\" i ./downloads"*, loggar senast genomsökta fil (namn, tid och resultat) i **ClamAV Karantän**-rutan och flyttar ev. hot till `/var/quarantine`.

#### [Steg 8/9] WireGuard VPN (Importera `.conf`-fil)
* **Vad det är:** Direkt import av valfri `.conf`-profil (Mullvad, Proton VPN m.fl.) i Ubuntus NetworkManager via `wireguard-tools`, med live-status i NetGuard UI.

#### [Steg 9/9] Kärnhärdning (`/etc/sysctl.d/zz-netguard.conf`)
* **Vad det är:** Skärper Linux-kärnans nätverks- och säkerhetsparametrar utan att störa spel eller VPN (`rp_filter=2`, `tcp_syncookies=1`, ICMP-redirects av, `dmesg_restrict=1`, `kptr_restrict=2`).

### Felsökning (Snabbguide)
| Symtom | Snabbtest | Vanligaste lösning |
| :--- | :--- | :--- |
| **Inget internet med VPN** | `sudo ubuntu_security doctor` | Byt `DNSOverTLS=opportunistic` i `quad9.conf` eller byt Mullvad-DNS bort från `100.64.x.x` om Tailscale används. |
| **En vanlig sajt laddar inte** | `getent hosts <domän>` | Svarar den `0.0.0.0` blockeras den av StevenBlack; annars kolla **Blockerade paket** i UI:t. |
| **Egen fil försvann ur Downloads** | Öppna **ClamAV Karantän** i UI:t | Klicka på **Godkänn risk & återställ** för att vitlista filens SHA256. |
| **UI:t laddar inte (`127.0.0.1:8765`)** | `systemctl status netguard-ui` | Kontrollera loggen med `journalctl -u netguard-ui -n 20`. |

### Kommandon & verifiering
* Öppna UI: `http://127.0.0.1:8765` (klicka på **🎓 Guide** högst upp för interaktiv tutorial)
* Felsök / uppdatera / status / README: `sudo ubuntu_security [doctor|update|status|readme]`
* Läs README utan installation: `./ubuntu_security_setup_v5.5.2.sh --readme`

### Avinstallation (Återställ till standard-Ubuntu)
1. **Stoppa och ta bort tjänster & timers:**
   ```bash
   sudo systemctl disable --now netguard-ui.service ubuntu-security-update.timer clamav-daily-scan.timer netguard-downloads.path ipset-restore.service 2>/dev/null || true
   sudo rm -f /etc/systemd/system/netguard-ui.service /etc/systemd/system/ubuntu-security-update.{service,timer} /etc/systemd/system/clamav-daily-scan.{service,timer} /etc/systemd/system/netguard-downloads.{service,path} /etc/systemd/system/ipset-restore.service
   sudo systemctl daemon-reload
   ```
2. **Rensa UFW-regler och `ipset`-listor:**
   ```bash
   sudo sed -i '/# === NETGUARD_RULES_V4 START ===/,/# === NETGUARD_RULES_V4 END ===/d' /etc/ufw/before.rules
   sudo sed -i '/# === NETGUARD_RULES_V6 START ===/,/# === NETGUARD_RULES_V6 END ===/d' /etc/ufw/before6.rules
   sudo ufw reload
   for s in geoblock_v4 geoblock_v6 threat_intel_v4 blocklist_de_v4 manual_block_v4 whitelist_v4; do sudo ipset destroy "$s" 2>/dev/null || true; done
   sudo rm -f /etc/iptables/ipset.rules
   ```
3. **Återställ `/etc/hosts`, webbläsar-DoH, Quad9 DoT och DHCP-DNS:**
   ```bash
   sudo /usr/local/sbin/netguard-helper browser-doh off 2>/dev/null || true
   sudo sed -i '/# === STEVENBLACK START ===/,$d' /etc/hosts
   sudo rm -f /etc/systemd/resolved.conf.d/quad9.conf
   ACTIVE_CONN=$(nmcli -t -f NAME,TYPE connection show --active | grep -E ':(802-3-ethernet|802-11-wireless)$' | head -n 1 | cut -d: -f1)
   if [[ -n "$ACTIVE_CONN" ]]; then sudo nmcli connection modify "$ACTIVE_CONN" ipv4.ignore-auto-dns no ipv6.ignore-auto-dns no && sudo nmcli connection up "$ACTIVE_CONN" >/dev/null 2>&1 || true; fi
   sudo systemctl restart systemd-resolved
   ```
4. **Ta bort `sysctl`, NetGuard-filer och genvägar:**
   ```bash
   sudo rm -f /etc/sysctl.d/zz-netguard.conf /etc/sysctl.d/99-netguard.conf /etc/logrotate.d/ubuntu-security-suite && sudo sysctl --system >/dev/null 2>&1 || true
   sudo rm -rf /opt/netguard-ui /var/lib/netguard-ui /var/log/ubuntu-security-suite /var/backups/ubuntu-security-suite
   sudo rm -f /usr/local/bin/ubuntu_security /usr/local/bin/netguard-scan-downloads.sh /usr/local/sbin/netguard-helper /etc/sudoers.d/netguard /var/lib/clamav/netguard_accepted.sfp ~/.local/share/applications/netguard-ui.desktop
   sudo userdel netguard 2>/dev/null || true
   ```
5. **Valfritt — ta bort karantän och paket:**
   ```bash
   sudo rm -rf /var/quarantine
   sudo apt purge -y clamav ipset geoip-bin geoip-database && sudo apt autoremove -y
   ```

---

## 🇬🇧 English

### What Has Been Done (Summary)
This script builds a multi-layered, lightweight, fully local defense-in-depth setup on your Ubuntu system — without heavy background daemons, cloud dependencies, or Snap packages:

* **Bilingual Interface (SV/EN):** Choose Swedish or English in Step 1, plus a top-bar flag switcher (`🇸🇪 SV` / `🇬🇧 EN`) inside NetGuard UI.
* **Network & Domain Protection:** ~150,000+ malicious and tracking domains blocked in `/etc/hosts` + encrypted Quad9 DNS-over-TLS with optional blocking of your router's unencrypted DHCP-DNS.
* **Active Firewall & Threat Intel:** UFW (*Default Deny Incoming*) + kernel-level `ipset` lists blocking botnets/C2 (in + out), scanners (in only), and dynamic geoblocked countries.
* **Local Security Dashboard (NetGuard UI):** Hardened web app at `http://127.0.0.1:8765` with modular Tiles (3/4/6 per row, drag-and-drop), offline world map, *"Why flagged?"* source metadata, dynamic geoblock dropdown, and a built-in **Self-Test & Quad9 Lock** tile.
* **Lightweight Antivirus & Kernel Hardening:** Daily `clamscan` (0 MB RAM idle) with quarantine + `.sfp` whitelisting, optional WireGuard VPN import, `sysctl` hardening, and automated update timer.

---

### Step-by-Step Explanation (Matching the Installation Flow)

#### [Step 1/9] Language Selection (Swedish / English)
* **What it is:** Lets you pick Swedish or English for both the installer and NetGuard Web UI.
* **What was done:** Saved your preference in `/var/lib/netguard-ui/lang.json` (switchable anytime via the top-bar flags in NetGuard UI).

#### [Step 2/9] StevenBlack Unified Hosts (`/etc/hosts`)
* **What it is:** Local blocklist of 150,000+ malware, phishing, tracking, and ad domains.
* **What was done:** Backed up `/etc/hosts` to `/var/backups/ubuntu-security-suite/` (keeps last 3), preserved custom entries above the block, and pointed blocked domains to `0.0.0.0`.

#### [Step 3/9] Quad9 DNS-over-TLS & DHCP-DNS Lock
* **What it is:** Encrypted DNS (DNS-over-TLS) via Quad9 with built-in malware filtering.
* **What was done:** Configured `/etc/systemd/resolved.conf.d/quad9.conf` (IPv4/IPv6), optionally enabled `ignore-auto-dns yes` against router DHCP-DNS, and optionally locked out browser built-in DNS-over-HTTPS (Firefox, Chrome, Chromium, Brave + `use-application-dns.net`). Both are toggleable with one click in NetGuard UI.

#### [Step 4/9] UFW Firewall, Dynamic Geoblocking & Separated Threat Intel
* **What it is:** UFW paired with kernel-level `ipset` tables (`maxelem 262144`).
* **What was done:** Enabled UFW (*Default Deny Incoming*), loaded `threat_intel_v4` (IN+OUT: Spamhaus DROP/EDROP + Abuse.ch Feodo), `blocklist_de_v4` (IN ONLY: Blocklist.de), and `geoblock_v4`/`geoblock_v6` (default: RU), saved source metadata in `/var/lib/netguard-ui/threat_sources.json`, and enabled `ipset-restore.service` on boot.

#### [Step 5/9] NetGuard Web UI v5.5.2 (`http://127.0.0.1:8765`), CLI & Automated Updates
* **What it is:** Hardened local dashboard and the `sudo ubuntu_security` CLI tool.
* **What was done:**
  - **Language Flags (`🇸🇪 SV` / `🇬🇧 EN`)** in the top header.
  - **Modular Tiles:** Switch between 3, 4, or 6 equal-sized tiles per row, drag-and-drop, resize horizontally (`−`/`+`), and show/hide modules (saved in `/var/lib/netguard-ui/layout.json`).
  - **🧪 Self-Test & Quad9 Lock:** Safely verifies StevenBlack, Quad9 DoT, DHCP-DNS lock, Geoblocking, `sysctl`, timers, and CSRF with one click — plus a toggle for **Force Quad9**.
  - **Dynamic Geoblocking & Offline Map:** Dropdown selector (with `SE` lockout guardrail and CDN warnings) + 100% local SVG map with clickable pins.
  - **Hardening & Timer:** API token (`X-NetGuard-Token`), CSRF/Host/Origin checks, XSS escaping + CSP nonce, `systemd` sandboxing, and `ubuntu-security-update.timer` (Mon & Thu 04:00).

#### [Step 6/9] Network Overview (Read-Only Check)
* **What it is:** Non-destructive status snapshot (interfaces, DNS, listening ports, established connections, UFW).

#### [Step 7/9] ClamAV Antivirus & Automatic Download Watcher (0 MB RAM Idle)
* **What it is:** Resource-friendly antivirus without heavy background daemons, paired with automatic scanning of newly downloaded files.
* **What was done:**
  - Installed `clamav` + `libnotify-bin` and updated signatures via `freshclam`.
  - Enabled daily `clamav-daily-scan.timer` (`Nice=15`, `IOSchedulingClass=idle`, excluding Steam/Ollama/Android/cache) with quarantine in `/var/quarantine` and SHA256 whitelisting in `/var/lib/clamav/netguard_accepted.sfp`.
  - Enabled `netguard-downloads.path` to watch your Downloads folder (0 MB RAM idle), skip `.part`/`.crdownload` temp files, show a desktop notification when scanning new files, display the latest scanned file (name, time, result) in the **ClamAV Quarantine** tile, and quarantine any threats in `/var/quarantine`.

#### [Step 8/9] WireGuard VPN (Import `.conf` Profile)
* **What it is:** Imports any standard `.conf` file (Mullvad, Proton VPN, etc.) directly into Ubuntu's NetworkManager via `wireguard-tools`, with live status in NetGuard UI.

#### [Step 9/9] Kernel Hardening (`/etc/sysctl.d/zz-netguard.conf`)
* **What it is:** Tightens Linux kernel networking and security parameters without breaking gaming or VPN (`rp_filter=2`, `tcp_syncookies=1`, ICMP redirects off, `dmesg_restrict=1`, `kptr_restrict=2`).

### Troubleshooting (Quick Guide)
| Symptom | Quick Check | Most Common Fix |
| :--- | :--- | :--- |
| **No internet with VPN on** | `sudo ubuntu_security doctor` | Set `DNSOverTLS=opportunistic` in `quad9.conf` or change VPN DNS away from `100.64.x.x` if Tailscale is active. |
| **Legitimate site won't load** | `getent hosts <domain>` | If it returns `0.0.0.0`, it is blocked by StevenBlack; otherwise check **Blocked Packets** in the UI. |
| **Downloaded file vanished** | Open **ClamAV Quarantine** in UI | Click **Approve risk & restore** to whitelist its SHA256 hash. |
| **UI won't load (`127.0.0.1:8765`)** | `systemctl status netguard-ui` | Inspect logs with `journalctl -u netguard-ui -n 20`. |

### Commands & Verification
* Open UI: `http://127.0.0.1:8765` (click **🎓 Guide** in the top bar for the interactive tutorial)
* Diagnose / update / status / README: `sudo ubuntu_security [doctor|update|status|readme]`
* Read README without installing: `./ubuntu_security_setup_v5.5.2.sh --readme`

### Uninstallation (Revert to Vanilla Ubuntu)
1. **Stop and remove services & timers:**
   ```bash
   sudo systemctl disable --now netguard-ui.service ubuntu-security-update.timer clamav-daily-scan.timer netguard-downloads.path ipset-restore.service 2>/dev/null || true
   sudo rm -f /etc/systemd/system/netguard-ui.service /etc/systemd/system/ubuntu-security-update.{service,timer} /etc/systemd/system/clamav-daily-scan.{service,timer} /etc/systemd/system/netguard-downloads.{service,path} /etc/systemd/system/ipset-restore.service
   sudo systemctl daemon-reload
   ```
2. **Clean UFW rules and destroy `ipset` lists:**
   ```bash
   sudo sed -i '/# === NETGUARD_RULES_V4 START ===/,/# === NETGUARD_RULES_V4 END ===/d' /etc/ufw/before.rules
   sudo sed -i '/# === NETGUARD_RULES_V6 START ===/,/# === NETGUARD_RULES_V6 END ===/d' /etc/ufw/before6.rules
   sudo ufw reload
   for s in geoblock_v4 geoblock_v6 threat_intel_v4 blocklist_de_v4 manual_block_v4 whitelist_v4; do sudo ipset destroy "$s" 2>/dev/null || true; done
   sudo rm -f /etc/iptables/ipset.rules
   ```
3. **Restore `/etc/hosts`, browser DoH, Quad9 DoT, and DHCP-DNS:**
   ```bash
   sudo /usr/local/sbin/netguard-helper browser-doh off 2>/dev/null || true
   sudo sed -i '/# === STEVENBLACK START ===/,$d' /etc/hosts
   sudo rm -f /etc/systemd/resolved.conf.d/quad9.conf
   ACTIVE_CONN=$(nmcli -t -f NAME,TYPE connection show --active | grep -E ':(802-3-ethernet|802-11-wireless)$' | head -n 1 | cut -d: -f1)
   if [[ -n "$ACTIVE_CONN" ]]; then sudo nmcli connection modify "$ACTIVE_CONN" ipv4.ignore-auto-dns no ipv6.ignore-auto-dns no && sudo nmcli connection up "$ACTIVE_CONN" >/dev/null 2>&1 || true; fi
   sudo systemctl restart systemd-resolved
   ```
4. **Remove `sysctl`, NetGuard files, and desktop entry:**
   ```bash
   sudo rm -f /etc/sysctl.d/zz-netguard.conf /etc/sysctl.d/99-netguard.conf /etc/logrotate.d/ubuntu-security-suite && sudo sysctl --system >/dev/null 2>&1 || true
   sudo rm -rf /opt/netguard-ui /var/lib/netguard-ui /var/log/ubuntu-security-suite /var/backups/ubuntu-security-suite
   sudo rm -f /usr/local/bin/ubuntu_security /usr/local/bin/netguard-scan-downloads.sh /usr/local/sbin/netguard-helper /etc/sudoers.d/netguard /var/lib/clamav/netguard_accepted.sfp ~/.local/share/applications/netguard-ui.desktop
   sudo userdel netguard 2>/dev/null || true
   ```
5. **Optional — remove quarantine and installed packages:**
   ```bash
   sudo rm -rf /var/quarantine
   sudo apt purge -y clamav ipset geoip-bin geoip-database && sudo apt autoremove -y
   ```
READMEEOF
}

if [[ "${1:-}" == "--readme" || "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
    write_readme /dev/stdout
    exit 0
fi

if [[ $EUID -ne 0 ]]; then
   echo "Fel / Error: Detta skript måste köras med sudo / Run with sudo: sudo $0" >&2
   exit 1
fi

TARGET_USER="${SUDO_USER:-$USER}"
TARGET_UID=$(id -u "$TARGET_USER")
TARGET_HOME=$(getent passwd "$TARGET_USER" | cut -d: -f6)
DOWNLOAD_DIR=$(sudo -u "$TARGET_USER" xdg-user-dir DOWNLOAD 2>/dev/null || echo "$TARGET_HOME/Hämtningar")
[[ ! -d "$DOWNLOAD_DIR" ]] && DOWNLOAD_DIR="$TARGET_HOME/Downloads"
if [[ ! -d "$DOWNLOAD_DIR" ]]; then
    mkdir -p "$DOWNLOAD_DIR"
    chown "$TARGET_USER:$TARGET_USER" "$DOWNLOAD_DIR"
fi
mkdir -p /opt/netguard-ui /var/lib/netguard-ui /var/backups/ubuntu-security-suite

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
write_readme "$SCRIPT_DIR/README.md"
chown "$TARGET_USER:$TARGET_USER" "$SCRIPT_DIR/README.md" 2>/dev/null || true
chmod 644 "$SCRIPT_DIR/README.md"
write_readme /opt/netguard-ui/README.md
chmod 644 /opt/netguard-ui/README.md

TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT

UI_LANG="sv"

msg() {
    if [[ "$UI_LANG" == "en" ]]; then
        echo "$2"
    else
        echo "$1"
    fi
}

confirm() {
    local sv_prompt="$1"
    local en_prompt="$2"
    local reply
    echo ""
    if [[ "$UI_LANG" == "en" ]]; then
        read -r -p ">>> $en_prompt [y/N]: " reply
    else
        read -r -p ">>> $sv_prompt [j/N]: " reply
    fi
    [[ "$reply" =~ ^[JjYy]$ ]]
}

echo "================================================================="
echo " Ubuntu System Hardening & Security Suite v5.5.2 ($TARGET_USER)"
echo " README (SV/EN): $SCRIPT_DIR/README.md"
echo "================================================================="

# ------------------------------------------------------------------------------
# 1. SPRÅKVAL / LANGUAGE SELECTION
# ------------------------------------------------------------------------------
echo ""
echo "-----------------------------------------------------------------"
echo "[1/9] SPRÅK / LANGUAGE — English or Swedish?"
echo "-----------------------------------------------------------------"
echo "  1) Svenska (Swedish) [Standard/Default]"
echo "  2) English"
echo ""
read -r -p ">>> Välj språk / Choose language [1/2] (Enter = Svenska): " LANG_CHOICE
if [[ "${LANG_CHOICE,,}" =~ ^(2|e|en|english)$ ]]; then
    UI_LANG="en"
    echo "      Language set to: English (saved for installer & NetGuard UI)."
else
    UI_LANG="sv"
    echo "      Språk inställt på: Svenska (sparat för installation & NetGuard UI)."
fi
echo "{\"lang\": \"$UI_LANG\"}" > /var/lib/netguard-ui/lang.json
chmod 644 /var/lib/netguard-ui/lang.json

# ------------------------------------------------------------------------------
# 2. STEVENBLACK HOSTS-LISTA
# ------------------------------------------------------------------------------
echo ""
echo "-----------------------------------------------------------------"
msg "[2/9] STEVENBLACK UNIFIED HOSTS (/etc/hosts)" \
    "[2/9] STEVENBLACK UNIFIED HOSTS (/etc/hosts)"
echo "-----------------------------------------------------------------"
msg "Vad det är: Lokal blocklista över 150 000+ domäner för malware, phishing, spårning och reklam." \
    "What it is: Local blocklist of 150,000+ domains for malware, phishing, tracking, and ads."
msg "Vad som händer: Säkerhetskopierar /etc/hosts (3 senaste), bevarar egna rader och pekar skadliga domäner till 0.0.0.0." \
    "What happens: Backs up /etc/hosts (keeps last 3), preserves custom entries, and points blocked domains to 0.0.0.0."

if confirm "Vill du uppdatera /etc/hosts med StevenBlack unified hosts?" \
           "Update /etc/hosts with StevenBlack unified hosts?"; then
    if curl -fsSL --max-time 30 https://raw.githubusercontent.com/StevenBlack/hosts/master/hosts -o "$TMP_DIR/hosts.sb" \
       && [[ -s "$TMP_DIR/hosts.sb" ]] && grep -q "^0\.0\.0\.0 " "$TMP_DIR/hosts.sb"; then
        cp /etc/hosts "/var/backups/ubuntu-security-suite/hosts.bak.$(date +%Y%m%d_%H%M%S)"
        ls -1t /var/backups/ubuntu-security-suite/hosts.bak.* 2>/dev/null | tail -n +4 | xargs -r rm -f

        sed '/# === STEVENBLACK START ===/,$d' /etc/hosts > "$TMP_DIR/hosts.local"

        {
            cat "$TMP_DIR/hosts.local"
            echo ""
            echo "# === STEVENBLACK START ==="
            echo "# Lägg till egna manuella poster OVANFÖR denna sektion / Add custom entries ABOVE."
            grep -E "^0\.0\.0\.0 " "$TMP_DIR/hosts.sb"
            echo "# === STEVENBLACK END ==="
        } > "$TMP_DIR/hosts.new"

        cat "$TMP_DIR/hosts.new" > /etc/hosts
        chmod 644 /etc/hosts
        CNT=$(grep -c "^0\.0\.0\.0 " /etc/hosts)
        msg "      Klart. $CNT domäner blockerade." \
            "      Done. $CNT domains blocked."
    else
        msg "      Varning: Kunde inte hämta en giltig StevenBlack-fil. Hoppar över steg 2." \
            "      Warning: Could not fetch a valid StevenBlack file. Skipping step 2." >&2
    fi
else
    msg "      Hoppade över steg 2." "      Skipped step 2."
fi

# ------------------------------------------------------------------------------
# 3. QUAD9 DNS-OVER-TLS & DHCP-DNS-SPÄRR
# ------------------------------------------------------------------------------
echo ""
echo "-----------------------------------------------------------------"
msg "[3/9] QUAD9 DNS-OVER-TLS (/etc/systemd/resolved.conf.d/quad9.conf)" \
    "[3/9] QUAD9 DNS-OVER-TLS (/etc/systemd/resolved.conf.d/quad9.conf)"
echo "-----------------------------------------------------------------"
msg "Vad det är: Krypterad DNS (DNS-over-TLS) via Quad9 med inbyggt malware-filter." \
    "What it is: Encrypted DNS (DNS-over-TLS) via Quad9 with built-in malware filtering."
msg "Vad som händer: Krypterar DNS-frågor (IPv4 & IPv6) och erbjuder att spärra routerns okrypterade DHCP-DNS." \
    "What happens: Encrypts DNS queries (IPv4 & IPv6) and optionally ignores your router's unencrypted DHCP-DNS."

if confirm "Vill du aktivera Quad9 DNS-over-TLS?" \
           "Enable Quad9 DNS-over-TLS?"; then
    mkdir -p /etc/systemd/resolved.conf.d
    cat << 'EOF' > /etc/systemd/resolved.conf.d/quad9.conf
[Resolve]
DNS=9.9.9.9#dns.quad9.net 149.112.112.112#dns.quad9.net 2620:fe::fe#dns.quad9.net 2620:fe::9#dns.quad9.net
DNSOverTLS=opportunistic
DNSSEC=no
EOF

    systemctl restart systemd-resolved
    msg "      Klart. Quad9 DNS-over-TLS (IPv4 & IPv6) är aktivt." \
        "      Done. Quad9 DNS-over-TLS (IPv4 & IPv6) is active."

    if confirm "Vill du även spärra routerns DHCP-DNS (tvinga enbart Quad9) på aktiv nätverksprofil?" \
               "Also ignore router DHCP-DNS (force Quad9 only) on the active network connection?"; then
        ACTIVE_LINE=$(nmcli -t -f NAME,TYPE,DEVICE connection show --active 2>/dev/null | grep -E ':(802-3-ethernet|802-11-wireless):' | head -n 1 || true)
        if [[ -n "$ACTIVE_LINE" ]]; then
            NM_NAME=$(echo "$ACTIVE_LINE" | cut -d: -f1)
            NM_DEV=$(echo "$ACTIVE_LINE" | cut -d: -f3)
            nmcli connection modify "$NM_NAME" ipv4.ignore-auto-dns yes ipv6.ignore-auto-dns yes
            nmcli device reapply "$NM_DEV" >/dev/null 2>&1 || nmcli connection up "$NM_NAME" >/dev/null 2>&1 || true
            resolvectl flush-caches 2>/dev/null || true
            msg "      Klart! DHCP-DNS ignoreras nu på '$NM_NAME' (kan växlas i NetGuard UI)." \
                "      Done! DHCP-DNS is now ignored on '$NM_NAME' (toggleable in NetGuard UI)."
        else
            msg "      Hittade ingen aktiv Wi-Fi/Ethernet-profil via nmcli." \
                "      No active Wi-Fi/Ethernet profile found via nmcli."
        fi
    fi

    if confirm "Vill du även spärra webbläsarnas egen DNS-over-HTTPS (Firefox/Chrome/Chromium/Brave) så de inte går förbi Quad9 & StevenBlack?" \
               "Also disable browser built-in DNS-over-HTTPS (Firefox/Chrome/Chromium/Brave) so they cannot bypass Quad9 & StevenBlack?"; then
        mkdir -p /etc/firefox/policies /etc/opt/chrome/policies/managed /etc/chromium/policies/managed /etc/brave/policies/managed
        python3 - << 'DOHP'
import json, os
p = "/etc/firefox/policies/policies.json"
data = {}
if os.path.exists(p):
    try:
        with open(p, "r", encoding="utf-8") as f:
            data = json.load(f)
    except Exception:
        data = {}
if not isinstance(data, dict):
    data = {}
pol = data.get("policies")
if not isinstance(pol, dict):
    pol = {}
pol["DNSOverHTTPS"] = {"Enabled": False, "Locked": True}
data["policies"] = pol
with open(p, "w", encoding="utf-8") as f:
    json.dump(data, f, indent=2)
DOHP
        chmod 644 /etc/firefox/policies/policies.json
        echo '{"DnsOverHttpsMode": "off"}' | tee /etc/opt/chrome/policies/managed/netguard_dns.json /etc/chromium/policies/managed/netguard_dns.json /etc/brave/policies/managed/netguard_dns.json >/dev/null
        chmod 644 /etc/opt/chrome/policies/managed/netguard_dns.json /etc/chromium/policies/managed/netguard_dns.json /etc/brave/policies/managed/netguard_dns.json
        python3 - << 'HOSTON'
with open("/etc/hosts", "r", encoding="utf-8", errors="ignore") as f:
    content = f.read()
if "use-application-dns.net" not in content:
    with open("/etc/hosts", "w", encoding="utf-8") as f:
        f.write("0.0.0.0 use-application-dns.net\n" + content)
HOSTON
        msg "      Klart! Webbläsar-DoH spärrat (kan växlas med ett klick i NetGuard UI)." \
            "      Done! Browser DoH disabled (toggleable with one click in NetGuard UI)."
    fi
else
    msg "      Hoppade över steg 3." "      Skipped step 3."
fi

# ------------------------------------------------------------------------------
# 4. UFW BRANDVÄGG, DYNAMISK GEOBLOCKERING & SEPARERAD THREAT INTELLIGENCE
# ------------------------------------------------------------------------------
echo ""
echo "-----------------------------------------------------------------"
msg "[4/9] UFW BRANDVÄGG, DYNAMISK GEOBLOCKERING & THREAT INTEL" \
    "[4/9] UFW FIREWALL, DYNAMIC GEOBLOCKING & THREAT INTEL"
echo "-----------------------------------------------------------------"
msg "Vad det är: UFW (Default Deny Incoming) + ipset: Threat Intel IN+UT (Spamhaus/Abuse.ch), Blocklist.de ENBART IN och Dynamisk Geoblockering." \
    "What it is: UFW (Default Deny Incoming) + ipset: Threat Intel IN+OUT (Spamhaus/Abuse.ch), Blocklist.de IN ONLY, and Dynamic Geoblocking."

if confirm "Vill du konfigurera UFW, Dynamisk Geoblockering och Threat Intel?" \
           "Configure UFW, Dynamic Geoblocking, and Threat Intel?"; then
    apt-get update -qq
    apt-get install -y -qq ufw ipset curl python3

    if dpkg -l | grep -q "^ii  iptables-persistent"; then
        msg "      OBS: iptables-persistent är installerat och kan krocka med ipset-restore.service." \
            "      NOTE: iptables-persistent is installed and may conflict with ipset-restore.service."
        if confirm "Vill du ta bort iptables-persistent? (Svara N om du använder det för t.ex. egna Docker-regler)" \
                   "Remove iptables-persistent? (Answer N if you rely on it for custom Docker/iptables rules)"; then
            apt-get remove -y -qq iptables-persistent >/dev/null 2>&1 || true
        fi
    fi

    modprobe xt_set xt_limit ip6table_filter 2>/dev/null || true
    if ! (grep -qw "xt_set" /proc/modules 2>/dev/null || modprobe -q xt_set 2>/dev/null || [[ -d /sys/module/xt_set ]]); then
        msg "      VARNING: Kärnmodulen xt_set saknas. Hoppar över steg 4 innan UFW-reglerna ändras." \
            "      WARNING: Kernel module xt_set is unavailable. Skipping step 4 before modifying UFW rules." >&2
    else

    if [[ ! -f /var/lib/netguard-ui/geoblock.json ]]; then
        echo '{"countries": ["ru"]}' > /var/lib/netguard-ui/geoblock.json
        chmod 644 /var/lib/netguard-ui/geoblock.json
    fi

    ipset create whitelist_v4 hash:net family inet -exist
    ipset create manual_block_v4 hash:net family inet -exist
    ipset create geoblock_v4 hash:net family inet maxelem 262144 -exist
    ipset create geoblock_v6 hash:net family inet6 maxelem 262144 -exist
    ipset create threat_intel_v4 hash:net family inet maxelem 262144 -exist
    ipset create blocklist_de_v4 hash:net family inet maxelem 262144 -exist

    msg "      Hämtar Geoblock-zoner för valda länder..." \
        "      Downloading Geoblock zones for selected countries..."
    GEO_LIST=$(python3 -c 'import json; d=json.load(open("/var/lib/netguard-ui/geoblock.json")); print(" ".join(c.lower() for c in d.get("countries", []) if len(c)==2 and c.lower()!="se"))' 2>/dev/null || echo "ru")
    : > "$TMP_DIR/geo_v4.zone"
    : > "$TMP_DIR/geo_v6.zone"
    for cc in $GEO_LIST; do
        curl -fsSL --max-time 25 "https://www.ipdeny.com/ipblocks/data/countries/${cc}.zone" >> "$TMP_DIR/geo_v4.zone" 2>/dev/null || true
        echo "" >> "$TMP_DIR/geo_v4.zone"
        curl -fsSL --max-time 25 "https://www.ipdeny.com/ipv6/ipaddresses/blocks/${cc}.zone" >> "$TMP_DIR/geo_v6.zone" 2>/dev/null || true
        echo "" >> "$TMP_DIR/geo_v6.zone"
    done

    ipset create geoblock_v4_tmp hash:net family inet maxelem 262144 -exist
    ipset flush geoblock_v4_tmp
    if grep -qE "^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+/" "$TMP_DIR/geo_v4.zone"; then
        awk '/^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+\// {print "add geoblock_v4_tmp " $1}' "$TMP_DIR/geo_v4.zone" | sort -u | ipset restore -exist
    fi
    ipset swap geoblock_v4_tmp geoblock_v4
    ipset destroy geoblock_v4_tmp

    ipset create geoblock_v6_tmp hash:net family inet6 maxelem 262144 -exist
    ipset flush geoblock_v6_tmp
    if grep -qE "^[0-9a-fA-F:]+/" "$TMP_DIR/geo_v6.zone"; then
        awk '/^[0-9a-fA-F:]+\// {print "add geoblock_v6_tmp " $1}' "$TMP_DIR/geo_v6.zone" | sort -u | ipset restore -exist
    fi
    ipset swap geoblock_v6_tmp geoblock_v6
    ipset destroy geoblock_v6_tmp

    msg "      Hämtar Threat Intel (Spamhaus, Abuse.ch & Blocklist.de)..." \
        "      Downloading Threat Intel (Spamhaus, Abuse.ch & Blocklist.de)..."
    curl -fsSL --max-time 25 "https://www.spamhaus.org/drop/drop.txt" -o "$TMP_DIR/spamhaus_drop.txt" 2>/dev/null || : > "$TMP_DIR/spamhaus_drop.txt"
    curl -fsSL --max-time 25 "https://www.spamhaus.org/drop/edrop.txt" -o "$TMP_DIR/spamhaus_edrop.txt" 2>/dev/null || : > "$TMP_DIR/spamhaus_edrop.txt"
    curl -fsSL --max-time 25 "https://feodotracker.abuse.ch/downloads/ipblocklist_recommended.txt" -o "$TMP_DIR/feodo.txt" 2>/dev/null || : > "$TMP_DIR/feodo.txt"
    curl -fsSL --max-time 35 "https://lists.blocklist.de/lists/all.txt" -o "$TMP_DIR/blocklist_de.txt" 2>/dev/null || : > "$TMP_DIR/blocklist_de.txt"

    python3 - "$TMP_DIR" "/var/lib/netguard-ui/threat_sources.json" << 'PARSEPY'
import sys, os, re, json, ipaddress

tmp_dir, out_json = sys.argv[1], sys.argv[2]
ip_re = re.compile(r"^([0-9]{1,3}\.){3}[0-9]{1,3}(\/[0-9]{1,2})?$")

def is_public(entry):
    try:
        net = ipaddress.ip_network(entry, strict=False)
        return not (net.is_private or net.is_loopback or net.is_multicast or net.is_reserved or net.is_link_local)
    except Exception:
        return False

threat_entries = set()
blde_entries = set()
meta_cidrs = []
meta_exact = {}

def parse_spamhaus(fname, label):
    path = os.path.join(tmp_dir, fname)
    if not os.path.isfile(path):
        return
    with open(path, "r", encoding="utf-8", errors="ignore") as f:
        for line in f:
            line = line.strip()
            if not line or line.startswith(";"):
                continue
            parts = line.split(";")
            cidr = parts[0].strip()
            ref = parts[1].strip() if len(parts) > 1 else ""
            if ip_re.match(cidr) and is_public(cidr):
                threat_entries.add(cidr)
                reason = f"Kapat nätblock / känt botnät ({ref})" if ref else "Kapat nätblock / känt botnät"
                meta_cidrs.append({"cidr": cidr, "source": label, "reason": reason})

parse_spamhaus("spamhaus_drop.txt", "Spamhaus DROP")
parse_spamhaus("spamhaus_edrop.txt", "Spamhaus EDROP")

feodo_path = os.path.join(tmp_dir, "feodo.txt")
if os.path.isfile(feodo_path):
    with open(feodo_path, "r", encoding="utf-8", errors="ignore") as f:
        for line in f:
            line = line.split("#")[0].strip()
            if line and ip_re.match(line) and is_public(line):
                threat_entries.add(line)
                meta_exact[line] = {"source": "Abuse.ch Feodo Tracker", "reason": "Aktiv C2-styrserver för trojan/ransomware"}

blde_path = os.path.join(tmp_dir, "blocklist_de.txt")
if os.path.isfile(blde_path):
    with open(blde_path, "r", encoding="utf-8", errors="ignore") as f:
        for line in f:
            line = line.split("#")[0].strip()
            if line and ip_re.match(line) and is_public(line):
                blde_entries.add(line)

with open(os.path.join(tmp_dir, "threat_clean_v4.txt"), "w") as f:
    for x in sorted(threat_entries):
        f.write(x + "\n")

with open(os.path.join(tmp_dir, "blocklist_clean_v4.txt"), "w") as f:
    for x in sorted(blde_entries):
        f.write(x + "\n")

with open(out_json, "w", encoding="utf-8") as f:
    json.dump({"cidrs": meta_cidrs, "exact": meta_exact}, f)
PARSEPY
    chmod 644 /var/lib/netguard-ui/threat_sources.json

    if [[ -s "$TMP_DIR/threat_clean_v4.txt" ]]; then
        ipset create threat_intel_v4_tmp hash:net family inet maxelem 262144 -exist
        ipset flush threat_intel_v4_tmp
        awk '{print "add threat_intel_v4_tmp " $1}' "$TMP_DIR/threat_clean_v4.txt" | ipset restore -exist
        ipset swap threat_intel_v4_tmp threat_intel_v4
        ipset destroy threat_intel_v4_tmp
    fi

    if [[ -s "$TMP_DIR/blocklist_clean_v4.txt" ]]; then
        ipset create blocklist_de_v4_tmp hash:net family inet maxelem 262144 -exist
        ipset flush blocklist_de_v4_tmp
        awk '{print "add blocklist_de_v4_tmp " $1}' "$TMP_DIR/blocklist_clean_v4.txt" | ipset restore -exist
        ipset swap blocklist_de_v4_tmp blocklist_de_v4
        ipset destroy blocklist_de_v4_tmp
    fi

    mkdir -p /etc/iptables
    ipset save > /etc/iptables/ipset.rules

    cat << 'EOF' > /etc/systemd/system/ipset-restore.service
[Unit]
Description=Restore ipset rules before UFW and network
DefaultDependencies=no
Before=network-pre.target ufw.service
Wants=network-pre.target

[Service]
Type=oneshot
ExecStartPre=-/sbin/modprobe xt_set
ExecStartPre=-/sbin/modprobe xt_limit
ExecStart=/sbin/ipset restore -exist -f /etc/iptables/ipset.rules
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
EOF

    systemctl daemon-reload
    systemctl enable ipset-restore.service >/dev/null 2>&1

    update_ufw_v4() {
        local target_file="/etc/ufw/before.rules"
        local work_file="$TMP_DIR/before.rules.work"
        local out_file="$TMP_DIR/before.rules.out"

        cp "$target_file" "${target_file}.bak.$(date +%Y%m%d_%H%M%S)"
        ls -1t "${target_file}".bak.* 2>/dev/null | tail -n +4 | xargs -r rm -f

        awk '!/GEOBLOCK_RU|NETGUARD_RULES|geoblock_ru|geoblock_v4|threat_intel_v4|blocklist_de_v4|manual_block_v4|whitelist_v4/' "$target_file" > "$work_file"

        awk '
            { print }
            /-A ufw-before-input -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT/ && !done {
                print "# === NETGUARD_RULES_V4 START ==="
                print "-A ufw-before-input -m set --match-set whitelist_v4 src -j ACCEPT"
                print "-A ufw-before-output -m set --match-set whitelist_v4 dst -j ACCEPT"
                print "-A ufw-before-input -m set --match-set manual_block_v4 src -m limit --limit 10/min -j LOG --log-prefix \"[NETGUARD-MANUAL] \""
                print "-A ufw-before-input -m set --match-set manual_block_v4 src -j DROP"
                print "-A ufw-before-output -m set --match-set manual_block_v4 dst -j DROP"
                print "-A ufw-before-input -m set --match-set threat_intel_v4 src -m limit --limit 15/min -j LOG --log-prefix \"[NETGUARD-THREAT] \""
                print "-A ufw-before-input -m set --match-set threat_intel_v4 src -j DROP"
                print "-A ufw-before-output -m set --match-set threat_intel_v4 dst -m limit --limit 15/min -j LOG --log-prefix \"[NETGUARD-THREAT-OUT] \""
                print "-A ufw-before-output -m set --match-set threat_intel_v4 dst -j DROP"
                print "-A ufw-before-input -m set --match-set blocklist_de_v4 src -m limit --limit 15/min -j LOG --log-prefix \"[NETGUARD-BLOCKLIST] \""
                print "-A ufw-before-input -m set --match-set blocklist_de_v4 src -j DROP"
                print "-A ufw-before-input -m set --match-set geoblock_v4 src -m limit --limit 15/min -j LOG --log-prefix \"[NETGUARD-GEO] \""
                print "-A ufw-before-input -m set --match-set geoblock_v4 src -j DROP"
                print "-A ufw-before-output -m set --match-set geoblock_v4 dst -j DROP"
                print "# === NETGUARD_RULES_V4 END ==="
                done=1
            }
        ' "$work_file" > "$out_file"

        install -m 640 "$out_file" "$target_file"
    }

    update_ufw_v6() {
        local target_file="/etc/ufw/before6.rules"
        local work_file="$TMP_DIR/before6.rules.work"
        local out_file="$TMP_DIR/before6.rules.out"

        cp "$target_file" "${target_file}.bak.$(date +%Y%m%d_%H%M%S)"
        ls -1t "${target_file}".bak.* 2>/dev/null | tail -n +4 | xargs -r rm -f

        awk '!/GEOBLOCK_RU|NETGUARD_RULES|geoblock_ru|geoblock_v6/' "$target_file" > "$work_file"

        awk '
            { print }
            /-A ufw6-before-input -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT/ && !done {
                print "# === NETGUARD_RULES_V6 START ==="
                print "-A ufw6-before-input -m set --match-set geoblock_v6 src -m limit --limit 15/min -j LOG --log-prefix \"[NETGUARD-GEO6] \""
                print "-A ufw6-before-input -m set --match-set geoblock_v6 src -j DROP"
                print "-A ufw6-before-output -m set --match-set geoblock_v6 dst -j DROP"
                print "# === NETGUARD_RULES_V6 END ==="
                done=1
            }
        ' "$work_file" > "$out_file"

        install -m 640 "$out_file" "$target_file"
    }

    update_ufw_v4
    update_ufw_v6

    ufw --force enable
    ufw default deny incoming
    ufw default allow outgoing
    ufw logging low >/dev/null 2>&1 || true
    ufw reload

    ipset destroy geoblock_ru 2>/dev/null || true
    ipset destroy geoblock_ru_v6 2>/dev/null || true
    ipset save > /etc/iptables/ipset.rules

    V4_GEO=$(ipset list geoblock_v4 | grep -c '/' || true)
    V6_GEO=$(ipset list geoblock_v6 | grep -c '/' || true)
    V4_THREAT=$(ipset list threat_intel_v4 | grep -cE '^[0-9]' || true)
    V4_BLDE=$(ipset list blocklist_de_v4 | grep -cE '^[0-9]' || true)
    msg "      Klart! Geo (${GEO_LIST^^}): $V4_GEO IPv4 + $V6_GEO IPv6 | Threat Intel: $V4_THREAT | Blocklist.de (IN): $V4_BLDE" \
        "      Done! Geo (${GEO_LIST^^}): $V4_GEO IPv4 + $V6_GEO IPv6 | Threat Intel: $V4_THREAT | Blocklist.de (IN): $V4_BLDE"
    fi
else
    msg "      Hoppade över steg 4." "      Skipped step 4."
fi

# ------------------------------------------------------------------------------
# 5. NETGUARD WEB-UI v5.5.2 (SPRÅKFLAGGA + TILES + SJÄLVTEST + QUAD9-LÅS)
# ------------------------------------------------------------------------------
echo ""
echo "-----------------------------------------------------------------"
msg "[5/9] NETGUARD WEB-APP v5.5.2 (Flaggor, Tiles, Självtest & Quad9-lås)" \
    "[5/9] NETGUARD WEB UI v5.5.2 (Language Flags, Tiles, Self-Test & Quad9 Lock)"
echo "-----------------------------------------------------------------"
msg "Vad det är: Härdad lokal webbapp på http://127.0.0.1:8765 med språkväxlare (SV/EN), modulära Tiles (3/4/6 i rad), Självtest, Quad9-lås, offline-karta & auto-update." \
    "What it is: Hardened local web app at http://127.0.0.1:8765 with language switcher (SV/EN), modular Tiles (3/4/6 per row), Self-Test, Quad9 lock, offline map & auto-update."

if confirm "Vill du installera/uppdatera NetGuard Web-UI v5.5.2 och auto-uppdatering?" \
           "Install/update NetGuard Web UI v5.5.2 and automated updates?"; then
    apt-get update -qq
    apt-get install -y -qq python3 geoip-bin geoip-database whois dnsutils libnotify-bin
    apt-get install -y -qq geoip-database-extra >/dev/null 2>&1 || true

    mkdir -p /opt/netguard-ui /var/lib/netguard-ui /var/quarantine /var/log/ubuntu-security-suite /var/backups/ubuntu-security-suite

    if [[ ! -f /var/lib/netguard-ui/geoblock.json ]]; then
        echo '{"countries": ["ru"]}' > /var/lib/netguard-ui/geoblock.json
        chmod 644 /var/lib/netguard-ui/geoblock.json
    fi

    rm -f /var/quarantine/.clamav-quarantine-lock.* 2>/dev/null || true
    rm -f /var/lib/clamav/netguard_accepted.fp 2>/dev/null || true

    API_TOKEN=$(python3 -c "import secrets; print(secrets.token_hex(32))")

    cat << 'CLIEOF' > /usr/local/bin/ubuntu_security
#!/bin/bash
set -euo pipefail

if [[ $EUID -ne 0 ]]; then
    echo "Kör med sudo: sudo ubuntu_security update" >&2
    exit 1
fi

CMD="${1:-help}"
TMP_DIR=$(mktemp -d)
trap 'rm -rf "$TMP_DIR"' EXIT

case "$CMD" in
  update)
    echo "================================================================="
    echo " Uppdaterar alla säkerhetslistor (Ubuntu Security Suite)"
    echo "================================================================="

    echo "[1/5] Uppdaterar StevenBlack unified hosts..."
    if curl -fsSL --max-time 30 https://raw.githubusercontent.com/StevenBlack/hosts/master/hosts -o "$TMP_DIR/hosts.sb" && grep -q "^0\.0\.0\.0 " "$TMP_DIR/hosts.sb"; then
        mkdir -p /var/backups/ubuntu-security-suite
        cp /etc/hosts "/var/backups/ubuntu-security-suite/hosts.bak.$(date +%Y%m%d_%H%M%S)"
        ls -1t /var/backups/ubuntu-security-suite/hosts.bak.* 2>/dev/null | tail -n +4 | xargs -r rm -f
        sed '/# === STEVENBLACK START ===/,$d' /etc/hosts > "$TMP_DIR/hosts.local"
        {
            cat "$TMP_DIR/hosts.local"
            echo ""
            echo "# === STEVENBLACK START ==="
            echo "# Lägg till egna manuella poster OVANFÖR denna sektion."
            grep -E "^0\.0\.0\.0 " "$TMP_DIR/hosts.sb"
            echo "# === STEVENBLACK END ==="
        } > "$TMP_DIR/hosts.new"
        cat "$TMP_DIR/hosts.new" > /etc/hosts
        chmod 644 /etc/hosts
        echo "      Klart ($(grep -c "^0\.0\.0\.0 " /etc/hosts) domäner)."
    else
        echo "      Varning: Kunde inte hämta StevenBlack just nu."
    fi

    echo "[2/5] Uppdaterar Dynamisk Geoblockering (IPv4 & IPv6)..."
    mkdir -p /var/lib/netguard-ui
    [[ ! -f /var/lib/netguard-ui/geoblock.json ]] && echo '{"countries": ["ru"]}' > /var/lib/netguard-ui/geoblock.json
    GEO_LIST=$(python3 -c 'import json; d=json.load(open("/var/lib/netguard-ui/geoblock.json")); print(" ".join(c.lower() for c in d.get("countries", []) if len(c)==2 and c.lower()!="se"))' 2>/dev/null || echo "ru")
    : > "$TMP_DIR/geo_v4.zone"
    : > "$TMP_DIR/geo_v6.zone"
    for cc in $GEO_LIST; do
        curl -fsSL --max-time 25 "https://www.ipdeny.com/ipblocks/data/countries/${cc}.zone" >> "$TMP_DIR/geo_v4.zone" 2>/dev/null || true
        echo "" >> "$TMP_DIR/geo_v4.zone"
        curl -fsSL --max-time 25 "https://www.ipdeny.com/ipv6/ipaddresses/blocks/${cc}.zone" >> "$TMP_DIR/geo_v6.zone" 2>/dev/null || true
        echo "" >> "$TMP_DIR/geo_v6.zone"
    done
    ipset create geoblock_v4 hash:net family inet maxelem 262144 -exist
    ipset create geoblock_v4_tmp hash:net family inet maxelem 262144 -exist
    ipset flush geoblock_v4_tmp
    if grep -qE "^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+/" "$TMP_DIR/geo_v4.zone"; then
        awk '/^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+\// {print "add geoblock_v4_tmp " $1}' "$TMP_DIR/geo_v4.zone" | sort -u | ipset restore -exist
    fi
    ipset swap geoblock_v4_tmp geoblock_v4
    ipset destroy geoblock_v4_tmp

    ipset create geoblock_v6 hash:net family inet6 maxelem 262144 -exist
    ipset create geoblock_v6_tmp hash:net family inet6 maxelem 262144 -exist
    ipset flush geoblock_v6_tmp
    if grep -qE "^[0-9a-fA-F:]+/" "$TMP_DIR/geo_v6.zone"; then
        awk '/^[0-9a-fA-F:]+\// {print "add geoblock_v6_tmp " $1}' "$TMP_DIR/geo_v6.zone" | sort -u | ipset restore -exist
    fi
    ipset swap geoblock_v6_tmp geoblock_v6
    ipset destroy geoblock_v6_tmp
    echo "      Klart (Länder: ${GEO_LIST^^})."

    echo "[3/5] Uppdaterar Threat Intel IN+UT (Spamhaus, Abuse.ch) + källmetadata..."
    curl -fsSL --max-time 25 "https://www.spamhaus.org/drop/drop.txt" -o "$TMP_DIR/spamhaus_drop.txt" 2>/dev/null || : > "$TMP_DIR/spamhaus_drop.txt"
    curl -fsSL --max-time 25 "https://www.spamhaus.org/drop/edrop.txt" -o "$TMP_DIR/spamhaus_edrop.txt" 2>/dev/null || : > "$TMP_DIR/spamhaus_edrop.txt"
    curl -fsSL --max-time 25 "https://feodotracker.abuse.ch/downloads/ipblocklist_recommended.txt" -o "$TMP_DIR/feodo.txt" 2>/dev/null || : > "$TMP_DIR/feodo.txt"

    echo "[4/5] Uppdaterar Blocklist.de ENBART IN..."
    curl -fsSL --max-time 35 "https://lists.blocklist.de/lists/all.txt" -o "$TMP_DIR/blocklist_de.txt" 2>/dev/null || : > "$TMP_DIR/blocklist_de.txt"

    python3 - "$TMP_DIR" "/var/lib/netguard-ui/threat_sources.json" << 'UPDPY'
import sys, os, re, json, ipaddress

tmp_dir, out_json = sys.argv[1], sys.argv[2]
ip_re = re.compile(r"^([0-9]{1,3}\.){3}[0-9]{1,3}(\/[0-9]{1,2})?$")

def is_public(entry):
    try:
        net = ipaddress.ip_network(entry, strict=False)
        return not (net.is_private or net.is_loopback or net.is_multicast or net.is_reserved or net.is_link_local)
    except Exception:
        return False

threat_entries = set()
blde_entries = set()
meta_cidrs = []
meta_exact = {}

def parse_spamhaus(fname, label):
    path = os.path.join(tmp_dir, fname)
    if not os.path.isfile(path):
        return
    with open(path, "r", encoding="utf-8", errors="ignore") as f:
        for line in f:
            line = line.strip()
            if not line or line.startswith(";"):
                continue
            parts = line.split(";")
            cidr = parts[0].strip()
            ref = parts[1].strip() if len(parts) > 1 else ""
            if ip_re.match(cidr) and is_public(cidr):
                threat_entries.add(cidr)
                reason = f"Kapat nätblock / känt botnät ({ref})" if ref else "Kapat nätblock / känt botnät"
                meta_cidrs.append({"cidr": cidr, "source": label, "reason": reason})

parse_spamhaus("spamhaus_drop.txt", "Spamhaus DROP")
parse_spamhaus("spamhaus_edrop.txt", "Spamhaus EDROP")

feodo_path = os.path.join(tmp_dir, "feodo.txt")
if os.path.isfile(feodo_path):
    with open(feodo_path, "r", encoding="utf-8", errors="ignore") as f:
        for line in f:
            line = line.split("#")[0].strip()
            if line and ip_re.match(line) and is_public(line):
                threat_entries.add(line)
                meta_exact[line] = {"source": "Abuse.ch Feodo Tracker", "reason": "Aktiv C2-styrserver för trojan/ransomware"}

blde_path = os.path.join(tmp_dir, "blocklist_de.txt")
if os.path.isfile(blde_path):
    with open(blde_path, "r", encoding="utf-8", errors="ignore") as f:
        for line in f:
            line = line.split("#")[0].strip()
            if line and ip_re.match(line) and is_public(line):
                blde_entries.add(line)

with open(os.path.join(tmp_dir, "threat_clean_v4.txt"), "w") as f:
    for x in sorted(threat_entries):
        f.write(x + "\n")

with open(os.path.join(tmp_dir, "blocklist_clean_v4.txt"), "w") as f:
    for x in sorted(blde_entries):
        f.write(x + "\n")

if meta_cidrs or meta_exact:
    with open(out_json, "w", encoding="utf-8") as f:
        json.dump({"cidrs": meta_cidrs, "exact": meta_exact}, f)
UPDPY
    chmod 644 /var/lib/netguard-ui/threat_sources.json 2>/dev/null || true

    if [[ -s "$TMP_DIR/threat_clean_v4.txt" ]]; then
        ipset create threat_intel_v4 hash:net family inet maxelem 262144 -exist
        ipset create threat_intel_v4_tmp hash:net family inet maxelem 262144 -exist
        ipset flush threat_intel_v4_tmp
        awk '{print "add threat_intel_v4_tmp " $1}' "$TMP_DIR/threat_clean_v4.txt" | ipset restore -exist
        ipset swap threat_intel_v4_tmp threat_intel_v4
        ipset destroy threat_intel_v4_tmp
        echo "      Threat Intel (IN+UT): $(wc -l < "$TMP_DIR/threat_clean_v4.txt") hot-IP/nät."
    fi

    if [[ -s "$TMP_DIR/blocklist_clean_v4.txt" ]]; then
        ipset create blocklist_de_v4 hash:net family inet maxelem 262144 -exist
        ipset create blocklist_de_v4_tmp hash:net family inet maxelem 262144 -exist
        ipset flush blocklist_de_v4_tmp
        awk '{print "add blocklist_de_v4_tmp " $1}' "$TMP_DIR/blocklist_clean_v4.txt" | ipset restore -exist
        ipset swap blocklist_de_v4_tmp blocklist_de_v4
        ipset destroy blocklist_de_v4_tmp
        echo "      Blocklist.de (IN):    $(wc -l < "$TMP_DIR/blocklist_clean_v4.txt") IP:n."
    fi

    mkdir -p /etc/iptables
    ipset save > /etc/iptables/ipset.rules

    echo "[5/5] Uppdaterar ClamAV-signaturer (freshclam)..."
    if command -v freshclam >/dev/null 2>&1; then
        systemctl stop clamav-freshclam >/dev/null 2>&1 || true
        freshclam --quiet || true
        systemctl start clamav-freshclam >/dev/null 2>&1 || true
        echo "      Klart."
    else
        echo "      ClamAV inte installerat, hoppar över."
    fi

    echo "================================================================="
    echo " Alla säkerhetslistor är uppdaterade! ($(date '+%Y-%m-%d %H:%M:%S'))"
    echo "================================================================="
    ;;
  status)
    echo "StevenBlack domäner:      $(grep -c "^0\.0\.0\.0 " /etc/hosts 2>/dev/null || echo 0)"
    echo "Geoblock (IPv4):          $(ipset list geoblock_v4 2>/dev/null | grep -c '/' || echo 0)"
    echo "Geoblock (IPv6):          $(ipset list geoblock_v6 2>/dev/null | grep -c '/' || echo 0)"
    echo "Threat Intel (IN+UT):     $(ipset list threat_intel_v4 2>/dev/null | grep -cE '^[0-9]' || echo 0)"
    echo "Blocklist.de (ENBART IN): $(ipset list blocklist_de_v4 2>/dev/null | grep -cE '^[0-9]' || echo 0)"
    echo "UFW status:               $(ufw status | head -n 1)"
    echo "Auto-update timer:        $(systemctl is-active ubuntu-security-update.timer 2>/dev/null || echo inaktiv)"
    echo "ClamAV daglig timer:      $(systemctl is-active clamav-daily-scan.timer 2>/dev/null || echo inaktiv)"
    echo "ClamAV nedladdningsvakt:  $(systemctl is-active netguard-downloads.path 2>/dev/null || echo inaktiv)"
    echo "WireGuard VPN:            $(wg show interfaces 2>/dev/null | tr '\n' ' ' || echo ingen)"
    echo "NetGuard UI:              $(systemctl is-active netguard-ui 2>/dev/null || echo inaktiv)"
    ;;
  doctor)
    echo "================================================================="
    echo " NetGuard Doctor — Automatisk felsökning ($(date '+%Y-%m-%d %H:%M:%S'))"
    echo "================================================================="
    ISSUES=0

    echo "[1/3] Nätverk & IP-kontakt..."
    if ping -c 1 -W 2 9.9.9.9 >/dev/null 2>&1; then
        echo "  [OK]   Ping till 9.9.9.9 fungerar."
    else
        echo "  [FEL]  Ping till 9.9.9.9 misslyckades (nätverk, routing eller VPN-tunnel nere)."
        ISSUES=$((ISSUES+1))
    fi

    echo "[2/3] DNS, DoT & VPN/Tailscale-krockar..."
    EXTRA_CONF=$(find /etc/systemd/resolved.conf.d -maxdepth 1 -type f -name '*.conf' ! -name 'quad9.conf' 2>/dev/null || true)
    if [[ -n "$EXTRA_CONF" ]]; then
        echo "  [OBS]  Extra DNS-filer hittades i /etc/systemd/resolved.conf.d/:"
        echo "$EXTRA_CONF" | sed 's/^/         /'
        echo "         Tips: Ta bort gamla filer så de inte skriver över Quad9."
        ISSUES=$((ISSUES+1))
    else
        echo "  [OK]   Inga krockande filer i /etc/systemd/resolved.conf.d/."
    fi

    WG_IFS=$(wg show interfaces 2>/dev/null || true)
    if [[ -n "$WG_IFS" ]]; then
        if grep -q "^DNSOverTLS=yes" /etc/systemd/resolved.conf.d/quad9.conf 2>/dev/null; then
            echo "  [OBS]  WireGuard ($WG_IFS) är aktivt med DNSOverTLS=yes i quad9.conf."
            echo "         Tips: Vid DNS-problem med VPN, kör: sudo sed -i 's/^DNSOverTLS=yes/DNSOverTLS=opportunistic/' /etc/systemd/resolved.conf.d/quad9.conf && sudo systemctl restart systemd-resolved"
        fi
        if ip link show tailscale0 >/dev/null 2>&1; then
            for wgif in $WG_IFS; do
                WGDNS=$(resolvectl status "$wgif" 2>/dev/null | grep -oE '100\.64\.[0-9]+\.[0-9]+' | head -n 1 || true)
                if [[ -n "$WGDNS" ]]; then
                    echo "  [FEL]  VPN-gränssnittet '$wgif' använder DNS $WGDNS som krockar med Tailscale (100.64.0.0/10)!"
                    echo "         Åtgärd: sudo nmcli connection modify $wgif ipv4.dns 10.64.0.1 && sudo nmcli connection down $wgif && sudo nmcli connection up $wgif"
                    ISSUES=$((ISSUES+1))
                fi
            done
        fi
    fi

    if dig +short +time=2 +tries=1 @127.0.0.53 quad9.net 2>/dev/null | grep -qE '^[0-9]'; then
        echo "  [OK]   Lokal DNS-uppslagning (quad9.net via 127.0.0.53) fungerar."
    else
        echo "  [FEL]  Lokal DNS-uppslagning misslyckades. Kontrollera 'resolvectl status'."
        ISSUES=$((ISSUES+1))
    fi

    if getent hosts doubleclick.net 2>/dev/null | grep -q "^0\.0\.0\.0"; then
        echo "  [OK]   StevenBlack (/etc/hosts) blockerar doubleclick.net."
    else
        echo "  [OBS]  StevenBlack blockerade inte doubleclick.net."
        ISSUES=$((ISSUES+1))
    fi

    echo "[3/3] Tjänster & rättigheter..."
    for svc in netguard-ui.service systemd-resolved.service ubuntu-security-update.timer clamav-daily-scan.timer netguard-downloads.path; do
        st=$(systemctl is-active "$svc" 2>/dev/null || true)
        if [[ "$st" == "active" ]]; then
            echo "  [OK]   $svc: active"
        else
            echo "  [OBS]  $svc: ${st:-inaktiv}"
            ISSUES=$((ISSUES+1))
        fi
    done

    if visudo -cf /etc/sudoers.d/netguard >/dev/null 2>&1; then
        echo "  [OK]   /etc/sudoers.d/netguard har giltig syntax."
    else
        echo "  [FEL]  /etc/sudoers.d/netguard saknas eller har syntaxfel."
        ISSUES=$((ISSUES+1))
    fi

    echo "================================================================="
    if [[ $ISSUES -eq 0 ]]; then
        echo " Resultat: Allt ser friskt ut (0 problem hittade)."
    else
        echo " Resultat: $ISSUES avvikelse(r) hittade — se åtgärdsförslagen ovan."
    fi
    echo "================================================================="
    ;;
  readme)
    if [[ -f /opt/netguard-ui/README.md ]]; then
        cat /opt/netguard-ui/README.md
    else
        echo "Hittade ingen README i /opt/netguard-ui/README.md." >&2
        exit 1
    fi
    ;;
  *)
    echo "Användning: sudo ubuntu_security [doctor|update|status|readme]"
    echo "  doctor  - Automatisk felsökning av nätverk, DNS/VPN-krockar och tjänster"
    echo "  update  - Laddar ner nyaste StevenBlack, Geoblock, Threat Intel, Blocklist.de & ClamAV"
    echo "  status  - Visar snabb status för alla skydd"
    echo "  readme  - Visar inbyggd README (svenska + engelska)"
    ;;
esac
CLIEOF
    chmod 755 /usr/local/bin/ubuntu_security

    if ! id -u netguard >/dev/null 2>&1; then
        useradd --system --no-create-home --shell /usr/sbin/nologin netguard
    fi
    usermod -aG systemd-journal,adm netguard 2>/dev/null || true

    cat << EOF > /opt/netguard-ui/config.json
{
  "target_user": "$TARGET_USER",
  "target_uid": $TARGET_UID,
  "target_home": "$TARGET_HOME",
  "download_dir": "$DOWNLOAD_DIR",
  "api_token": "$API_TOKEN"
}
EOF
    chown root:netguard /opt/netguard-ui/config.json
    chmod 640 /opt/netguard-ui/config.json
    chown -R netguard:netguard /var/lib/netguard-ui

    cat << 'HELPEREOF' > /usr/local/sbin/netguard-helper
#!/bin/bash
set -euo pipefail

CONFIG_PATH="/opt/netguard-ui/config.json"
GEOBLOCK_PATH="/var/lib/netguard-ui/geoblock.json"

read_cfg() {
    python3 -c 'import json, sys; print(json.load(open(sys.argv[1], encoding="utf-8")).get(sys.argv[2], ""))' "$CONFIG_PATH" "$1" 2>/dev/null || true
}

valid_ip4_or_cidr() {
    [[ "$1" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}(/[0-9]{1,2})?$ ]]
}

valid_ip_any() {
    python3 -c 'import ipaddress, sys; ipaddress.ip_address(sys.argv[1])' "$1" 2>/dev/null
}

ACTION="${1:-}"
case "$ACTION" in
  save-ipset)
    mkdir -p /etc/iptables
    /usr/sbin/ipset save > /etc/iptables/ipset.rules
    ;;
  ipset-list)
    SET="${2:-}"
    case "$SET" in
      geoblock_v4|geoblock_v6|threat_intel_v4|blocklist_de_v4|manual_block_v4|whitelist_v4)
        /usr/sbin/ipset list "$SET"
        ;;
      *)
        echo "Invalid ipset name" >&2
        exit 1
        ;;
    esac
    ;;
  ipset-test)
    SET="${2:-}"
    IP="${3:-}"
    case "$SET" in
      geoblock_v4|geoblock_v6|threat_intel_v4|blocklist_de_v4|manual_block_v4|whitelist_v4) ;;
      *) exit 1 ;;
    esac
    valid_ip_any "$IP" || exit 1
    /usr/sbin/ipset test "$SET" "$IP" >/dev/null 2>&1
    ;;
  ip-manage)
    OP="${2:-}"
    SET="${3:-}"
    IP="${4:-}"
    case "$OP" in
      add|del) ;;
      *) echo "Invalid op" >&2; exit 1 ;;
    esac
    case "$SET" in
      manual_block_v4|whitelist_v4) ;;
      *) echo "Invalid set" >&2; exit 1 ;;
    esac
    valid_ip4_or_cidr "$IP" || { echo "Invalid IPv4/CIDR" >&2; exit 1; }
    /usr/sbin/ipset "$OP" "$SET" "$IP" -exist
    mkdir -p /etc/iptables
    /usr/sbin/ipset save > /etc/iptables/ipset.rules
    ;;
  geoblock-rebuild)
    TMP_GEO=$(mktemp -d)
    trap 'rm -rf "$TMP_GEO"' EXIT
    GEO_LIST=$(python3 -c 'import json; d=json.load(open("/var/lib/netguard-ui/geoblock.json")); print(" ".join(c.lower() for c in d.get("countries", []) if isinstance(c, str) and len(c)==2 and c.isalpha() and c.lower()!="se"))' 2>/dev/null || echo "")
    : > "$TMP_GEO/v4.zone"
    : > "$TMP_GEO/v6.zone"
    for cc in $GEO_LIST; do
      curl -fsSL --max-time 20 "https://www.ipdeny.com/ipblocks/data/countries/${cc}.zone" >> "$TMP_GEO/v4.zone" 2>/dev/null || true
      echo "" >> "$TMP_GEO/v4.zone"
      curl -fsSL --max-time 20 "https://www.ipdeny.com/ipv6/ipaddresses/blocks/${cc}.zone" >> "$TMP_GEO/v6.zone" 2>/dev/null || true
      echo "" >> "$TMP_GEO/v6.zone"
    done

    /usr/sbin/ipset create geoblock_v4 hash:net family inet maxelem 262144 -exist
    /usr/sbin/ipset create geoblock_v4_tmp hash:net family inet maxelem 262144 -exist
    /usr/sbin/ipset flush geoblock_v4_tmp
    V4_CNT=0
    if grep -qE "^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+/[0-9]+$" "$TMP_GEO/v4.zone"; then
      awk '/^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+\/[0-9]+$/ {print "add geoblock_v4_tmp " $1}' "$TMP_GEO/v4.zone" | sort -u > "$TMP_GEO/v4.restore"
      V4_CNT=$(wc -l < "$TMP_GEO/v4.restore")
      /usr/sbin/ipset restore -exist < "$TMP_GEO/v4.restore"
    fi
    /usr/sbin/ipset swap geoblock_v4_tmp geoblock_v4
    /usr/sbin/ipset destroy geoblock_v4_tmp

    /usr/sbin/ipset create geoblock_v6 hash:net family inet6 maxelem 262144 -exist
    /usr/sbin/ipset create geoblock_v6_tmp hash:net family inet6 maxelem 262144 -exist
    /usr/sbin/ipset flush geoblock_v6_tmp
    V6_CNT=0
    if grep -qE "^[0-9a-fA-F:]+/[0-9]+$" "$TMP_GEO/v6.zone"; then
      awk '/^[0-9a-fA-F:]+\/[0-9]+$/ {print "add geoblock_v6_tmp " $1}' "$TMP_GEO/v6.zone" | sort -u > "$TMP_GEO/v6.restore"
      V6_CNT=$(wc -l < "$TMP_GEO/v6.restore")
      /usr/sbin/ipset restore -exist < "$TMP_GEO/v6.restore"
    fi
    /usr/sbin/ipset swap geoblock_v6_tmp geoblock_v6
    /usr/sbin/ipset destroy geoblock_v6_tmp

    mkdir -p /etc/iptables
    /usr/sbin/ipset save > /etc/iptables/ipset.rules
    echo "${V4_CNT} ${V6_CNT}"
    ;;
  quad9-lock)
    MODE="${2:-on}"
    case "$MODE" in
      on) VAL="yes" ;;
      off) VAL="no" ;;
      *) echo "Invalid mode" >&2; exit 1 ;;
    esac
    ACTIVE_LINE=$(/usr/bin/nmcli -t -f NAME,TYPE,DEVICE connection show --active 2>/dev/null | grep -E ':(802-3-ethernet|802-11-wireless):' | head -n 1 || true)
    [[ -n "$ACTIVE_LINE" ]] || { echo "No active Wi-Fi/Ethernet profile" >&2; exit 1; }
    NM_NAME=$(echo "$ACTIVE_LINE" | cut -d: -f1)
    NM_DEV=$(echo "$ACTIVE_LINE" | cut -d: -f3)
    /usr/bin/nmcli connection modify "$NM_NAME" ipv4.ignore-auto-dns "$VAL" ipv6.ignore-auto-dns "$VAL"
    /usr/bin/nmcli device reapply "$NM_DEV" >/dev/null 2>&1 || /usr/bin/nmcli connection up "$NM_NAME" >/dev/null 2>&1
    /usr/bin/resolvectl flush-caches >/dev/null 2>&1 || true
    echo "$NM_NAME"
    ;;
  browser-doh)
    MODE="${2:-on}"
    if [[ "$MODE" == "on" ]]; then
      mkdir -p /etc/firefox/policies /etc/opt/chrome/policies/managed /etc/chromium/policies/managed /etc/brave/policies/managed
      python3 - << 'FFON'
import json, os
p = "/etc/firefox/policies/policies.json"
data = {}
if os.path.exists(p):
    try:
        with open(p, "r", encoding="utf-8") as f:
            data = json.load(f)
    except Exception:
        data = {}
if not isinstance(data, dict):
    data = {}
pol = data.get("policies")
if not isinstance(pol, dict):
    pol = {}
pol["DNSOverHTTPS"] = {"Enabled": False, "Locked": True}
data["policies"] = pol
with open(p, "w", encoding="utf-8") as f:
    json.dump(data, f, indent=2)
FFON
      chmod 644 /etc/firefox/policies/policies.json
      echo '{"DnsOverHttpsMode": "off"}' | tee /etc/opt/chrome/policies/managed/netguard_dns.json /etc/chromium/policies/managed/netguard_dns.json /etc/brave/policies/managed/netguard_dns.json >/dev/null
      chmod 644 /etc/opt/chrome/policies/managed/netguard_dns.json /etc/chromium/policies/managed/netguard_dns.json /etc/brave/policies/managed/netguard_dns.json
      python3 - << 'HOSTON'
with open("/etc/hosts", "r", encoding="utf-8", errors="ignore") as f:
    content = f.read()
if "use-application-dns.net" not in content:
    with open("/etc/hosts", "w", encoding="utf-8") as f:
        f.write("0.0.0.0 use-application-dns.net\n" + content)
HOSTON
    else
      python3 - << 'FFOFF'
import json, os
p = "/etc/firefox/policies/policies.json"
if os.path.exists(p):
    try:
        with open(p, "r", encoding="utf-8") as f:
            data = json.load(f)
        if isinstance(data, dict) and isinstance(data.get("policies"), dict):
            data["policies"].pop("DNSOverHTTPS", None)
            if not data["policies"]:
                os.remove(p)
            else:
                with open(p, "w", encoding="utf-8") as f:
                    json.dump(data, f, indent=2)
    except Exception:
        pass
FFOFF
      rm -f /etc/opt/chrome/policies/managed/netguard_dns.json /etc/chromium/policies/managed/netguard_dns.json /etc/brave/policies/managed/netguard_dns.json
      python3 - << 'HOSTOFF'
with open("/etc/hosts", "r", encoding="utf-8", errors="ignore") as f:
    lines = f.readlines()
new_lines = [l for l in lines if "use-application-dns.net" not in l]
if len(new_lines) != len(lines):
    with open("/etc/hosts", "w", encoding="utf-8") as f:
        f.writelines(new_lines)
HOSTOFF
    fi
    ;;
  dns-fallback)
    MODE="${2:-off}"
    mkdir -p /etc/systemd/resolved.conf.d
    if [[ "$MODE" == "on" ]]; then
      cat << 'Q9ON' > /etc/systemd/resolved.conf.d/quad9.conf
[Resolve]
DNS=9.9.9.9#dns.quad9.net 149.112.112.112#dns.quad9.net 2620:fe::fe#dns.quad9.net 2620:fe::9#dns.quad9.net
FallbackDNS=9.9.9.10 149.112.112.10
DNSOverTLS=opportunistic
DNSSEC=no
Q9ON
    else
      cat << 'Q9OFF' > /etc/systemd/resolved.conf.d/quad9.conf
[Resolve]
DNS=9.9.9.9#dns.quad9.net 149.112.112.112#dns.quad9.net 2620:fe::fe#dns.quad9.net 2620:fe::9#dns.quad9.net
DNSOverTLS=opportunistic
DNSSEC=no
Q9OFF
    fi
    systemctl restart systemd-resolved
    ;;
  quarantine-list)
    python3 - << 'QLPY'
import os, json, hashlib
from datetime import datetime
qdir = "/var/quarantine"
items = []
if os.path.isdir(qdir):
    for fname in sorted(f for f in os.listdir(qdir) if not f.startswith(".")):
        fpath = os.path.join(qdir, fname)
        if not os.path.isfile(fpath) or os.path.islink(fpath):
            continue
        try:
            st = os.stat(fpath)
            h = hashlib.sha256()
            with open(fpath, "rb") as fp:
                for ch in iter(lambda: fp.read(65536), b""):
                    h.update(ch)
            items.append({
                "name": fname,
                "size": st.st_size,
                "mtime": datetime.fromtimestamp(st.st_mtime).strftime("%Y-%m-%d %H:%M:%S"),
                "sha256": h.hexdigest()
            })
        except Exception:
            pass
print(json.dumps(items))
QLPY
    ;;
  quarantine-delete)
    FNAME=$(basename -- "${2:-}")
    FPATH="/var/quarantine/$FNAME"
    [[ -n "$FNAME" && "$FNAME" != .* && "$FNAME" == "${2:-}" && -f "$FPATH" && ! -L "$FPATH" ]] || exit 1
    rm -f -- "$FPATH"
    ;;
  quarantine-restore)
    FNAME=$(basename -- "${2:-}")
    SIG_NAME="${3:-}"
    FPATH="/var/quarantine/$FNAME"
    [[ -n "$FNAME" && "$FNAME" != .* && "$FNAME" == "${2:-}" && -f "$FPATH" && ! -L "$FPATH" ]] || exit 1
    DEST_DIR=$(read_cfg download_dir)
    TARGET_UID=$(read_cfg target_uid)
    TARGET_HOME=$(read_cfg target_home)
    [[ -n "$DEST_DIR" && -n "$TARGET_HOME" && "$DEST_DIR" == "${TARGET_HOME}"/* && "$TARGET_UID" =~ ^[0-9]+$ && "$TARGET_UID" -gt 0 ]] || exit 1
    if [[ -n "$SIG_NAME" ]]; then
      [[ "$SIG_NAME" =~ ^[A-Za-z0-9._:/-]+$ ]] || exit 1
      FILE_HASH=$(sha256sum -- "$FPATH" | awk '{print $1}')
      FILE_SIZE=$(stat -c '%s' -- "$FPATH")
      mkdir -p /var/lib/clamav
      echo "${FILE_HASH}:${FILE_SIZE}:${SIG_NAME}" >> /var/lib/clamav/netguard_accepted.sfp
    fi
    mkdir -p "$DEST_DIR"
    mv -- "$FPATH" "$DEST_DIR/$FNAME"
    chown "${TARGET_UID}:${TARGET_UID}" -- "$DEST_DIR/$FNAME"
    ;;
  notify)
    URG="${2:-normal}"
    TITLE="${3:-NetGuard}"
    BODY="${4:-}"
    case "$URG" in
      low|normal|critical) ;;
      *) URG="normal" ;;
    esac
    T_USER=$(read_cfg target_user)
    T_UID=$(read_cfg target_uid)
    DBUS="/run/user/${T_UID}/bus"
    [[ -n "$T_USER" && "$T_UID" =~ ^[0-9]+$ && "$T_UID" -gt 0 && -S "$DBUS" ]] || exit 0
    sudo -u "$T_USER" env DBUS_SESSION_BUS_ADDRESS="unix:path=$DBUS" \
      notify-send -u "$URG" -i security-high "$TITLE" "$BODY" 2>/dev/null || true
    ;;
  *)
    echo "Unknown action" >&2
    exit 1
    ;;
esac
HELPEREOF
    chmod 750 /usr/local/sbin/netguard-helper
    chown root:root /usr/local/sbin/netguard-helper

    cat << 'SUDOEOF' > /etc/sudoers.d/netguard
netguard ALL=(root) NOPASSWD: /usr/sbin/ufw status, /usr/bin/ss -tupn state established, /usr/bin/ss -tulpn, /usr/local/bin/ubuntu_security update, /usr/local/sbin/netguard-helper
SUDOEOF
    chmod 440 /etc/sudoers.d/netguard
    visudo -cf /etc/sudoers.d/netguard >/dev/null

    cat << 'PYEOF' > /opt/netguard-ui/app.py
#!/usr/bin/env python3
import http.server
import socketserver
import json
import subprocess
import re
import os
import glob
import hashlib
import hmac
import secrets
import shutil
import threading
import time
import tempfile
import ipaddress
from datetime import datetime
from collections import Counter, defaultdict, deque
from urllib.parse import urlparse, parse_qs

HOST = "127.0.0.1"
PORT = 8765
ALLOWED_HOST = f"{HOST}:{PORT}"
ALLOWED_ORIGIN = f"http://{HOST}:{PORT}"
CONFIG_PATH = "/opt/netguard-ui/config.json"
STATE_DIR = "/var/lib/netguard-ui"
THREAT_SOURCES_PATH = os.path.join(STATE_DIR, "threat_sources.json")
GEOBLOCK_PATH = os.path.join(STATE_DIR, "geoblock.json")
LAYOUT_PATH = os.path.join(STATE_DIR, "layout.json")
LANG_PATH = os.path.join(STATE_DIR, "lang.json")
LAST_DOWNLOAD_SCAN_PATH = os.path.join(STATE_DIR, "last_download_scan.json")
QUARANTINE_DIR = "/var/quarantine"
CLAMAV_SFP_FILE = "/var/lib/clamav/netguard_accepted.sfp"

IP_REGEX = re.compile(r"^([0-9]{1,3}\.){3}[0-9]{1,3}(\/[0-9]{1,2})?$")
IP_INFO_CACHE = {}
THREAT_META_CACHE = {"mtime": 0, "cidrs": [], "exact": {}}

TRAFFIC_HISTORY = deque(maxlen=60)
TRAFFIC_TOTALS = {"rx_bytes": 0, "tx_bytes": 0, "rx_kbps": 0.0, "tx_kbps": 0.0, "ifaces": []}
TRAFFIC_LOCK = threading.Lock()

UPDATE_STATE = {"running": False, "last_msg": "", "last_time": ""}
UPDATE_LOCK = threading.Lock()
GEO_STATE = {"running": False, "last_msg": ""}
GEO_LOCK = threading.Lock()

STATUS_CACHE = {"ts": 0.0, "lang": "", "data": None}
STATUS_CACHE_TTL = 20.0
STATUS_CACHE_LOCK = threading.Lock()

def invalidate_status_cache():
    with STATUS_CACHE_LOCK:
        STATUS_CACHE["ts"] = 0.0
        STATUS_CACHE["data"] = None

# Tillgängliga länder för Geoblock-rullistan (SE är medvetet uteslutet för att förhindra självlåsning)
GEOBLOCK_CATALOG = [
    {"code": "ru", "name": "Ryssland", "warn": False},
    {"code": "by", "name": "Belarus", "warn": False},
    {"code": "cn", "name": "Kina", "warn": False},
    {"code": "kp", "name": "Nordkorea", "warn": False},
    {"code": "ir", "name": "Iran", "warn": False},
    {"code": "sy", "name": "Syrien", "warn": False},
    {"code": "vn", "name": "Vietnam", "warn": False},
    {"code": "in", "name": "Indien", "warn": False},
    {"code": "pk", "name": "Pakistan", "warn": False},
    {"code": "br", "name": "Brasilien", "warn": False},
    {"code": "tr", "name": "Turkiet", "warn": False},
    {"code": "ua", "name": "Ukraina", "warn": False},
    {"code": "kz", "name": "Kazakstan", "warn": False},
    {"code": "ro", "name": "Rumänien", "warn": False},
    {"code": "bg", "name": "Bulgarien", "warn": False},
    {"code": "ng", "name": "Nigeria", "warn": False},
    {"code": "id", "name": "Indonesien", "warn": False},
    {"code": "hk", "name": "Hongkong", "warn": False},
    {"code": "sg", "name": "Singapore", "warn": True},
    {"code": "us", "name": "USA (Varning: många moln/CDN)", "warn": True},
    {"code": "de", "name": "Tyskland (Varning: många EU-servrar)", "warn": True},
    {"code": "nl", "name": "Nederländerna (Varning: många EU-servrar)", "warn": True},
    {"code": "gb", "name": "Storbritannien (Varning: många CDN)", "warn": True},
    {"code": "fr", "name": "Frankrike (Varning: många EU-servrar)", "warn": True},
]
VALID_GEO_CODES = {c["code"]: c for c in GEOBLOCK_CATALOG}

DEFAULT_COLS = 3
VALID_COLS = (3, 4, 6)

DEFAULT_LAYOUT = [
    {"id": "stats",      "title": "Nyckeltal (Live Tiles)",      "span": 1, "visible": True},
    {"id": "map",        "title": "Trafikkarta (Offline)",       "span": 1, "visible": True},
    {"id": "traffic",    "title": "Dataanvändning i realtid",    "span": 1, "visible": True},
    {"id": "geoblock",   "title": "Geoblockering (Rullista)",    "span": 1, "visible": True},
    {"id": "components", "title": "Aktiva skydd & uppdatering",  "span": 1, "visible": True},
    {"id": "advisor",    "title": "Threat Advisor",              "span": 1, "visible": True},
    {"id": "ipcontrol",  "title": "Snabblockera / Vitlista IP",  "span": 1, "visible": True},
    {"id": "conns",      "title": "Aktiva anslutningar",         "span": 1, "visible": True},
    {"id": "clamav",     "title": "ClamAV (Lättviktigt läge)",   "span": 1, "visible": True},
    {"id": "events",     "title": "Blockerade paket",            "span": 1, "visible": True},
    {"id": "top_ip",     "title": "Topp blockerade IP-adresser", "span": 1, "visible": True},
    {"id": "quarantine", "title": "ClamAV Karantän",             "span": 1, "visible": True},
    {"id": "top_port",   "title": "Mest attackerade portar",     "span": 1, "visible": True},
    {"id": "selftest",   "title": "Självtest & Quad9-lås",       "span": 1, "visible": True}
]
VALID_TILE_IDS = {t["id"] for t in DEFAULT_LAYOUT}

COUNTRY_COORDS = {
    "SE": (62.0, 15.0), "NO": (61.5, 9.0), "FI": (62.5, 25.5), "DK": (56.0, 10.0), "IS": (64.9, -19.0),
    "DE": (51.2, 10.4), "NL": (52.1, 5.3), "GB": (54.0, -2.0), "IE": (53.4, -8.2), "FR": (46.6, 2.2),
    "CH": (46.8, 8.2), "AT": (47.5, 14.5), "BE": (50.5, 4.5), "LU": (49.8, 6.1), "ES": (40.4, -3.7),
    "PT": (39.4, -8.2), "IT": (42.5, 12.6), "PL": (52.0, 19.1), "CZ": (49.8, 15.5), "SK": (48.7, 19.7),
    "HU": (47.2, 19.5), "RO": (45.9, 25.0), "BG": (42.7, 25.5), "GR": (39.1, 21.8), "HR": (45.1, 15.2),
    "SI": (46.1, 15.0), "RS": (44.0, 21.0), "EE": (58.6, 25.0), "LV": (56.9, 24.6), "LT": (55.2, 23.9),
    "UA": (48.4, 31.2), "BY": (53.7, 27.9), "MD": (47.4, 28.4), "RU": (56.0, 38.0), "TR": (39.0, 35.2),
    "US": (39.8, -98.6), "CA": (56.1, -106.3), "MX": (23.6, -102.5), "BR": (-14.2, -51.9), "AR": (-38.4, -63.6),
    "CL": (-35.7, -71.5), "CO": (4.6, -74.3), "PE": (-9.2, -75.0), "VE": (6.4, -66.6), "PA": (8.5, -80.8),
    "CN": (35.9, 104.2), "JP": (36.2, 138.3), "KR": (35.9, 127.8), "TW": (23.7, 121.0), "HK": (22.3, 114.2),
    "SG": (1.35, 103.8), "IN": (20.6, 78.9), "VN": (14.1, 108.3), "TH": (15.9, 100.9), "ID": (-0.8, 113.9),
    "MY": (4.2, 101.9), "PH": (12.9, 121.8), "PK": (30.4, 69.3), "BD": (23.7, 90.4), "KZ": (48.0, 66.9),
    "IL": (31.0, 34.9), "AE": (23.4, 53.8), "SA": (23.9, 45.1), "IR": (32.4, 53.7), "EG": (26.8, 30.8),
    "ZA": (-30.6, 22.9), "NG": (9.1, 8.7), "KE": (-0.0, 37.9), "MA": (31.8, -7.1), "DZ": (28.0, 1.7),
    "AU": (-25.3, 133.8), "NZ": (-40.9, 174.9), "SC": (-4.7, 55.5), "MU": (-20.3, 57.5), "CY": (35.1, 33.4),
    "MT": (35.9, 14.4), "AL": (41.2, 20.2), "BA": (43.9, 17.7), "MK": (41.6, 21.7), "GE": (42.3, 43.4),
    "AM": (40.1, 45.0), "AZ": (40.1, 47.6), "UZ": (41.4, 64.6), "EU": (50.1, 9.2), "KP": (40.3, 127.5), "SY": (34.8, 39.0)
}

PORT_DESCRIPTIONS = {
    "20": "FTP Data (Filöverföring)",
    "21": "FTP (Okrypterad filöverföring)",
    "22": "SSH (Krypterad fjärrinloggning)",
    "23": "Telnet (Osäker fjärrinloggning)",
    "25": "SMTP (E-postserver)",
    "53": "DNS (Namnuppslagning)",
    "67": "DHCP (Nätverkstilldelning)",
    "68": "DHCP-klient",
    "80": "HTTP (Okrypterad webbsida)",
    "123": "NTP (Automatisk tidssynk)",
    "143": "IMAP (E-post)",
    "443": "HTTPS (Krypterad webb/API)",
    "445": "SMB (Windows fildelning)",
    "465": "SMTPS (Säker e-post)",
    "587": "SMTP Submission (E-post)",
    "853": "DNS-over-TLS (Krypterad DNS / Quad9)",
    "993": "IMAPS (Säker e-post)",
    "1194": "OpenVPN",
    "1900": "UPnP (Lokala nätverksenheter)",
    "3306": "MySQL-databas",
    "3389": "RDP (Fjärrskrivbord)",
    "5353": "mDNS (Lokalt nätverkssök)",
    "5432": "PostgreSQL-databas",
    "5900": "VNC (Skärmdelning)",
    "8080": "HTTP-Alt (Webbserver/Proxy)",
    "8384": "Syncthing Web-UI (Lokal)",
    "8443": "HTTPS-Alt (Säker webbtjänst)",
    "8765": "NetGuard UI (Lokal)",
    "21027": "Syncthing (Lokal nätverksupptäckt)",
    "22000": "Syncthing (Filsynkronisering)",
    "51820": "WireGuard VPN"
}

def describe_port(port_str):
    p = str(port_str).strip()
    if p in PORT_DESCRIPTIONS:
        return PORT_DESCRIPTIONS[p]
    try:
        pn = int(p)
        if 27000 <= pn <= 27050:
            return "Steam / Speltrafik"
        if 49152 <= pn <= 65535:
            return "Tillfällig klientport"
    except Exception:
        pass
    return "Anpassad / Okänd tjänst"

def code_to_flag(code):
    if not code or len(code) != 2 or not code.isalpha():
        return "🌐"
    code = code.upper()
    return chr(0x1F1E6 + ord(code[0]) - ord('A')) + chr(0x1F1E6 + ord(code[1]) - ord('A'))

def fmt_mtime(path):
    try:
        if os.path.exists(path):
            return datetime.fromtimestamp(os.path.getmtime(path)).strftime("%Y-%m-%d %H:%M")
    except Exception:
        pass
    return "Ej konfigurerad"

def load_config():
    try:
        with open(CONFIG_PATH, "r", encoding="utf-8") as f:
            cfg = json.load(f)
    except Exception:
        cfg = {"target_user": "root", "target_uid": 0, "download_dir": "/tmp"}
    if not cfg.get("api_token"):
        cfg["api_token"] = secrets.token_hex(32)
    return cfg

CONFIG = load_config()
API_TOKEN = CONFIG["api_token"]

def run_cmd(cmd, timeout=5):
    try:
        res = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout)
        return res.stdout.strip()
    except Exception:
        return ""

def load_geoblock_countries():
    try:
        if os.path.exists(GEOBLOCK_PATH):
            with open(GEOBLOCK_PATH, "r", encoding="utf-8") as f:
                data = json.load(f)
            cs = [c.lower() for c in data.get("countries", []) if c.lower() in VALID_GEO_CODES]
            return sorted(set(cs))
    except Exception:
        pass
    return ["ru"]

def save_geoblock_countries(countries):
    os.makedirs(STATE_DIR, exist_ok=True)
    clean = sorted({c.lower() for c in countries if c.lower() in VALID_GEO_CODES})
    with open(GEOBLOCK_PATH, "w", encoding="utf-8") as f:
        json.dump({"countries": clean}, f)
    return clean

def rebuild_geoblock_worker(countries):
    with GEO_LOCK:
        GEO_STATE["running"] = True
        GEO_STATE["last_msg"] = f"Uppdaterar geoblockering ({', '.join(c.upper() for c in countries) or 'Inga länder'})..."
    try:
        res = subprocess.run(
            ["sudo", "-n", "/usr/local/sbin/netguard-helper", "geoblock-rebuild"],
            capture_output=True, text=True, check=True, timeout=180
        )
        parts = res.stdout.strip().split()
        v4_cnt = parts[0] if len(parts) >= 1 else "0"
        v6_cnt = parts[1] if len(parts) >= 2 else "0"
        msg = f"Klart! {v4_cnt} IPv4- och {v6_cnt} IPv6-nät aktiva."
    except Exception as e:
        msg = f"Fel vid geoblock-uppdatering: {e}"
    with GEO_LOCK:
        GEO_STATE["running"] = False
        GEO_STATE["last_msg"] = msg
    invalidate_status_cache()

def _normalize_tiles(raw_tiles):
    by_id = {t["id"]: dict(t) for t in DEFAULT_LAYOUT}
    clean = []
    seen = set()
    if isinstance(raw_tiles, list):
        for item in raw_tiles:
            if not isinstance(item, dict):
                continue
            tid = item.get("id")
            if tid in by_id and tid not in seen:
                span = max(1, min(6, int(item.get("span", by_id[tid]["span"]))))
                vis = bool(item.get("visible", True))
                clean.append({"id": tid, "title": by_id[tid]["title"], "span": span, "visible": vis})
                seen.add(tid)
    for t in DEFAULT_LAYOUT:
        if t["id"] not in seen:
            clean.append(dict(t))
    return clean

def load_layout():
    try:
        if os.path.exists(LAYOUT_PATH):
            with open(LAYOUT_PATH, "r", encoding="utf-8") as f:
                saved = json.load(f)
            if isinstance(saved, dict):
                cols = int(saved.get("cols", DEFAULT_COLS))
                if cols not in VALID_COLS:
                    cols = DEFAULT_COLS
                return {"cols": cols, "tiles": _normalize_tiles(saved.get("tiles", []))}
            if isinstance(saved, list):
                return {"cols": DEFAULT_COLS, "tiles": _normalize_tiles(saved)}
    except Exception:
        pass
    return {"cols": DEFAULT_COLS, "tiles": [dict(t) for t in DEFAULT_LAYOUT]}

def save_layout(cols, tiles):
    os.makedirs(STATE_DIR, exist_ok=True)
    try:
        c = int(cols)
    except Exception:
        c = DEFAULT_COLS
    if c not in VALID_COLS:
        c = DEFAULT_COLS
    data = {"cols": c, "tiles": _normalize_tiles(tiles)}
    with open(LAYOUT_PATH, "w", encoding="utf-8") as f:
        json.dump(data, f, indent=2)
    return data

def load_threat_metadata():
    try:
        if not os.path.exists(THREAT_SOURCES_PATH):
            return THREAT_META_CACHE
        mtime = os.path.getmtime(THREAT_SOURCES_PATH)
        if mtime != THREAT_META_CACHE["mtime"]:
            with open(THREAT_SOURCES_PATH, "r", encoding="utf-8") as f:
                raw = json.load(f)
            parsed_cidrs = []
            for item in raw.get("cidrs", []):
                try:
                    parsed_cidrs.append((ipaddress.ip_network(item["cidr"], strict=False), item["source"], item["reason"]))
                except Exception:
                    pass
            THREAT_META_CACHE["cidrs"] = parsed_cidrs
            THREAT_META_CACHE["exact"] = raw.get("exact", {})
            THREAT_META_CACHE["mtime"] = mtime
    except Exception:
        pass
    return THREAT_META_CACHE

def lookup_threat_origin(ip):
    clean_ip = ip.split("/")[0].strip()
    meta = load_threat_metadata()
    if clean_ip in meta["exact"]:
        e = meta["exact"][clean_ip]
        return e.get("source", "Threat Intel"), e.get("reason", "Rapporterad hot-IP")
    try:
        ip_obj = ipaddress.ip_address(clean_ip)
        if ip_obj.version == 4:
            for net, src, reason in meta["cidrs"]:
                if ip_obj in net:
                    return src, f"{reason} (nät {net})"
    except Exception:
        pass
    return None, None

def classify_ip_reason(ip, category=None, geo=None):
    en = (load_lang() == "en")
    if geo is None:
        geo = enrich_ip(ip)
    if geo["is_private"]:
        return "ok", ("Good (Local)" if en else "Bra (Lokal)"), ("Internal address on your local home network (LAN/localhost)." if en else "Intern adress i ditt eget hemmanätverk (LAN/localhost).")

    sets_hit = check_ip_in_sets(ip)
    src_name, src_reason = lookup_threat_origin(ip)

    if any("Vitlistad" in h for h in sets_hit):
        return "ok", ("Good (Whitelisted)" if en else "Bra (Vitlistad)"), ("Explicitly approved by you in whitelist_v4." if en else "Uttryckligen godkänd av dig i whitelist_v4.")
    if any("Manuellt blockerad" in h for h in sets_hit):
        return "danger", ("Bad (Manual block)" if en else "Dålig (Manuell block)"), ("Manually blocked by you in manual_block_v4." if en else "Manuellt blockerad av dig i manual_block_v4.")
    if src_name or any("hot-IP" in h for h in sets_hit) or category in ("THREAT INTEL", "THREAT OUTBOUND"):
        if src_name:
            return "danger", (f"Bad ({src_name})" if en else f"Dålig ({src_name})"), (f"{src_name}: {src_reason}. Blocked inbound & outbound." if en else f"{src_name}: {src_reason}. Blockeras både in och ut.")
        return "danger", ("Bad (Threat Intel)" if en else "Dålig (Threat Intel)"), ("Listed in threat_intel_v4 (Spamhaus DROP/EDROP or Abuse.ch Feodo C2)." if en else "Finns i threat_intel_v4 (Spamhaus DROP/EDROP eller Abuse.ch Feodo C2).")
    if any("skannings-IP" in h for h in sets_hit) or category == "BLOCKLIST.DE (IN)":
        return "warn", ("Warning (Blocklist.de)" if en else "Varning (Blocklist.de)"), ("Blocklist.de: Reported for SSH/web scanning or brute-force. Blocked inbound only." if en else "Blocklist.de: Rapporterad för SSH/webb-skanning eller brute-force. Blockeras enbart inkommande.")
    if any("Geoblockerat land" in h for h in sets_hit) or (category and "GEO-BLOCK" in category):
        cc_lbl = geo.get("cc") or ("Country" if en else "Land")
        return "warn", (f"Geoblocked ({cc_lbl})" if en else f"Geoblockerad ({cc_lbl})"), (f"ipdeny: Belongs to one of your geoblocked countries ({geo.get('country', 'unknown')})." if en else f"ipdeny: Tillhör ett av dina valda geoblockerade länder ({geo.get('country', 'okänt')}).")
    if category == "UFW BLOCK":
        return "info", ("Blocked by UFW" if en else "Stoppad av UFW"), ("Not on a threat list, but unsolicited inbound traffic dropped by UFW Default Deny." if en else "Ej listad på hotlista, men oombedd inkommande trafik som stoppades av UFW:s grundregel (Default Deny).")

    org_txt = geo.get("org") or ("known ISP" if en else "känd internetoperatör")
    return "ok", ("Good (Normal)" if en else "Bra (Normal)"), (f"Not on any blocklist. Belongs to {org_txt} in {geo.get('country', 'unknown')}." if en else f"Ej listad på någon hot- eller blocklista. Tillhör {org_txt} i {geo.get('country', 'okänt land')}.")

def find_quarantine_signature(fname):
    logs = sorted(glob.glob("/var/log/ubuntu-security-suite/*.log"), reverse=True)
    for log in logs[:7]:
        try:
            with open(log, "r", encoding="utf-8", errors="ignore") as f:
                for line in f:
                    sline = line.rstrip()
                    if sline.endswith(" FOUND") and os.path.basename(sline.split(":")[0]) == fname:
                        parts = sline.split(": ", 1)
                        if len(parts) == 2:
                            sig = parts[1]
                            if sig.endswith(" FOUND"):
                                sig = sig[:-6].strip()
                            if sig:
                                return sig
        except Exception:
            pass
    return None

def send_desktop_notification(title, message, urgency="critical"):
    try:
        subprocess.run(
            ["sudo", "-n", "/usr/local/sbin/netguard-helper", "notify", urgency, title, message],
            timeout=4, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL
        )
    except Exception:
        pass

def load_lang():
    try:
        if os.path.exists(LANG_PATH):
            with open(LANG_PATH, "r", encoding="utf-8") as f:
                val = json.load(f).get("lang", "sv").strip().lower()
            if val in ("sv", "en"):
                return val
    except Exception:
        pass
    return "sv"

def save_lang(lang):
    os.makedirs(STATE_DIR, exist_ok=True)
    clean = "en" if str(lang).strip().lower() == "en" else "sv"
    with open(LANG_PATH, "w", encoding="utf-8") as f:
        json.dump({"lang": clean}, f)
    return clean

def get_active_nm_conn():
    out = run_cmd(["nmcli", "-t", "-f", "NAME,TYPE,DEVICE", "connection", "show", "--active"])
    for line in out.splitlines():
        parts = line.split(":")
        if len(parts) >= 3 and parts[1] in ("802-3-ethernet", "802-11-wireless"):
            return parts[0], parts[2]
    return "", ""

def get_dhcp_dns_status():
    name, dev = get_active_nm_conn()
    lang = load_lang()
    if not name:
        msg = "No active Wi-Fi/Ethernet profile found." if lang == "en" else "Ingen aktiv Wi-Fi/Ethernet-profil hittades."
        return {"conn": "", "dev": "", "forced": False, "detail": msg}
    v4 = run_cmd(["nmcli", "-g", "ipv4.ignore-auto-dns", "connection", "show", name]).strip().lower()
    v6 = run_cmd(["nmcli", "-g", "ipv6.ignore-auto-dns", "connection", "show", name]).strip().lower()
    forced = (v4 == "yes")
    if lang == "en":
        detail = f"Profile: {name} ({dev}) • DHCP-DNS: {'Ignored (Quad9 only)' if forced else 'Allowed (Router DNS active)'}"
    else:
        detail = f"Profil: {name} ({dev}) • DHCP-DNS: {'Ignoreras (Endast Quad9)' if forced else 'Tillåts (Routerns DNS aktiv)'}"
    return {"conn": name, "dev": dev, "forced": forced, "v6_forced": (v6 == "yes"), "detail": detail}

def set_force_quad9(enable):
    lang = load_lang()
    mode = "on" if enable else "off"
    res = subprocess.run(
        ["sudo", "-n", "/usr/local/sbin/netguard-helper", "quad9-lock", mode],
        capture_output=True, text=True
    )
    if res.returncode != 0:
        return False, ("No active Wi-Fi/Ethernet profile found in NetworkManager." if lang == "en" else "Ingen aktiv Wi-Fi/Ethernet-profil hittades i NetworkManager.")
    name = res.stdout.strip() or "NetworkManager"
    if lang == "en":
        return True, f"Force Quad9 {'enabled' if enable else 'disabled'} on {name}."
    return True, f"Tvinga Quad9 {'aktiverat' if enable else 'avstängt'} på {name}."

def get_browser_doh_status():
    ff_locked = False
    try:
        p = "/etc/firefox/policies/policies.json"
        if os.path.exists(p):
            with open(p, "r", encoding="utf-8") as f:
                d = json.load(f)
            doh = d.get("policies", {}).get("DNSOverHTTPS", {})
            if doh.get("Enabled") is False:
                ff_locked = True
    except Exception:
        pass
    ch_locked = (
        os.path.exists("/etc/opt/chrome/policies/managed/netguard_dns.json")
        and os.path.exists("/etc/chromium/policies/managed/netguard_dns.json")
    )
    canary = False
    try:
        if os.path.exists("/etc/hosts"):
            with open("/etc/hosts", "r", encoding="utf-8", errors="ignore") as f:
                for line in f:
                    if "use-application-dns.net" in line and not line.lstrip().startswith("#"):
                        canary = True
                        break
    except Exception:
        pass
    locked = ff_locked and ch_locked and canary
    en = (load_lang() == "en")
    if locked:
        detail = "Browser DoH: Blocked (Firefox, Chrome, Chromium, Brave)" if en else "Webbläsar-DoH: Spärrad (Firefox, Chrome, Chromium, Brave)"
    elif ff_locked or ch_locked or canary:
        detail = "Browser DoH: Partially blocked (click to lock all)" if en else "Webbläsar-DoH: Delvis spärrad (klicka för att låsa alla)"
    else:
        detail = "Browser DoH: Allowed (browsers may bypass Quad9 & hosts)" if en else "Webbläsar-DoH: Tillåten (webbläsare kan gå förbi Quad9 & hosts)"
    return {"locked": locked, "firefox": ff_locked, "chrome": ch_locked, "canary": canary, "detail": detail}

def set_browser_doh_lock(enable):
    mode = "on" if enable else "off"
    subprocess.run(["sudo", "-n", "/usr/local/sbin/netguard-helper", "browser-doh", mode], check=True)
    en = (load_lang() == "en")
    if enable:
        return True, ("Browser DoH disabled via system policies. Restart open browsers to apply." if en else "Webbläsar-DoH spärrat via systempolicyer. Starta om öppna webbläsare.")
    return True, ("Browser DoH lock removed. Restart open browsers to apply." if en else "Spärr för webbläsar-DoH borttagen. Starta om öppna webbläsare.")

def run_selftest(lang=None):
    if lang not in ("sv", "en"):
        lang = load_lang()
    en = (lang == "en")
    checks = []

    sb = run_cmd(["getent", "hosts", "doubleclick.net"])
    sb_ok = sb.startswith("0.0.0.0")
    checks.append({
        "name": "StevenBlack (/etc/hosts)",
        "ok": sb_ok,
        "detail": ("doubleclick.net → 0.0.0.0" if sb_ok else ("Not blocked locally" if en else "Blockerades ej lokalt"))
    })

    rstat = run_cmd(["resolvectl", "status"])
    q9_ok = ("+DNSOverTLS" in rstat and "9.9.9.9" in rstat)
    checks.append({
        "name": "Quad9 DNS-over-TLS",
        "ok": q9_ok,
        "detail": ("+DNSOverTLS active (9.9.9.9)" if en else "+DNSOverTLS aktivt (9.9.9.9)") if q9_ok else ("DoT or Quad9 missing" if en else "DoT eller Quad9 saknas")
    })

    q9_lock = get_dhcp_dns_status()
    checks.append({
        "name": "DHCP-DNS Blocked" if en else "DHCP-DNS spärrad",
        "ok": q9_lock["forced"],
        "detail": ("Router DNS ignored" if en else "Routerns DNS ignoreras") if q9_lock["forced"] else ("Router DHCP-DNS still allowed" if en else "Routerns DHCP-DNS tillåts fortfarande")
    })

    doh_st = get_browser_doh_status()
    checks.append({
        "name": "Browser DoH Blocked" if en else "Webbläsar-DoH spärrad",
        "ok": doh_st["locked"],
        "detail": ("Firefox/Chrome/Brave forced to system DNS" if en else "Firefox/Chrome/Brave tvingas till system-DNS") if doh_st["locked"] else ("Browsers can bypass Quad9 & StevenBlack" if en else "Webbläsare kan gå förbi Quad9 & StevenBlack")
    })

    geo_c = load_geoblock_countries()
    if "ru" in geo_c:
        p = subprocess.run(["sudo", "-n", "/usr/local/sbin/netguard-helper", "ipset-test", "geoblock_v4", "77.88.8.8"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=3)
        g_ok = (p.returncode == 0)
        checks.append({
            "name": "Geoblocking (RU)" if en else "Geoblockering (RU)",
            "ok": g_ok,
            "detail": ("77.88.8.8 matched in geoblock_v4" if en else "77.88.8.8 träffade geoblock_v4") if g_ok else ("77.88.8.8 NOT in geoblock_v4!" if en else "77.88.8.8 saknas i geoblock_v4!")
        })
    else:
        cnt = get_ipset_counts().get("geoblock_v4", 0)
        checks.append({
            "name": "Geoblocking" if en else "Geoblockering",
            "ok": cnt > 0,
            "detail": f"{cnt} IPv4 nets in geoblock_v4" if en else f"{cnt} IPv4-nät i geoblock_v4"
        })

    rp = run_cmd(["sysctl", "-n", "net.ipv4.conf.all.rp_filter"])
    syn = run_cmd(["sysctl", "-n", "net.ipv4.tcp_syncookies"])
    dmesg = run_cmd(["sysctl", "-n", "kernel.dmesg_restrict"])
    sys_ok = (rp == "2" and syn == "1" and dmesg == "1")
    if rp == "1":
        rp_txt = f"rp_filter=1 ({'overridden in /etc/sysctl.d/ — may affect VPN' if en else 'överskriven i /etc/sysctl.d/ — kan störa VPN'})"
    else:
        rp_txt = f"rp_filter={rp}"
    checks.append({
        "name": "Kernel Hardening (sysctl)" if en else "Kärnhärdning (sysctl)",
        "ok": sys_ok,
        "detail": f"{rp_txt}, syncookies={syn}, dmesg={dmesg}"
    })

    t1 = run_cmd(["systemctl", "is-active", "ubuntu-security-update.timer"]) == "active"
    t2 = run_cmd(["systemctl", "is-active", "clamav-daily-scan.timer"]) == "active"
    checks.append({
        "name": "Automated Timers" if en else "Automatiska timers",
        "ok": t1 and t2,
        "detail": (f"Update: {'Active' if t1 else 'Off'} • ClamAV: {'Active' if t2 else 'Off'}") if en else (f"Update: {'Aktiv' if t1 else 'Av'} • ClamAV: {'Aktiv' if t2 else 'Av'}")
    })

    extra_dns = [os.path.basename(p) for p in glob.glob("/etc/systemd/resolved.conf.d/*.conf") if os.path.basename(p) != "quad9.conf"]
    checks.append({
        "name": "DNS Config Clean" if en else "Ren DNS-konfiguration",
        "ok": len(extra_dns) == 0,
        "detail": ("Only quad9.conf present" if en else "Endast quad9.conf aktiv") if not extra_dns else ((f"Extra files: {', '.join(extra_dns)}" if en else f"Extra filer: {', '.join(extra_dns)}"))
    })

    wg_ifs = run_cmd(["wg", "show", "interfaces"]).split()
    has_ts = bool(run_cmd(["ip", "link", "show", "tailscale0"]))
    vpn_dns_conflict = ""
    if wg_ifs and has_ts:
        for wgif in wg_ifs:
            w_out = run_cmd(["resolvectl", "status", wgif])
            m_c = re.search(r"100\.64\.[0-9]+\.[0-9]+", w_out)
            if m_c:
                vpn_dns_conflict = f"{wgif} ({m_c.group(0)})"
                break
    checks.append({
        "name": "VPN / Tailscale DNS" if en else "VPN / Tailscale-DNS",
        "ok": not bool(vpn_dns_conflict),
        "detail": ("No 100.64.x.x conflict" if en else "Ingen 100.64.x.x-krock") if not vpn_dns_conflict else (f"Conflict on {vpn_dns_conflict} — change DNS to 10.64.0.1" if en else f"Krock på {vpn_dns_conflict} — byt DNS till 10.64.0.1")
    })

    checks.append({
        "name": "CSRF & API Token" if en else "CSRF & API-token",
        "ok": len(API_TOKEN) >= 32,
        "detail": "X-NetGuard-Token + 127.0.0.1 active" if en else "X-NetGuard-Token + 127.0.0.1 aktivt"
    })
    return checks

def _tr(sv, en, lang=None):
    if lang is None:
        lang = load_lang()
    return en if lang == "en" else sv

def get_wireguard_status():
    ifaces = run_cmd(["wg", "show", "interfaces"])
    if ifaces:
        iface_list = ifaces.split()
        endpoints = run_cmd(["wg", "show", "all", "endpoints"])
        ep_ip = ""
        for line in endpoints.splitlines():
            parts = line.split()
            if len(parts) >= 3 and ":" in parts[2]:
                ep_ip = parts[2].rsplit(":", 1)[0].strip("[]")
                break
        detail = _tr(f"Ansluten ({', '.join(iface_list)})", f"Connected ({', '.join(iface_list)})")
        if ep_ip:
            g = enrich_ip(ep_ip)
            detail += f" • Server: {ep_ip} ({g['label']})"
        return True, detail
    nm_wg = run_cmd(["nmcli", "-t", "-f", "NAME,TYPE", "connection", "show"])
    saved = [l.split(":")[0] for l in nm_wg.splitlines() if l.endswith(":wireguard")]
    if saved:
        return False, _tr(f"Importerad men frånkopplad ({', '.join(saved)})", f"Imported but disconnected ({', '.join(saved)})")
    return False, _tr("Ingen WireGuard-profil importerad ännu", "No WireGuard profile imported yet")

def get_security_components(counts, clamav, geo_countries):
    sb_count = 0
    if os.path.exists("/etc/hosts"):
        try:
            with open("/etc/hosts", "r", encoding="utf-8", errors="ignore") as f:
                sb_count = sum(1 for line in f if line.startswith("0.0.0.0 "))
        except Exception:
            pass
    sb_updated = fmt_mtime("/etc/hosts")

    q9_exists = os.path.exists("/etc/systemd/resolved.conf.d/quad9.conf")
    q9_active = q9_exists and (run_cmd(["systemctl", "is-active", "systemd-resolved"]) == "active")
    q9_updated = fmt_mtime("/etc/systemd/resolved.conf.d/quad9.conf")

    ufw_out = run_cmd(["sudo", "-n", "/usr/sbin/ufw", "status"])
    ufw_active = "Status: active" in ufw_out
    ufw_updated = fmt_mtime("/etc/ufw/before.rules")

    ipset_updated = fmt_mtime("/etc/iptables/ipset.rules")

    clam_db_paths = ["/var/lib/clamav/daily.cld", "/var/lib/clamav/daily.cvd", "/var/lib/clamav/main.cvd"]
    clam_db_updated = "Ej hittad"
    for p in clam_db_paths:
        if os.path.exists(p):
            clam_db_updated = fmt_mtime(p)
            break

    wg_active, wg_detail = get_wireguard_status()
    auto_upd_active = run_cmd(["systemctl", "is-active", "ubuntu-security-update.timer"]) == "active"
    sysctl_path = "/etc/sysctl.d/zz-netguard.conf" if os.path.exists("/etc/sysctl.d/zz-netguard.conf") else (
        "/etc/sysctl.d/99-netguard.conf" if os.path.exists("/etc/sysctl.d/99-netguard.conf") else ""
    )
    sysctl_active = bool(sysctl_path)
    lang = load_lang()
    en = (lang == "en")
    geo_lbl = ", ".join(f"{code_to_flag(c)} {c.upper()}" for c in geo_countries) if geo_countries else ("None selected" if en else "Inga valda")

    return [
        {
            "name": "StevenBlack Hosts Blocklist" if en else "StevenBlack Hosts-blocklista",
            "active": sb_count > 0,
            "detail": (f"{sb_count:,} blocked domains (ads, tracking, malware)" if en else f"{sb_count:,} blockerade domäner (reklam, spårning, malware)").replace(",", " "),
            "updated": sb_updated
        },
        {
            "name": "Quad9 DNS-over-TLS",
            "active": q9_active,
            "detail": "Encrypted DNS (9.9.9.9 / 2620:fe::fe). Fallback 9.9.9.10 is unencrypted if DoT fails." if en else "Krypterad DNS (9.9.9.9 / 2620:fe::fe). Fallback 9.9.9.10 är okrypterad vid DoT-avbrott.",
            "updated": q9_updated
        },
        {
            "name": "Browser DoH Lock" if en else "Webbläsar-DoH-spärr",
            "active": get_browser_doh_status()["locked"],
            "detail": get_browser_doh_status()["detail"],
            "updated": fmt_mtime("/etc/firefox/policies/policies.json") if get_browser_doh_status()["locked"] else "-"
        },
        {
            "name": "UFW Firewall" if en else "UFW Brandvägg",
            "active": ufw_active,
            "detail": "Default Deny Incoming + IPSet *filter rules" if en else "Default Deny Incoming + IPSet *filter-regler",
            "updated": ufw_updated
        },
        {
            "name": "Threat Intel (IN + OUT)" if en else "Threat Intel (IN + UT)",
            "active": counts["threat_intel_v4"] > 0,
            "detail": (f"{counts['threat_intel_v4']:,} threat IPs/nets (Spamhaus DROP/EDROP, Abuse.ch Feodo)" if en else f"{counts['threat_intel_v4']:,} hot-IP/nät (Spamhaus DROP/EDROP, Abuse.ch Feodo)").replace(",", " "),
            "updated": ipset_updated
        },
        {
            "name": "Blocklist.de (IN Only)" if en else "Blocklist.de (Enbart IN)",
            "active": counts["blocklist_de_v4"] > 0,
            "detail": (f"{counts['blocklist_de_v4']:,} scanner/brute-force IPs (does not block outbound)" if en else f"{counts['blocklist_de_v4']:,} skannings-/brute-force-IP:n (blockerar ej utgående)").replace(",", " "),
            "updated": ipset_updated
        },
        {
            "name": "Dynamic Geoblocking" if en else "Dynamisk Geoblockering",
            "active": (counts["geoblock_v4"] + counts["geoblock_v6"]) > 0,
            "detail": f"{geo_lbl} • {counts['geoblock_v4']:,} IPv4 + {counts['geoblock_v6']:,} IPv6".replace(",", " "),
            "updated": ipset_updated
        },
        {
            "name": "ClamAV (Daily + Downloads Watch)" if en else "ClamAV (Daglig + Nedladdningsvakt)",
            "active": clamav["daily_timer"] or clamav["download_watcher"],
            "detail": (f"Mode: clamscan (0 MB RAM) • Daily: {'Active' if clamav['daily_timer'] else 'Off'} • Downloads: {'Active' if clamav['download_watcher'] else 'Off'}" if en else f"Läge: clamscan (0 MB RAM) • Daglig: {'Aktiv' if clamav['daily_timer'] else 'Av'} • Nedladdningar: {'Aktiv' if clamav['download_watcher'] else 'Av'}"),
            "updated": clam_db_updated
        },
        {
            "name": "Automated List Updates" if en else "Automatisk listuppdatering",
            "active": auto_upd_active,
            "detail": "Systemd timer (Mon & Thu 04:00) for StevenBlack, IPSet & ClamAV" if en else "Systemd-timer (måndag & torsdag 04:00) för StevenBlack, IPSet & ClamAV",
            "updated": ("Scheduled" if en else "Schemalagd") if auto_upd_active else "-"
        },
        {
            "name": "Kernel Hardening (sysctl)" if en else "Kärnhärdning (sysctl)",
            "active": sysctl_active,
            "detail": "rp_filter=2 (VPN-friendly), tcp_syncookies, dmesg/kptr restrictions" if en else "rp_filter=2 (VPN-vänlig), tcp_syncookies, dmesg/kptr-skydd",
            "updated": fmt_mtime(sysctl_path) if sysctl_active else "-"
        },
        {
            "name": "WireGuard VPN",
            "active": wg_active,
            "detail": wg_detail,
            "updated": "Live" if wg_active else "-"
        }
    ]

def run_update_worker():
    with UPDATE_LOCK:
        UPDATE_STATE["running"] = True
        UPDATE_STATE["last_msg"] = "Uppdaterar StevenBlack, Geoblock, Threat Intel, Blocklist.de & ClamAV..."
    try:
        res = subprocess.run(["sudo", "-n", "/usr/local/bin/ubuntu_security", "update"], capture_output=True, text=True, timeout=300)
        msg = "Alla listor uppdaterades utan fel!" if res.returncode == 0 else f"Uppdatering avslutades med felkod {res.returncode}."
    except Exception as e:
        msg = f"Fel vid uppdatering: {e}"
    with UPDATE_LOCK:
        UPDATE_STATE["running"] = False
        UPDATE_STATE["last_msg"] = msg
        UPDATE_STATE["last_time"] = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
    invalidate_status_cache()

def read_net_bytes():
    rx_total = 0
    tx_total = 0
    active_ifaces = []
    skip_prefixes = ("lo", "docker", "veth", "br-", "virbr", "tun", "wg", "tailscale")
    try:
        with open("/proc/net/dev", "r", encoding="utf-8") as f:
            lines = f.readlines()[2:]
        for line in lines:
            if ":" not in line:
                continue
            iface, rest = line.split(":", 1)
            iface = iface.strip()
            if any(iface.startswith(p) for p in skip_prefixes):
                continue
            cols = rest.split()
            if len(cols) >= 10:
                rx = int(cols[0])
                tx = int(cols[8])
                if rx > 0 or tx > 0:
                    rx_total += rx
                    tx_total += tx
                    active_ifaces.append(iface)
    except Exception:
        pass
    return rx_total, tx_total, active_ifaces

def traffic_sampler():
    prev_rx, prev_tx, ifaces = read_net_bytes()
    prev_t = time.time()
    with TRAFFIC_LOCK:
        TRAFFIC_TOTALS["rx_bytes"] = prev_rx
        TRAFFIC_TOTALS["tx_bytes"] = prev_tx
        TRAFFIC_TOTALS["ifaces"] = ifaces
        TRAFFIC_HISTORY.append({"t": datetime.now().strftime("%H:%M:%S"), "rx": 0.0, "tx": 0.0})

    while True:
        time.sleep(5)
        now = time.time()
        rx, tx, ifaces = read_net_bytes()
        dt = max(now - prev_t, 0.5)
        rx_kbps = max(0.0, (rx - prev_rx) / dt / 1024.0)
        tx_kbps = max(0.0, (tx - prev_tx) / dt / 1024.0)
        prev_rx, prev_tx, prev_t = rx, tx, now

        with TRAFFIC_LOCK:
            TRAFFIC_TOTALS["rx_bytes"] = rx
            TRAFFIC_TOTALS["tx_bytes"] = tx
            TRAFFIC_TOTALS["rx_kbps"] = round(rx_kbps, 1)
            TRAFFIC_TOTALS["tx_kbps"] = round(tx_kbps, 1)
            TRAFFIC_TOTALS["ifaces"] = ifaces
            TRAFFIC_HISTORY.append({
                "t": datetime.now().strftime("%H:%M:%S"),
                "rx": round(rx_kbps, 1),
                "tx": round(tx_kbps, 1)
            })

def extract_ip_from_endpoint(endpoint):
    s = endpoint.strip()
    if s.startswith("["):
        return s[1:].split("]")[0]
    if s.count(":") == 1:
        return s.split(":")[0]
    if s.count(":") > 1:
        return s.rsplit(":", 1)[0]
    return s

def extract_port_from_endpoint(endpoint):
    s = endpoint.strip()
    if ":" in s:
        return s.rsplit(":", 1)[-1]
    return "-"

def enrich_ip(ip):
    if not ip or ip == "-":
        return {"flag": "🌐", "cc": "", "country": "Okänd", "city": "", "org": "", "lat": None, "lon": None, "is_private": False, "label": "🌐 Okänd"}

    clean_ip = ip.split("/")[0].strip()
    if clean_ip in IP_INFO_CACHE:
        return IP_INFO_CACHE[clean_ip]

    try:
        ip_obj = ipaddress.ip_address(clean_ip)
        if ip_obj.is_loopback:
            info = {"flag": "💻", "cc": "", "country": "Denna dator (Localhost)", "city": "", "org": "Lokal trafik", "lat": None, "lon": None, "is_private": True, "label": "💻 Denna dator"}
            IP_INFO_CACHE[clean_ip] = info
            return info
        if ip_obj.is_private or ip_obj.is_link_local:
            info = {"flag": "🏠", "cc": "", "country": "Lokalt nätverk (LAN)", "city": "", "org": "Hemmanätverk / Router", "lat": None, "lon": None, "is_private": True, "label": "🏠 Lokalt nätverk (LAN)"}
            IP_INFO_CACHE[clean_ip] = info
            return info
        if ip_obj.is_multicast:
            info = {"flag": "📡", "cc": "", "country": "Multicast (Lokalt)", "city": "", "org": "Nätverksutrop", "lat": None, "lon": None, "is_private": True, "label": "📡 Multicast"}
            IP_INFO_CACHE[clean_ip] = info
            return info
    except Exception:
        pass

    flag = "🌐"
    cc = ""
    country = "Okänt land"
    city = ""
    org = ""
    lat = None
    lon = None

    cmd = ["geoiplookup6", clean_ip] if ":" in clean_ip else ["geoiplookup", clean_ip]
    out = run_cmd(cmd, timeout=2)
    for line in out.splitlines():
        if "Country Edition:" in line:
            val = line.split("Country Edition:", 1)[1].strip()
            if "not found" not in val.lower() and "," in val:
                c_code, cname = val.split(",", 1)
                cc = c_code.strip().upper()
                flag = code_to_flag(cc)
                country = cname.strip()
        elif "City Edition" in line:
            val = line.split(":", 1)[1].strip()
            if "not found" not in val.lower():
                parts = [p.strip() for p in val.split(",")]
                if len(parts) >= 1 and len(parts[0]) == 2 and not cc:
                    cc = parts[0].upper()
                    flag = code_to_flag(cc)
                if len(parts) >= 4 and parts[3] and parts[3] != "N/A":
                    city = parts[3]
                if len(parts) >= 7:
                    try:
                        la = float(parts[5])
                        lo = float(parts[6])
                        if -90 <= la <= 90 and -180 <= lo <= 180 and not (la == 0.0 and lo == 0.0):
                            lat, lon = la, lo
                    except Exception:
                        pass
        elif "ASNum Edition:" in line:
            val = line.split("ASNum Edition:", 1)[1].strip()
            if "not found" not in val.lower():
                org = val

    if (lat is None or lon is None) and cc in COUNTRY_COORDS:
        lat, lon = COUNTRY_COORDS[cc]

    label = f"{flag} {country}"
    if city:
        label += f" ({city})"

    info = {
        "flag": flag,
        "cc": cc,
        "country": country,
        "city": city,
        "org": org,
        "lat": lat,
        "lon": lon,
        "is_private": False,
        "label": label
    }
    IP_INFO_CACHE[clean_ip] = info
    return info

def check_ip_in_sets(ip):
    hits = []
    if ":" in ip:
        if subprocess.run(["sudo", "-n", "/usr/local/sbin/netguard-helper", "ipset-test", "geoblock_v6", ip], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=3).returncode == 0:
            hits.append("Geoblockerat land (IPv6)")
        return hits
    for sname, label in [
        ("whitelist_v4", "Vitlistad av dig"),
        ("manual_block_v4", "Manuellt blockerad av dig"),
        ("threat_intel_v4", "Rapporterad hot-IP (Spamhaus / Abuse.ch)"),
        ("blocklist_de_v4", "Rapporterad skannings-IP (Blocklist.de, enbart IN)"),
        ("geoblock_v4", "Geoblockerat land (IPv4)")
    ]:
        if subprocess.run(["sudo", "-n", "/usr/local/sbin/netguard-helper", "ipset-test", sname, ip], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=3).returncode == 0:
            hits.append(label)
    return hits

def inspect_ip_deep(ip, port="-"):
    clean_ip = ip.split("/")[0].strip()
    geo = enrich_ip(clean_ip)
    rdns = run_cmd(["dig", "+short", "-x", clean_ip], timeout=3) or "Ingen domän kopplad (ingen rDNS)"
    rdns_first = rdns.splitlines()[0].rstrip(".") if rdns else "-"

    sets_hit = check_ip_in_sets(clean_ip)
    port_desc = describe_port(port) if port and port != "-" else "Ej specificerad"
    risk_level, verdict_label, verdict_reason = classify_ip_reason(clean_ip, geo=geo)

    whois_raw = "" if geo["is_private"] else run_cmd(["whois", clean_ip], timeout=6)
    whois_lines = []
    org_from_whois = ""
    keys = ("netname:", "orgname:", "org-name:", "descr:", "country:", "origin:", "cidr:", "inetnum:", "abuse-mailbox:", "orgabuseemail:")
    for line in whois_raw.splitlines():
        low = line.strip().lower()
        if any(low.startswith(k) for k in keys):
            whois_lines.append(line.strip())
            if not org_from_whois and (low.startswith("orgname:") or low.startswith("org-name:") or low.startswith("descr:")):
                org_from_whois = line.split(":", 1)[1].strip()

    org_display = geo["org"] or org_from_whois or "Okänd operatör"
    whois_summary = "\n".join(whois_lines[:18]) if whois_lines else "Ingen extern whois-data (t.ex. lokalt nätverk eller timeout)."

    return {
        "ip": clean_ip,
        "flag": geo["flag"],
        "country": geo["country"],
        "city": geo["city"] or "Ej angiven i offline-databas",
        "org": org_display,
        "rdns": rdns_first,
        "port_desc": f"{port} ({port_desc})" if port and port != "-" else "-",
        "sets_hit": sets_hit,
        "risk_level": risk_level,
        "verdict_label": verdict_label,
        "plain_summary": verdict_reason,
        "whois": whois_summary,
        "commands": [
            f"sudo ipset add manual_block_v4 {clean_ip} -exist",
            f"sudo ipset add whitelist_v4 {clean_ip} -exist",
            f"sudo ss -tupn | grep {clean_ip}",
            f"whois {clean_ip}"
        ]
    }

def get_ipset_counts():
    counts = {"geoblock_v4": 0, "geoblock_v6": 0, "threat_intel_v4": 0, "blocklist_de_v4": 0, "manual_block_v4": 0, "whitelist_v4": 0}
    for name in counts:
        out = run_cmd(["sudo", "-n", "/usr/local/sbin/netguard-helper", "ipset-list", name])
        in_members = False
        c = 0
        for line in out.splitlines():
            if line.strip() == "Members:":
                in_members = True
                continue
            if in_members and line.strip():
                c += 1
        counts[name] = c
    return counts

def get_ipset_members(name):
    out = run_cmd(["sudo", "-n", "/usr/local/sbin/netguard-helper", "ipset-list", name])
    members = []
    in_members = False
    for line in out.splitlines():
        if line.strip() == "Members:":
            in_members = True
            continue
        if in_members and line.strip():
            members.append(line.strip())
    return members

def sha256_file(path):
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()

def get_quarantine_details():
    out = run_cmd(["sudo", "-n", "/usr/local/sbin/netguard-helper", "quarantine-list"], timeout=5)
    if not out:
        return []
    try:
        return json.loads(out)
    except Exception:
        return []

def get_last_download_scan():
    try:
        if os.path.exists(LAST_DOWNLOAD_SCAN_PATH):
            with open(LAST_DOWNLOAD_SCAN_PATH, "r", encoding="utf-8") as f:
                data = json.load(f)
            if isinstance(data, dict) and data.get("filename"):
                return {
                    "filename": str(data.get("filename", "")),
                    "time": str(data.get("time", "")),
                    "result": str(data.get("result", "clean"))
                }
    except Exception:
        pass
    return None

def get_clamav_status():
    timer_active = run_cmd(["systemctl", "is-active", "clamav-daily-scan.timer"]) == "active"
    dl_watch_active = run_cmd(["systemctl", "is-active", "netguard-downloads.path"]) == "active"
    freshclam_active = run_cmd(["systemctl", "is-active", "clamav-freshclam"]) == "active"
    q_items = get_quarantine_details()
    logs = sorted(glob.glob("/var/log/ubuntu-security-suite/*.log"), reverse=True)
    last_log = os.path.basename(logs[0]) if logs else _tr("Ingen körd ännu", "None run yet")
    return {
        "mode": _tr("Lättviktig (clamscan)", "Lightweight (clamscan)"),
        "freshclam": freshclam_active,
        "daily_timer": timer_active,
        "download_watcher": dl_watch_active,
        "quarantine_count": len(q_items),
        "quarantine_items": q_items,
        "last_scan": get_last_download_scan(),
        "last_scan_log": last_log,
        "download_dir": CONFIG.get("download_dir", "")
    }

def parse_firewall_logs(limit=100):
    raw = run_cmd(["journalctl", "-k", "-n", "1200", "--no-pager", "-o", "short-iso"])
    events = []
    src_counter = Counter()
    dpt_counter = Counter()
    subnet_ips = defaultdict(set)
    outbound_threats = []

    for line in reversed(raw.splitlines()):
        if "[NETGUARD-" not in line and "[UFW BLOCK]" not in line:
            continue

        category = "UFW BLOCK"
        if "[NETGUARD-THREAT-OUT]" in line:
            category = "THREAT OUTBOUND"
        elif "[NETGUARD-THREAT]" in line:
            category = "THREAT INTEL"
        elif "[NETGUARD-BLOCKLIST]" in line:
            category = "BLOCKLIST.DE (IN)"
        elif "[NETGUARD-GEO6]" in line or "[NETGUARD-GEO-RU6]" in line:
            category = "GEO-BLOCK (IPv6)"
        elif "[NETGUARD-GEO]" in line or "[NETGUARD-GEO-RU]" in line:
            category = "GEO-BLOCK"
        elif "[NETGUARD-MANUAL]" in line:
            category = "MANUELL BLOCK"

        ts = line.split()[0] if line.split() else ""
        if "T" in ts:
            ts = ts.replace("T", " ").split("+")[0]

        src_m = re.search(r"SRC=([^\s]+)", line)
        dst_m = re.search(r"DST=([^\s]+)", line)
        proto_m = re.search(r"PROTO=([^\s]+)", line)
        dpt_m = re.search(r"DPT=([^\s]+)", line)
        in_m = re.search(r"IN=([^\s]*)", line)

        src = src_m.group(1) if src_m else "-"
        dst = dst_m.group(1) if dst_m else "-"
        proto = proto_m.group(1) if proto_m else "-"
        dpt = dpt_m.group(1) if dpt_m else "-"
        iface = in_m.group(1) if (in_m and in_m.group(1)) else "OUT"

        target_ip = dst if category == "THREAT OUTBOUND" else src
        src_counter[target_ip] += 1
        if dpt != "-":
            dpt_counter[f"{proto}/{dpt}"] += 1

        if category == "THREAT OUTBOUND" and dst != "-":
            outbound_threats.append((dst, dpt, ts))

        if re.match(r"^([0-9]{1,3}\.){3}[0-9]{1,3}$", src) and category != "THREAT OUTBOUND":
            try:
                if not ipaddress.ip_address(src).is_private:
                    subnet = ".".join(src.split(".")[:3]) + ".0/24"
                    subnet_ips[subnet].add(src)
            except Exception:
                pass

        if len(events) < limit:
            g = enrich_ip(target_ip)
            r_lvl, r_lbl, r_desc = classify_ip_reason(target_ip, category=category, geo=g)
            events.append({
                "time": ts,
                "category": category,
                "src": target_ip,
                "geo_label": g["label"],
                "org": g["org"],
                "lat": g["lat"],
                "lon": g["lon"],
                "proto": proto,
                "dpt": dpt,
                "port_desc": describe_port(dpt),
                "iface": iface,
                "verdict_level": r_lvl,
                "verdict_label": r_lbl,
                "verdict_reason": r_desc
            })

    top_sources = []
    for ip_k, cnt in src_counter.most_common(10):
        g = enrich_ip(ip_k)
        top_sources.append({"ip": ip_k, "geo_label": g["label"], "org": g["org"], "count": cnt})

    top_ports = []
    for p_k, cnt in dpt_counter.most_common(8):
        p_num = p_k.split("/")[-1]
        top_ports.append({"port": p_k, "desc": describe_port(p_num), "count": cnt})

    return {
        "events": events,
        "top_sources": top_sources,
        "top_ports": top_ports,
        "subnet_ips": {k: list(v) for k, v in subnet_ips.items()},
        "outbound_threats": outbound_threats
    }

def get_active_connections():
    raw = run_cmd(["sudo", "-n", "/usr/bin/ss", "-tupn", "state", "established"])
    conns = []
    for line in raw.splitlines()[1:]:
        parts = line.split()
        if len(parts) >= 5:
            proto = parts[0].upper()
            local_addr = parts[3]
            peer_addr = parts[4]
            proc = parts[5] if len(parts) >= 6 else "-"
            proc_clean = re.sub(r'users:\(\("([^"]+)".*', r'\1', proc)
            peer_ip = extract_ip_from_endpoint(peer_addr)
            peer_port = extract_port_from_endpoint(peer_addr)
            g = enrich_ip(peer_ip)
            r_lvl, r_lbl, r_desc = classify_ip_reason(peer_ip, geo=g)
            conns.append({
                "proto": proto,
                "local": local_addr,
                "peer": peer_addr,
                "peer_ip": peer_ip,
                "peer_port": peer_port,
                "port_desc": describe_port(peer_port),
                "geo_label": g["label"],
                "org": g["org"],
                "lat": g["lat"],
                "lon": g["lon"],
                "process": proc_clean,
                "verdict_level": r_lvl,
                "verdict_label": r_lbl,
                "verdict_reason": r_desc
            })
    return conns

def build_map_points(connections, events):
    pts = {}
    for c in connections:
        ip = c["peer_ip"]
        if c["lat"] is None or c["lon"] is None:
            continue
        if ip not in pts:
            pts[ip] = {
                "ip": ip,
                "lat": c["lat"],
                "lon": c["lon"],
                "kind": "active",
                "color": "#3fb950",
                "port": c["peer_port"],
                "label": c["geo_label"],
                "org": c["org"] or "-",
                "title": f"{c['process']} → {ip} ({c['geo_label']})",
                "reason": c["verdict_reason"],
                "verdict": c["verdict_label"]
            }

    for e in events:
        ip = e["src"]
        if e["lat"] is None or e["lon"] is None:
            continue
        cat = e["category"]
        if "THREAT" in cat or "MANUELL" in cat:
            kind, color = "threat", "#f85149"
        elif "GEO" in cat or "BLOCKLIST" in cat:
            kind, color = "warn", "#d29922"
        else:
            kind, color = "ufw", "#58a6ff"

        if ip not in pts or kind == "threat":
            pts[ip] = {
                "ip": ip,
                "lat": e["lat"],
                "lon": e["lon"],
                "kind": kind,
                "color": color,
                "port": e["dpt"],
                "label": e["geo_label"],
                "org": e["org"] or "-",
                "title": f"[{cat}] {ip} ({e['geo_label']})",
                "reason": e["verdict_reason"],
                "verdict": e["verdict_label"]
            }

    return list(pts.values())

def get_exposed_ports():
    raw = run_cmd(["sudo", "-n", "/usr/bin/ss", "-tulpn"])
    exposed = []
    for line in raw.splitlines()[1:]:
        parts = line.split()
        if len(parts) < 5:
            continue
        proto = parts[0]
        local = parts[4]
        proc = parts[6] if len(parts) >= 7 else "-"
        proc_clean = re.sub(r'users:\(\("([^"]+)".*', r'\1', proc)
        if local.startswith("0.0.0.0:") or local.startswith("*:") or local.startswith("[::]:"):
            port = local.rsplit(":", 1)[-1]
            if port not in ("5353", "68", "546") and not (proto.startswith("udp") and port.isdigit() and int(port) >= 32768):
                exposed.append({"proto": proto, "local": local, "port": port, "process": proc_clean})
    return exposed

def build_advisor(logs, clamav, manual_blocks, dns_fb=None):
    en = (load_lang() == "en")
    tips = []
    if dns_fb and dns_fb.get("blocked"):
        tips.append({
            "level": "danger",
            "title": "Encrypted DNS (Quad9 DoT) is blocked by this network" if en else "Krypterad DNS (Quad9 DoT) blockeras av nätverket",
            "desc": "Port 853 (DNS-over-TLS) is not responding. Use the 'Enable Fallback DNS' button in the Self-Test & Quad9 tile if you want to temporarily allow unencrypted DNS." if en else "Port 853 (DNS-over-TLS) svarar inte. Använd knappen 'Aktivera Fallback-DNS' i rutan Självtest & Quad9-lås om du vill tillåta okrypterad DNS tillfälligt.",
            "cmd": "resolvectl status | grep -E 'DNS|OverTLS'",
            "quick_block": "",
            "inspect_ip": "",
            "inspect_port": "-"
        })
    if clamav["quarantine_count"] > 0:
        tips.append({
            "level": "danger",
            "title": f"{clamav['quarantine_count']} file(s) in ClamAV quarantine" if en else f"{clamav['quarantine_count']} fil(er) i ClamAV-karantän",
            "desc": "ClamAV quarantined suspicious files. Review them below: delete or choose 'Approve risk & restore' if it is a false positive." if en else "ClamAV har stoppat misstänkt skadlig kod. Granska filerna i karantänlistan: radera dem eller välj 'Godkänn risk & återställ' om det är ett falsklarm.",
            "cmd": "ls -la /var/quarantine",
            "quick_block": "",
            "inspect_ip": "",
            "inspect_port": "-"
        })

    seen_out = set()
    for ip, dpt, ts in logs["outbound_threats"]:
        if ip in seen_out:
            continue
        seen_out.add(ip)
        g = enrich_ip(ip)
        _, v_lbl, v_reason = classify_ip_reason(ip, category="THREAT OUTBOUND", geo=g)
        tips.append({
            "level": "danger",
            "title": (f"Outbound traffic blocked to {ip} ({g['label']} • {describe_port(dpt)})" if en else f"Utgående trafik stoppad mot {ip} ({g['label']} • {describe_port(dpt)})"),
            "desc": (f"Why flagged ({v_lbl}): {v_reason}" if en else f"Varför flaggad ({v_lbl}): {v_reason}"),
            "cmd": f"sudo ss -tupn | grep {ip} ; sudo lsof -i @{ip}",
            "quick_block": "",
            "inspect_ip": ip,
            "inspect_port": dpt
        })

    for subnet, ips in logs["subnet_ips"].items():
        if len(ips) >= 3 and subnet not in manual_blocks:
            tips.append({
                "level": "warn",
                "title": (f"Multiple public IPs ({len(ips)}) from subnet {subnet}" if en else f"Flera publika IP-adresser ({len(ips)} st) från subnätet {subnet}"),
                "desc": (f"Multiple hosts in the same block ({', '.join(ips[:3])}...) hit the firewall. You can block the entire /24 subnet with one click." if en else f"Flera olika värdar i samma nätblock ({', '.join(ips[:3])}...) har träffat brandväggen. Du kan blockera hela /24-subnätet med ett klick."),
                "cmd": f"sudo ipset add manual_block_v4 {subnet} -exist && sudo ipset save > /etc/iptables/ipset.rules",
                "quick_block": subnet,
                "inspect_ip": "",
                "inspect_port": "-"
            })

    for exp in get_exposed_ports()[:3]:
        p_desc = describe_port(exp["port"])
        if en:
            extra = " (Normal for Syncthing on home PCs.)" if exp["port"] in ("21027", "22000") else " UFW blocks inbound traffic by default, but local services should ideally bind to 127.0.0.1."
            title = f"Service listening on all interfaces: {exp['process']} ({exp['proto']}/{exp['port']} — {p_desc})"
            desc = f"Why shown (Info): Process is bound to 0.0.0.0/::.{extra}"
        else:
            extra = " (Helt normalt för Syncthing på hemmadatorer.)" if exp["port"] in ("21027", "22000") else " UFW blockerar inkommande trafik som standard, men lokala tjänster bör helst bindas till 127.0.0.1."
            title = f"Tjänst lyssnar på alla gränssnitt: {exp['process']} ({exp['proto']}/{exp['port']} — {p_desc})"
            desc = f"Varför visad (Info): Processen lyssnar på 0.0.0.0/::.{extra}"
        tips.append({
            "level": "info",
            "title": title,
            "desc": desc,
            "cmd": f"sudo ufw status verbose | grep {exp['port']} || sudo ss -tulpn | grep :{exp['port']}",
            "quick_block": "",
            "inspect_ip": "",
            "inspect_port": "-"
        })

    if not tips:
        tips.append({
            "level": "ok",
            "title": "All clear — no urgent threats" if en else "Allt ser lugnt ut — inga akuta hot",
            "desc": "Firewall, global threat intelligence, and lightweight ClamAV are running normally." if en else "Brandväggen, global hotintelligens och lättviktig ClamAV rullar normalt utan akuta varningar.",
            "cmd": "sudo ubuntu_security update",
            "quick_block": "",
            "inspect_ip": "",
            "inspect_port": "-"
        })
    return tips

def get_dns_fallback_status():
    p = "/etc/systemd/resolved.conf.d/quad9.conf"
    enabled = False
    try:
        if os.path.exists(p):
            with open(p, "r", encoding="utf-8") as f:
                for line in f:
                    if line.strip().startswith("FallbackDNS=") and "9.9.9.10" in line:
                        enabled = True
                        break
    except Exception:
        pass
    has_route = bool(run_cmd(["ip", "route", "show", "default"], timeout=2))
    blocked = False
    if has_route and not enabled:
        ans = run_cmd(["dig", "+short", "+time=2", "+tries=1", "@127.0.0.53", "quad9.net"], timeout=4)
        if not ans:
            blocked = True
    en = (load_lang() == "en")
    if blocked:
        msg = "⚠️ Encrypted DNS (Quad9 DoT) is not responding! Your network may be blocking port 853. You can temporarily enable Fallback DNS below." if en else "⚠️ Krypterad DNS (Quad9 DoT) svarar inte! Nätverket kan blockera port 853. Du kan själv välja att tillfälligt aktivera Fallback-DNS nedan."
    elif enabled:
        msg = "Fallback DNS (9.9.9.10, unencrypted) is ENABLED." if en else "Fallback-DNS (9.9.9.10, okrypterad) är AKTIVERAD."
    else:
        msg = "Strict encrypted Quad9 DoT active (no unencrypted fallback)." if en else "Strikt krypterad Quad9 DoT aktiv (ingen okrypterad fallback)."
    return {"enabled": enabled, "blocked": blocked, "detail": msg}

def set_dns_fallback(enable):
    mode = "on" if enable else "off"
    subprocess.run(["sudo", "-n", "/usr/local/sbin/netguard-helper", "dns-fallback", mode], check=True)
    en = (load_lang() == "en")
    if enable:
        return True, ("Fallback DNS enabled." if en else "Fallback-DNS aktiverad.")
    return True, ("Strict encrypted Quad9 DoT restored." if en else "Strikt krypterad Quad9 DoT återställd.")

def background_notifier():
    known_q = {i["name"] for i in get_quarantine_details()}
    last_out_alert = ""
    dns_alert_sent = False
    while True:
        time.sleep(15)
        try:
            current_q = {i["name"] for i in get_quarantine_details()}
            new_files = current_q - known_q
            for nf in new_files:
                send_desktop_notification(
                    "ClamAV flyttade en fil till karantän!",
                    f"Filen '{nf}' stoppades av skanningen.\nÖppna http://127.0.0.1:8765 för att radera eller godkänna risken."
                )
            known_q = current_q

            dns_st = get_dns_fallback_status()
            if dns_st["blocked"] and not dns_alert_sent:
                dns_alert_sent = True
                if load_lang() == "en":
                    send_desktop_notification(
                        "NetGuard DNS Warning (Port 853 blocked?)",
                        "Encrypted Quad9 DoT is not responding. Open http://127.0.0.1:8765 to decide whether to enable Fallback DNS."
                    )
                else:
                    send_desktop_notification(
                        "NetGuard DNS-varning (Port 853 blockerad?)",
                        "Krypterad Quad9 DoT svarar inte. Öppna http://127.0.0.1:8765 för att välja om du vill aktivera Fallback-DNS."
                    )
            elif not dns_st["blocked"]:
                dns_alert_sent = False

            raw = run_cmd(["journalctl", "-k", "-n", "30", "--no-pager", "-o", "short-iso"])
            for line in reversed(raw.splitlines()):
                if "[NETGUARD-THREAT-OUT]" in line:
                    if line != last_out_alert:
                        last_out_alert = line
                        dst_m = re.search(r"DST=([^\s]+)", line)
                        dst = dst_m.group(1) if dst_m else "okänd IP"
                        send_desktop_notification(
                            "NetGuard blockerade utgående hot!",
                            f"Utgående anslutning till rapporterad hot-IP ({dst}) stoppades.\nGranska eller vitlista i http://127.0.0.1:8765"
                        )
                    break
        except Exception:
            pass

HTML_TEMPLATE = """<!DOCTYPE html>
<html lang="sv">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>NetGuard UI v5.5.2 — Modulära Tiles & Geoblock</title>
<style>
  :root {
    --bg: #0d1117; --card: #161b22; --border: #30363d;
    --text: #e6edf3; --muted: #8b949e; --accent: #58a6ff;
    --danger: #f85149; --warn: #d29922; --ok: #3fb950;
  }
  * { box-sizing: border-box; font-family: system-ui, -apple-system, sans-serif; }
  body { margin: 0; background: var(--bg); color: var(--text); padding: 20px; }
  header { display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid var(--border); padding-bottom: 14px; margin-bottom: 18px; flex-wrap: wrap; gap: 10px; }
  h1 { margin: 0; font-size: 1.4rem; display: flex; align-items: center; gap: 10px; }
  .badge-live { background: rgba(63,185,80,0.15); color: var(--ok); border: 1px solid var(--ok); padding: 2px 10px; border-radius: 999px; font-size: 0.75rem; }

  /* Modulärt Tiles-rutnät (3, 4 eller 6 lika stora boxar i rad) */
  .tile-grid { display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: 12px; align-items: stretch; }
  .tile-grid.cols-3 { grid-template-columns: repeat(3, minmax(0, 1fr)); }
  .tile-grid.cols-4 { grid-template-columns: repeat(4, minmax(0, 1fr)); }
  .tile-grid.cols-6 { grid-template-columns: repeat(6, minmax(0, 1fr)); gap: 10px; }
  .tile {
    background: var(--card); border: 1px solid var(--border); border-radius: 10px;
    padding: 14px; position: relative; display: flex; flex-direction: column;
    min-height: 320px; max-height: 480px; overflow: hidden; transition: border-color 0.15s ease, opacity 0.15s ease;
  }
  .tile-grid.cols-6 .tile { padding: 10px; min-height: 290px; max-height: 420px; font-size: 0.9em; }
  .tile-body { flex: 1; min-height: 0; overflow-y: auto; overflow-x: auto; padding-right: 2px; }
  .tile.span-1 { grid-column: span 1; }
  .tile.span-2 { grid-column: span 2; }
  .tile.span-3 { grid-column: span 3; }
  .tile.span-4 { grid-column: span 4; }
  .tile.span-5 { grid-column: span 5; }
  .tile.span-6 { grid-column: span 6; }
  .tile.hidden-tile { display: none; }
  body.edit-mode .tile { border: 1px dashed var(--accent); cursor: grab; }
  .tile.dragging { opacity: 0.35; cursor: grabbing; }
  .tile.drag-over { border: 2px solid var(--ok) !important; box-shadow: 0 0 0 2px rgba(63,185,80,0.25); }
  .col-switcher { display: inline-flex; gap: 4px; background: #161b22; border: 1px solid var(--border); padding: 3px; border-radius: 7px; }
  @media (max-width: 1280px) {
    .tile-grid.cols-6 { grid-template-columns: repeat(3, minmax(0, 1fr)); }
    .tile-grid.cols-4 { grid-template-columns: repeat(2, minmax(0, 1fr)); }
  }
  @media (max-width: 900px) {
    .tile-grid.cols-3, .tile-grid.cols-4, .tile-grid.cols-6 { grid-template-columns: repeat(2, minmax(0, 1fr)); }
    .tile.span-3, .tile.span-4, .tile.span-5, .tile.span-6 { grid-column: span 2; }
  }
  @media (max-width: 640px) {
    .tile-grid.cols-3, .tile-grid.cols-4, .tile-grid.cols-6 { grid-template-columns: 1fr; }
    .tile.span-1, .tile.span-2, .tile.span-3, .tile.span-4, .tile.span-5, .tile.span-6 { grid-column: span 1; }
  }

  .tile-controls { display: none; justify-content: space-between; align-items: center; background: #0d1117; border: 1px solid var(--border); border-radius: 6px; padding: 5px 8px; margin-bottom: 10px; font-size: 0.75rem; gap: 6px; flex-wrap: wrap; }
  body.edit-mode .tile-controls { display: flex; }
  .customize-bar { display: none; background: #121820; border: 1px solid var(--accent); border-radius: 10px; padding: 14px; margin-bottom: 16px; }
  body.edit-mode .customize-bar { display: block; }
  .tile-toggle-list { display: flex; flex-wrap: wrap; gap: 8px; margin-top: 10px; }
  .tile-toggle-btn { background: #21262d; color: var(--muted); border: 1px solid var(--border); padding: 4px 10px; border-radius: 6px; font-size: 0.78rem; cursor: pointer; }
  .tile-toggle-btn.on { background: rgba(88,166,255,0.16); color: var(--text); border-color: var(--accent); }

  /* Live Tiles (Nyckeltal) */
  .live-tiles { display: grid; grid-template-columns: repeat(auto-fit, minmax(160px, 1fr)); gap: 12px; }
  .live-tile { background: #0d1117; border: 1px solid var(--border); border-top: 3px solid var(--accent); border-radius: 8px; padding: 12px; }
  .live-tile.lt-ok { border-top-color: var(--ok); }
  .live-tile.lt-danger { border-top-color: var(--danger); }
  .live-tile.lt-warn { border-top-color: var(--warn); }
  .stat-title { color: var(--muted); font-size: 0.74rem; text-transform: uppercase; letter-spacing: 0.04em; }
  .stat-val { font-size: 1.48rem; font-weight: 700; margin-top: 5px; }
  .stat-sub { font-size: 0.75rem; color: var(--muted); margin-top: 2px; }

  table { width: 100%; border-collapse: collapse; font-size: 0.78rem; table-layout: auto; }
  th, td { text-align: left; padding: 5px 5px; border-bottom: 1px solid var(--border); vertical-align: top; overflow-wrap: anywhere; }
  .reason-clip { display: block; max-width: 155px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; cursor: help; }
  .org-clip { display: block; max-width: 130px; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
  th { color: var(--muted); font-weight: 600; }
  .tag { padding: 2px 7px; border-radius: 4px; font-size: 0.72rem; font-weight: 600; white-space: nowrap; display: inline-block; }
  .tag-threat, .tag-danger { background: rgba(248,81,73,0.2); color: #ff7b72; }
  .tag-geo, .tag-warn { background: rgba(210,153,34,0.2); color: #e3b341; }
  .tag-ufw, .tag-info { background: rgba(88,166,255,0.15); color: #79c0ff; }
  .tag-ok { background: rgba(63,185,80,0.18); color: #56d364; }
  .tag-manual { background: rgba(163,113,247,0.2); color: #d2a8ff; }
  .status-ok { color: var(--ok); font-weight: 600; }
  .status-off { color: var(--muted); }
  input[type=text], select { background: var(--bg); border: 1px solid var(--border); color: var(--text); padding: 7px 10px; border-radius: 6px; width: 100%; margin-bottom: 8px; font-size: 0.84rem; }
  button { cursor: pointer; border: none; border-radius: 6px; padding: 6px 11px; font-weight: 600; font-size: 0.8rem; }
  .btn-primary { background: var(--accent); color: #0d1117; }
  .btn-danger { background: var(--danger); color: #fff; }
  .btn-ok { background: var(--ok); color: #0d1117; }
  .btn-warn { background: var(--warn); color: #0d1117; }
  .btn-sm { padding: 3px 7px; font-size: 0.73rem; background: #21262d; color: var(--text); border: 1px solid var(--border); }
  .btn-sm:hover, .btn-sm.active { border-color: var(--accent); color: var(--accent); }
  .mono { font-family: ui-monospace, SFMono-Regular, Menlo, monospace; }
  .sub-meta { font-size: 0.73rem; color: var(--muted); margin-top: 2px; }
  .scroll-box { overflow-x: auto; }
  .pill-list { display: flex; flex-wrap: wrap; gap: 6px; margin-top: 8px; }
  .pill { background: #21262d; border: 1px solid var(--border); padding: 3px 8px; border-radius: 4px; font-size: 0.76rem; display: flex; align-items: center; gap: 6px; }
  .advisor-item { border-left: 4px solid var(--accent); background: #0d1117; padding: 10px 12px; border-radius: 4px; margin-bottom: 10px; }
  .advisor-danger { border-left-color: var(--danger); }
  .advisor-warn { border-left-color: var(--warn); }
  .advisor-ok { border-left-color: var(--ok); }
  .cmd-box { background: #161b22; border: 1px solid var(--border); padding: 6px 8px; border-radius: 4px; font-size: 0.74rem; margin-top: 6px; display: flex; justify-content: space-between; align-items: center; gap: 8px; }
  .chart-header { display: flex; justify-content: space-between; align-items: baseline; flex-wrap: wrap; gap: 10px; margin-bottom: 10px; }
  .legend { display: flex; gap: 12px; font-size: 0.79rem; flex-wrap: wrap; align-items: center; }
  .dot { display: inline-block; width: 9px; height: 9px; border-radius: 50%; margin-right: 5px; }
  .map-dot { cursor: pointer; }
  .map-dot:hover { stroke: #ffffff; stroke-width: 2; }
  .modal-bg { display:none; position:fixed; inset:0; background:rgba(0,0,0,0.78); z-index:99; align-items:center; justify-content:center; padding: 20px; }
  .modal { background: var(--card); border: 1px solid var(--border); border-radius: 10px; max-width: 700px; width: 100%; padding: 20px; max-height: 88vh; overflow-y: auto; }
  .summary-box { padding: 12px; border-radius: 6px; margin: 12px 0; font-size: 0.88rem; line-height: 1.45; border-left: 4px solid var(--accent); background: #0d1117; }
  .summary-danger { border-left-color: var(--danger); background: rgba(248,81,73,0.08); }
  .summary-warn { border-left-color: var(--warn); background: rgba(210,153,34,0.08); }
  .summary-ok { border-left-color: var(--ok); background: rgba(63,185,80,0.08); }
  .kv-grid { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; margin-bottom: 12px; font-size: 0.84rem; }
  .kv-item { background: var(--bg); border: 1px solid var(--border); padding: 8px 10px; border-radius: 6px; }
  pre { background: var(--bg); border: 1px solid var(--border); padding: 10px; border-radius: 6px; overflow-x: auto; font-size: 0.77rem; white-space: pre-wrap; }
  .tile.tut-highlight { border: 2px solid var(--ok) !important; box-shadow: 0 0 0 4px rgba(63,185,80,0.28); z-index: 5; }
</style>
</head>
<body>
<header>
  <h1>🛡️ NetGuard UI v5.5.2 <span class="badge-live">127.0.0.1 • TILES</span></h1>
  <div style="display:flex; align-items:center; gap:10px; flex-wrap:wrap;">
    <span style="color: var(--muted); font-size: 0.82rem;"><span data-i18n="updated">Uppdaterad</span>: <span id="last-upd">-</span></span>
    <div class="col-switcher" title="Språk / Language">
      <button class="btn-sm" data-action="set-lang" data-lang="sv">🇸🇪 SV</button>
      <button class="btn-sm" data-action="set-lang" data-lang="en">🇬🇧 EN</button>
    </div>
    <div class="col-switcher" title="Antal boxar per rad / Tiles per row">
      <button class="btn-sm" data-action="set-cols" data-cols="3" data-i18n="col3">3 i rad</button>
      <button class="btn-sm" data-action="set-cols" data-cols="4" data-i18n="col4">4 i rad</button>
      <button class="btn-sm" data-action="set-cols" data-cols="6" data-i18n="col6">6 i rad</button>
    </div>
    <button class="btn-sm" id="btn-tutorial" data-action="open-tutorial" data-i18n="tut_btn">🎓 Guide</button>
    <button class="btn-sm" id="btn-customize" data-action="toggle-edit" data-i18n="customize_btn">⚙️ Anpassa Tiles</button>
  </div>
</header>

<!-- Anpassningspanel (visas bara i redigeringsläge) -->
<div class="customize-bar" id="customize-bar">
  <div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:10px;">
    <div>
      <strong data-i18n="cust_title">⚙️ Anpassa dina Tiles (sparas lokalt i /var/lib/netguard-ui/layout.json)</strong>
      <div class="sub-meta" data-i18n="cust_desc">Dra och släpp valfri box för att flytta den, använd − / + för att minska eller öka bredden i sida, eller klicka på modulerna nedan för att visa/dölja.</div>
    </div>
    <div style="display:flex; gap:8px; flex-wrap:wrap;">
      <button class="btn-sm" data-action="layout-uniform" data-i18n="btn_uniform">⊞ Alla lika stora (1x)</button>
      <button class="btn-sm" data-action="layout-reset" data-i18n="btn_reset">↺ Återställ standard</button>
      <button class="btn-primary" data-action="toggle-edit" data-i18n="btn_done">✓ Klar</button>
    </div>
  </div>
  <div class="tile-toggle-list" id="tile-toggle-list"></div>
</div>

<!-- Modulärt rutnät med alla Tiles -->
<div class="tile-grid" id="tile-grid">

  <section class="tile span-3" data-tile-id="stats">
    <div class="tile-controls"></div>
    <div class="tile-body">
    <div class="live-tiles">
      <div class="live-tile lt-ok">
        <div class="stat-title" data-i18n="st_data">Data sedan start</div>
        <div class="stat-val" id="st-data-total">-</div>
        <div class="stat-sub" id="st-data-split">Ned: - • Upp: -</div>
      </div>
      <div class="live-tile lt-danger">
        <div class="stat-title">Threat Intel & Blocklist</div>
        <div class="stat-val" id="st-threat">-</div>
        <div class="stat-sub" id="st-threat-sub">IN+UT • Enbart IN</div>
      </div>
      <div class="live-tile lt-warn">
        <div class="stat-title" data-i18n="st_geo">Geoblockering</div>
        <div class="stat-val" id="st-geo">-</div>
        <div class="stat-sub" id="st-geo-sub">Valda länder</div>
      </div>
      <div class="live-tile">
        <div class="stat-title" data-i18n="st_conn">Aktiva Anslutningar</div>
        <div class="stat-val" id="st-conn">-</div>
        <div class="stat-sub">Pågående just nu</div>
      </div>
      <div class="live-tile lt-danger">
        <div class="stat-title" data-i18n="st_quar">ClamAV Karantän</div>
        <div class="stat-val" id="st-quar">-</div>
        <div class="stat-sub">Stoppade filer</div>
      </div>
    </div>
    </div>
  </section>

  <section class="tile span-3" data-tile-id="map">
    <div class="tile-controls"></div>
    <div class="tile-body">
    <div class="chart-header">
      <div>
        <h3 style="margin:0;" data-i18n="h_map">🗺️ Trafikkarta (100 % Offline) — Klicka på en plopp</h3>
        <div class="sub-meta">Plottar publika IP-adresser med lokal GeoIP (<span id="map-count">0</span> punkter). Håll över en punkt för att se bedömning & orsak.</div>
      </div>
      <div class="legend">
        <span><span class="dot" style="background:#3fb950;"></span>Aktiv/Bra</span>
        <span><span class="dot" style="background:#f85149;"></span>Hot</span>
        <span><span class="dot" style="background:#d29922;"></span>Geo/Blocklist</span>
        <span><span class="dot" style="background:#58a6ff;"></span>UFW</span>
        <div style="display:flex; gap:4px;">
          <button class="btn-sm active" data-action="map-filter" data-filter="all">Alla</button>
          <button class="btn-sm" data-action="map-filter" data-filter="active">Aktiva</button>
          <button class="btn-sm" data-action="map-filter" data-filter="blocked">Blockerade</button>
        </div>
      </div>
    </div>
    <svg id="world-map" viewBox="0 0 1000 500" style="width:100%; max-height:380px; background:#0b0f14; border:1px solid var(--border); border-radius:6px; display:block;">
      <line x1="0" y1="250" x2="1000" y2="250" stroke="#161d26" stroke-width="1" stroke-dasharray="4,4"/>
      <line x1="500" y1="0" x2="500" y2="500" stroke="#161d26" stroke-width="1" stroke-dasharray="4,4"/>
      <path d="M 33.3,66.7 L 50.0,55.6 L 111.1,55.6 L 152.8,55.6 L 236.1,55.6 L 277.8,75.0 L 319.4,83.3 L 347.2,105.6 L 333.3,122.2 L 313.9,125.0 L 305.6,133.3 L 291.7,152.8 L 275.0,180.6 L 269.4,166.7 L 250.0,169.4 L 230.6,177.8 L 230.6,197.2 L 258.3,191.7 L 269.4,222.2 L 283.3,227.8 L 263.9,219.4 L 241.7,208.3 L 208.3,194.4 L 194.4,183.3 L 175.0,161.1 L 155.6,133.3 L 152.8,113.9 L 122.2,88.9 L 77.8,83.3 L 41.7,80.6 Z" fill="#1b222c" stroke="#30363d" stroke-width="0.8"/>
    <path d="M 377.8,83.3 L 355.6,72.2 L 344.4,44.4 L 388.9,22.2 L 450.0,25.0 L 444.4,55.6 L 402.8,69.4 Z" fill="#1b222c" stroke="#30363d" stroke-width="0.8"/>
    <path d="M 283.3,225.0 L 300.0,216.7 L 330.6,222.2 L 361.1,247.2 L 402.8,266.7 L 394.4,288.9 L 386.1,311.1 L 366.7,327.8 L 350.0,344.4 L 327.8,361.1 L 313.9,402.8 L 297.2,394.4 L 297.2,355.6 L 302.8,300.0 L 275.0,263.9 L 280.6,244.4 Z" fill="#1b222c" stroke="#30363d" stroke-width="0.8"/>
    <path d="M 475.0,147.2 L 475.0,130.6 L 494.4,130.6 L 488.9,116.7 L 505.6,108.3 L 522.2,100.0 L 522.2,88.9 L 527.8,88.9 L 533.3,94.4 L 527.8,97.2 L 513.9,83.3 L 522.2,75.0 L 541.7,58.3 L 577.8,52.8 L 586.1,55.6 L 569.4,69.4 L 558.3,83.3 L 577.8,83.3 L 566.7,91.7 L 552.8,100.0 L 538.9,100.0 L 555.6,97.2 L 577.8,83.3 L 611.1,66.7 L 652.8,61.1 L 666.7,83.3 L 633.3,119.4 L 611.1,127.8 L 583.3,122.2 L 577.8,136.1 L 563.9,147.2 L 552.8,138.9 L 544.4,144.4 L 533.3,133.3 L 522.2,127.8 L 508.3,130.6 L 494.4,147.2 L 483.3,150.0 Z" fill="#1b222c" stroke="#30363d" stroke-width="0.8"/>
    <path d="M 483.3,111.1 L 486.1,97.2 L 483.3,88.9 L 494.4,88.9 L 502.8,102.8 L 502.8,108.3 Z" fill="#1b222c" stroke="#30363d" stroke-width="0.8"/>
    <path d="M 472.2,105.6 L 475.0,97.2 L 483.3,97.2 L 483.3,105.6 Z" fill="#1b222c" stroke="#30363d" stroke-width="0.8"/>
    <path d="M 433.3,72.2 L 438.9,66.7 L 461.1,66.7 L 461.1,72.2 Z" fill="#1b222c" stroke="#30363d" stroke-width="0.8"/>
    <path d="M 452.8,208.3 L 463.9,172.2 L 483.3,150.0 L 527.8,147.2 L 533.3,158.3 L 569.4,161.1 L 591.7,163.9 L 608.3,188.9 L 619.4,216.7 L 641.7,219.4 L 613.9,255.6 L 611.1,291.7 L 597.2,322.2 L 577.8,341.7 L 550.0,347.2 L 541.7,322.2 L 533.3,294.4 L 533.3,266.7 L 525.0,238.9 L 505.6,233.3 L 477.8,236.1 L 458.3,219.4 Z" fill="#1b222c" stroke="#30363d" stroke-width="0.8"/>
    <path d="M 622.2,319.4 L 622.2,294.4 L 636.1,283.3 L 638.9,300.0 L 630.6,319.4 Z" fill="#1b222c" stroke="#30363d" stroke-width="0.8"/>
    <path d="M 575.0,136.1 L 600.0,147.2 L 597.2,163.9 L 622.2,213.9 L 652.8,188.9 L 663.9,180.6 L 686.1,180.6 L 702.8,197.2 L 713.9,227.8 L 722.2,211.1 L 744.4,188.9 L 761.1,200.0 L 772.2,211.1 L 786.1,247.2 L 791.7,222.2 L 802.8,213.9 L 800.0,191.7 L 816.7,188.9 L 836.1,180.6 L 838.9,163.9 L 827.8,144.4 L 847.2,138.9 L 858.3,152.8 L 863.9,130.6 L 891.7,102.8 L 888.9,83.3 L 944.4,83.3 L 972.2,66.7 L 994.4,66.7 L 944.4,55.6 L 861.1,50.0 L 791.7,38.9 L 722.2,47.2 L 666.7,58.3 L 652.8,61.1 L 666.7,83.3 L 633.3,119.4 L 611.1,127.8 L 613.9,136.1 Z" fill="#1b222c" stroke="#30363d" stroke-width="0.8"/>
    <path d="M 861.1,163.9 L 866.7,155.6 L 880.6,152.8 L 891.7,144.4 L 902.8,130.6 L 891.7,125.0 L 886.1,138.9 L 875.0,150.0 L 861.1,158.3 Z" fill="#1b222c" stroke="#30363d" stroke-width="0.8"/>
    <path d="M 766.7,236.1 L 791.7,266.7 L 794.4,269.4 L 777.8,247.2 Z" fill="#1b222c" stroke="#30363d" stroke-width="0.8"/>
    <path d="M 794.4,266.7 L 819.4,272.2 L 816.7,275.0 L 794.4,269.4 Z" fill="#1b222c" stroke="#30363d" stroke-width="0.8"/>
    <path d="M 805.6,247.2 L 827.8,236.1 L 825.0,258.3 L 805.6,258.3 Z" fill="#1b222c" stroke="#30363d" stroke-width="0.8"/>
    <path d="M 833.3,200.0 L 841.7,211.1 L 850.0,230.6 L 838.9,230.6 L 833.3,211.1 Z" fill="#1b222c" stroke="#30363d" stroke-width="0.8"/>
    <path d="M 816.7,311.1 L 838.9,297.2 L 863.9,283.3 L 877.8,283.3 L 894.4,280.6 L 905.6,302.8 L 925.0,322.2 L 916.7,352.8 L 888.9,355.6 L 863.9,338.9 L 836.1,344.4 L 819.4,344.4 L 813.9,322.2 Z" fill="#1b222c" stroke="#30363d" stroke-width="0.8"/>
    <path d="M 980.6,347.2 L 994.4,355.6 L 986.1,363.9 L 977.8,369.4 L 963.9,377.8 L 972.2,366.7 L 983.3,358.3 Z" fill="#1b222c" stroke="#30363d" stroke-width="0.8"/>
      <g id="map-points"></g>
    </svg>
    </div>
  </section>

  <section class="tile span-2" data-tile-id="traffic">
    <div class="tile-controls"></div>
    <div class="tile-body">
    <div class="chart-header">
      <div>
        <h3 style="margin:0;" data-i18n="h_traffic">📊 Dataanvändning i realtid (5 min)</h3>
        <div class="sub-meta">Fysiska kort inkl. VPN (<span id="tr-ifaces" class="mono">-</span>)</div>
      </div>
      <div class="legend">
        <span><span class="dot" style="background:var(--ok);"></span>Ned: <strong id="tr-rx-now">-</strong></span>
        <span><span class="dot" style="background:var(--accent);"></span>Upp: <strong id="tr-tx-now">-</strong></span>
      </div>
    </div>
    <svg id="traffic-svg" viewBox="0 0 900 175" style="width:100%; height:175px; background:#0d1117; border:1px solid var(--border); border-radius:6px; display:block;"></svg>
    </div>
  </section>

  <section class="tile span-1" data-tile-id="geoblock">
    <div class="tile-controls"></div>
    <div class="tile-body">
    <h3 style="margin-top:0; margin-bottom:6px;" data-i18n="h_geo">🌍 Geoblockering (Rullista)</h3>
    <div class="sub-meta" style="margin-bottom:10px;">Välj länder vars IP-serier ska blockeras i brandväggen. Sverige (SE) är spärrat för att undvika självlåsning.</div>
    <select id="geo-select"></select>
    <div style="display:flex; gap:8px; align-items:center;">
      <button class="btn-warn" id="btn-geo-add" data-action="geo-add" data-i18n="btn_geo_add">+ Lägg till land</button>
      <span id="geo-msg" class="sub-meta" style="margin:0;"></span>
    </div>
    <div style="margin-top:12px;">
      <div class="stat-title">Aktiva geoblockerade länder:</div>
      <div class="pill-list" id="geo-active-list"></div>
    </div>
    </div>
  </section>

  <section class="tile span-3" data-tile-id="components">
    <div class="tile-controls"></div>
    <div class="tile-body">
    <div class="chart-header">
      <div>
        <h3 style="margin:0;" data-i18n="h_comp">✅ Aktiva skydd på datorn & senaste uppdatering</h3>
        <div class="sub-meta">Terminalkommando: <span class="mono" style="color:var(--text);">sudo ubuntu_security update</span></div>
      </div>
      <div style="display:flex; align-items:center; gap:10px;">
        <span id="upd-msg" style="font-size:0.78rem; color:var(--muted);"></span>
        <button class="btn-primary" id="btn-upd-all" data-action="update-all">🔄 Uppdatera alla listor nu</button>
      </div>
    </div>
    <div class="scroll-box" >
      <table>
        <thead><tr><th>Skydd / Lista</th><th>Status</th><th>Vad som är aktivt</th><th>Senast uppdaterad</th></tr></thead>
        <tbody id="tbl-components"><tr><td colspan="4" style="color:var(--muted);">Läser skyddsstatus...</td></tr></tbody>
      </table>
    </div>
    </div>
  </section>

  <section class="tile span-2" data-tile-id="advisor">
    <div class="tile-controls"></div>
    <div class="tile-body">
    <h3 style="margin-top:0;" data-i18n="h_adv">💡 Threat Advisor — Förslag & varför de flaggades</h3>
    <div id="advisor-box"><div style="color:var(--muted);">Analyserar brandvägg och tjänster...</div></div>
    </div>
  </section>

  <section class="tile span-1" data-tile-id="ipcontrol">
    <div class="tile-controls"></div>
    <div class="tile-body">
    <h3 style="margin-top:0;" data-i18n="h_ip">🛡️ Snabblockera / Vitlista / Granska IP</h3>
    <input type="text" id="ip-input" placeholder="t.ex. 185.220.101.4 eller 45.33.0.0/24">
    <div style="display:flex; gap:6px; flex-wrap:wrap;">
      <button class="btn-danger" data-action="ip-input-block" data-i18n="btn_block">Blockera IP</button>
      <button class="btn-ok" data-action="ip-input-whitelist" data-i18n="btn_white">Vitlista</button>
      <button class="btn-sm" data-action="ip-input-inspect" data-i18n="btn_inspect">🔍 Granska</button>
    </div>
    <div style="margin-top:12px;">
      <div class="stat-title">Manuellt blockerade:</div>
      <div class="pill-list" id="list-manual"></div>
    </div>
    <div style="margin-top:10px;">
      <div class="stat-title">Vitlistade IP-adresser:</div>
      <div class="pill-list" id="list-white"></div>
    </div>
    </div>
  </section>

  <section class="tile span-2" data-tile-id="conns">
    <div class="tile-controls"></div>
    <div class="tile-body">
    <h3 style="margin-top:0;" data-i18n="h_conns">🌐 Aktiva etablerade anslutningar — Bedömning & källinfo</h3>
    <div class="scroll-box" >
      <table>
        <thead><tr><th>Program</th><th>Fjärr-IP & Operatör</th><th>Land</th><th>Bedömning (Varför)</th><th>Port</th><th></th></tr></thead>
        <tbody id="tbl-conns"></tbody>
      </table>
    </div>
    </div>
  </section>

  <section class="tile span-1" data-tile-id="clamav">
    <div class="tile-controls"></div>
    <div class="tile-body">
    <h3 style="margin-top:0;" data-i18n="h_clam">🦠 ClamAV (Lättviktigt läge)</h3>
    <table>
      <tbody>
        <tr><td>Körläge</td><td id="av-mode" class="status-ok">-</td></tr>
        <tr><td>Daglig skanning</td><td id="av-timer">-</td></tr>
        <tr><td>Nedladdningsvakt</td><td id="av-dlwatch">-</td></tr>
        <tr><td>Signaturer (freshclam)</td><td id="av-fresh">-</td></tr>
        <tr><td>Senaste logg</td><td class="mono" style="font-size:0.73rem;" id="av-log">-</td></tr>
      </tbody>
    </table>
    </div>
  </section>

  <section class="tile span-2" data-tile-id="events">
    <div class="tile-controls"></div>
    <div class="tile-body">
    <h3 style="margin-top:0;" data-i18n="h_events">🚫 Blockerade paket — Exakt orsak & källista</h3>
    <div class="scroll-box">
      <table>
        <thead><tr><th>Tid</th><th>Orsak / Källa</th><th>IP & Operatör</th><th>Land</th><th>Port</th><th></th></tr></thead>
        <tbody id="tbl-events"><tr><td colspan="6" style="color:var(--muted);">Laddar brandväggshändelser...</td></tr></tbody>
      </table>
    </div>
    </div>
  </section>

  <section class="tile span-1" data-tile-id="top_ip">
    <div class="tile-controls"></div>
    <div class="tile-body">
    <h3 style="margin-top:0;" data-i18n="h_topip">🎯 Topp blockerade IP-adresser</h3>
    <table>
      <thead><tr><th>IP / Land / Operatör</th><th>Träffar</th><th></th></tr></thead>
      <tbody id="tbl-top-ip"></tbody>
    </table>
    </div>
  </section>

  <section class="tile span-2" data-tile-id="quarantine">
    <div class="tile-controls"></div>
    <div class="tile-body">
    <h3 style="margin-top:0;" data-i18n="h_quar">☣️ ClamAV Karantän — Granska eller godkänn risk</h3>
    <div id="last-scan-box" style="background:#0d1117; border:1px solid var(--border); border-radius:6px; padding:8px 10px; margin-bottom:10px; font-size:0.8rem;">
      <span style="color:var(--muted);" data-i18n="lbl_last_scan_none">Ingen nedladdad fil genomsökt ännu.</span>
    </div>
    <div class="sub-meta" style="margin-bottom:8px;">
      "Godkänn risk & återställ" lägger filens SHA256-hash i <span class="mono">netguard_accepted.sfp</span> och flyttar tillbaka den till <span class="mono" id="dl-dir">-</span>.
    </div>
    <table>
      <thead><tr><th>Filnamn</th><th>Tid</th><th>Storlek</th><th>Åtgärd</th></tr></thead>
      <tbody id="tbl-quarantine"><tr><td colspan="4" style="color:var(--muted);">Inga filer i karantän.</td></tr></tbody>
    </table>
    </div>
  </section>

  <section class="tile span-1" data-tile-id="top_port">
    <div class="tile-controls"></div>
    <div class="tile-body">
    <h3 style="margin-top:0;" data-i18n="h_topport">🔌 Mest attackerade portar</h3>
    <table>
      <thead><tr><th>Port & Vad den gör</th><th>Träffar</th></tr></thead>
      <tbody id="tbl-top-port"></tbody>
    </table>
    </div>
  </section>

  <section class="tile span-1" data-tile-id="selftest">
    <div class="tile-controls"></div>
    <div class="tile-body">
    <h3 style="margin-top:0; margin-bottom:6px;" data-i18n="h_selftest">🧪 Självtest & Quad9-lås</h3>
    <div class="sub-meta" id="q9-lock-detail" style="margin-bottom:6px;">Kontrollerar DHCP-DNS...</div>
    <div class="sub-meta" id="dns-fb-detail" style="margin-bottom:6px;">Kontrollerar DNS-over-TLS...</div>
    <div class="sub-meta" id="doh-lock-detail" style="margin-bottom:8px;">Kontrollerar webbläsar-DoH...</div>
    <div style="display:flex; gap:6px; flex-wrap:wrap; margin-bottom:10px;">
      <button class="btn-primary" id="btn-q9-lock" data-action="toggle-quad9">🔒 Tvinga Quad9</button>
      <button class="btn-primary" id="btn-doh-lock" data-action="toggle-browser-doh">🛡️ Spärra Webbläsar-DoH</button>
      <button class="btn-sm" id="btn-dns-fb" data-action="toggle-dns-fb">⚠️ Aktivera Fallback-DNS</button>
      <button class="btn-ok" id="btn-selftest" data-action="run-selftest" data-i18n="btn_selftest">▶ Kör självtest</button>
    </div>
    <div id="selftest-results" class="sub-meta" data-i18n="selftest_hint">Klicka på "Kör självtest" för att verifiera alla skyddslager ofarligt.</div>
    </div>
  </section>

</div>

<!-- Interaktiv Tutorial / Guide -->
<div class="modal-bg" id="tutorial-modal">
  <div class="modal" style="max-width:620px;">
    <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:10px;">
      <h3 style="margin:0;" id="tut-title">🎓 NetGuard Guide</h3>
      <span class="badge-live" id="tut-step-badge">1 / 7</span>
    </div>
    <div id="tut-body" style="font-size:0.9rem; line-height:1.55; margin-bottom:16px;"></div>
    <div style="display:flex; justify-content:space-between; align-items:center; gap:8px; flex-wrap:wrap; border-top:1px solid var(--border); padding-top:12px;">
      <button class="btn-sm" data-action="tut-close" id="tut-close-btn">Stäng</button>
      <div style="display:flex; gap:8px;">
        <button class="btn-sm" data-action="tut-prev" id="tut-prev-btn">← Föregående</button>
        <button class="btn-primary" data-action="tut-next" id="tut-next-btn">Nästa →</button>
      </div>
    </div>
  </div>
</div>

<!-- Modal för lättförståelig Djupgranskning av IP -->
<div class="modal-bg" id="inspect-modal">
  <div class="modal">
    <div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:10px;">
      <h3 style="margin:0;">🔍 IP-profil: <span id="m-ip" class="mono"></span></h3>
      <button class="btn-sm" data-action="close-modal">Stäng</button>
    </div>
    <div id="m-body">Hämtar land, operatör, värdnamn och Whois lokalt...</div>
  </div>
</div>

<script nonce="__CSP_NONCE__">
const API_TOKEN = "__API_TOKEN__";
let CURRENT_LANG = "__INITIAL_LANG__";

const I18N = {
  sv: {
    updated: "Uppdaterad", col3: "3 i rad", col4: "4 i rad", col6: "6 i rad",
    tut_btn: "🎓 Guide", customize_btn: "⚙️ Anpassa Tiles",
    cust_title: "⚙️ Anpassa dina Tiles (sparas lokalt i /var/lib/netguard-ui/layout.json)",
    cust_desc: "Dra och släpp valfri box för att flytta den, använd − / + för att minska eller öka bredden i sida, eller klicka på modulerna nedan för att visa/dölja.",
    btn_uniform: "⊞ Alla lika stora (1x)", btn_reset: "↺ Återställ standard", btn_done: "✓ Klar",
    st_data: "Data sedan start", st_geo: "Geoblockering", st_conn: "Aktiva Anslutningar", st_quar: "ClamAV Karantän",
    h_map: "🗺️ Trafikkarta (100 % Offline) — Klicka på en plopp",
    h_traffic: "📊 Dataanvändning i realtid (5 min)",
    h_geo: "🌍 Geoblockering (Rullista)", btn_geo_add: "+ Lägg till land",
    h_comp: "✅ Aktiva skydd på datorn & senaste uppdatering",
    h_adv: "💡 Threat Advisor — Förslag & varför de flaggades",
    h_ip: "🛡️ Snabblockera / Vitlista / Granska IP",
    btn_block: "Blockera IP", btn_white: "Vitlista", btn_inspect: "🔍 Granska",
    h_conns: "🌐 Aktiva etablerade anslutningar — Bedömning & källinfo",
    h_clam: "🦠 ClamAV (Lättviktigt läge)",
    h_events: "🚫 Blockerade paket — Exakt orsak & källista",
    h_topip: "🎯 Topp blockerade IP-adresser",
    h_quar: "☣️ ClamAV Karantän — Granska eller godkänn risk",
    h_topport: "🔌 Mest attackerade portar",
    h_selftest: "🧪 Självtest & Quad9-lås",
    btn_selftest: "▶ Kör självtest",
    selftest_hint: "Klicka på 'Kör självtest' för att verifiera alla skyddslager ofarligt.",
    btn_q9_force: "🔒 Tvinga Quad9", btn_q9_allow: "🔓 Tillåt DHCP-DNS",
    btn_upd_ready: "🔄 Uppdatera alla listor nu", btn_upd_busy: "⏳ Uppdaterar listor...",
    lbl_inspect: "Granska", lbl_copy: "Kopiera", lbl_delete: "Radera", lbl_restore: "Godkänn risk & återställ",
    lbl_active: "Aktiv", lbl_inactive: "Inaktiv", lbl_none: "Inga", lbl_down: "Ned", lbl_up: "Upp",
    lbl_no_q: "Inga filer i karantän.", lbl_no_conn: "Inga aktiva anslutningar just nu.", lbl_no_ev: "Inga blockerade paket loggade ännu.",
    lbl_last_scan_none: "Ingen nedladdad fil genomsökt ännu.", lbl_last_scan: "Senast genomsökt:",
    lbl_scan_clean: "✓ Ren", lbl_scan_threat: "⚠️ Hot — flyttad till karantän", lbl_scan_error: "⚠️ Fel vid skanning",
    tiles: {
      stats: "Nyckeltal (Live Tiles)", map: "Trafikkarta (Offline)", traffic: "Dataanvändning i realtid",
      geoblock: "Geoblockering (Rullista)", components: "Aktiva skydd & uppdatering", advisor: "Threat Advisor",
      ipcontrol: "Snabblockera / Vitlista IP", conns: "Aktiva anslutningar", clamav: "ClamAV (Lättviktigt läge)",
      events: "Blockerade paket", top_ip: "Topp blockerade IP-adresser", quarantine: "ClamAV Karantän",
      top_port: "Mest attackerade portar", selftest: "Självtest & Quad9-lås"
    }
  },
  en: {
    updated: "Updated", col3: "3 / row", col4: "4 / row", col6: "6 / row",
    tut_btn: "🎓 Tutorial", customize_btn: "⚙️ Customize Tiles",
    cust_title: "⚙️ Customize Your Tiles (saved locally in /var/lib/netguard-ui/layout.json)",
    cust_desc: "Drag and drop any tile to reorder, use − / + to shrink or expand horizontally, or toggle modules below to show/hide.",
    btn_uniform: "⊞ Equal size (1x)", btn_reset: "↺ Reset default", btn_done: "✓ Done",
    st_data: "Data Since Boot", st_geo: "Geoblocking", st_conn: "Active Connections", st_quar: "ClamAV Quarantine",
    h_map: "🗺️ Traffic Map (100% Offline) — Click any pin",
    h_traffic: "📊 Real-Time Data Usage (5 min)",
    h_geo: "🌍 Geoblocking (Dropdown)", btn_geo_add: "+ Add Country",
    h_comp: "✅ Active Protections & Last Update",
    h_adv: "💡 Threat Advisor — Actions & Why Flagged",
    h_ip: "🛡️ Quick Block / Whitelist / Inspect IP",
    btn_block: "Block IP", btn_white: "Whitelist", btn_inspect: "🔍 Inspect",
    h_conns: "🌐 Active Established Connections — Verdict & Source",
    h_clam: "🦠 ClamAV (Lightweight Mode)",
    h_events: "🚫 Blocked Packets — Exact Reason & Source List",
    h_topip: "🎯 Top Blocked IP Addresses",
    h_quar: "☣️ ClamAV Quarantine — Review or Approve Risk",
    h_topport: "🔌 Most Attacked Ports",
    h_selftest: "🧪 Self-Test & Quad9 Lock",
    btn_selftest: "▶ Run Self-Test",
    selftest_hint: "Click 'Run Self-Test' to safely verify all security layers.",
    btn_q9_force: "🔒 Force Quad9", btn_q9_allow: "🔓 Allow DHCP-DNS",
    btn_upd_ready: "🔄 Update all lists now", btn_upd_busy: "⏳ Updating lists...",
    lbl_inspect: "Inspect", lbl_copy: "Copy", lbl_delete: "Delete", lbl_restore: "Approve risk & restore",
    lbl_active: "Active", lbl_inactive: "Inactive", lbl_none: "None", lbl_down: "Down", lbl_up: "Up",
    lbl_no_q: "No files in quarantine.", lbl_no_conn: "No active connections right now.", lbl_no_ev: "No blocked packets logged yet.",
    lbl_last_scan_none: "No downloaded file scanned yet.", lbl_last_scan: "Last scanned:",
    lbl_scan_clean: "✓ Clean", lbl_scan_threat: "⚠️ Threat — moved to quarantine", lbl_scan_error: "⚠️ Scan error",
    tiles: {
      stats: "Key Metrics (Live Tiles)", map: "Traffic Map (Offline)", traffic: "Real-Time Data Usage",
      geoblock: "Geoblocking (Dropdown)", components: "Active Protections & Updates", advisor: "Threat Advisor",
      ipcontrol: "Quick Block / Whitelist IP", conns: "Active Connections", clamav: "ClamAV (Lightweight)",
      events: "Blocked Packets", top_ip: "Top Blocked IPs", quarantine: "ClamAV Quarantine",
      top_port: "Most Attacked Ports", selftest: "Self-Test & Quad9 Lock"
    }
  }
};

function tStr(key) {
  return (I18N[CURRENT_LANG] && I18N[CURRENT_LANG][key]) || I18N.sv[key] || key;
}

function tileTitle(item) {
  return (I18N[CURRENT_LANG] && I18N[CURRENT_LANG].tiles && I18N[CURRENT_LANG].tiles[item.id]) || item.title;
}

function applyLang() {
  document.documentElement.lang = CURRENT_LANG;
  document.querySelectorAll('[data-action="set-lang"]').forEach(b => {
    b.classList.toggle("active", b.dataset.lang === CURRENT_LANG);
  });
  document.querySelectorAll("[data-i18n]").forEach(el => {
    const k = el.dataset.i18n;
    if (k && I18N[CURRENT_LANG] && I18N[CURRENT_LANG][k]) {
      el.textContent = I18N[CURRENT_LANG][k];
    }
  });
  const thMap = {
    "Skydd / Lista": "Protection / List", "Vad som är aktivt": "Active Details", "Senast uppdaterad": "Last Updated",
    "Fjärr-IP & Operatör": "Remote IP & ISP", "Land": "Country", "Bedömning (Varför)": "Verdict (Why)",
    "Tid": "Time", "Orsak / Källa": "Reason / Source", "IP & Operatör": "IP & ISP",
    "Filnamn": "Filename", "Storlek": "Size", "Åtgärd": "Action",
    "IP / Land / Operatör": "IP / Country / ISP", "Träffar": "Hits", "Port & Vad den gör": "Port & Purpose",
    "Körläge": "Mode", "Daglig skanning": "Daily scan", "Nedladdningsvakt": "Downloads watcher", "Signaturer (freshclam)": "Signatures (freshclam)", "Senaste logg": "Latest log",
    "Manuellt blockerade:": "Manually blocked:", "Vitlistade IP-adresser:": "Whitelisted IPs:", "Aktiva geoblockerade länder:": "Active geoblocked countries:",
    "Alla": "All", "Aktiva": "Active", "Blockerade": "Blocked", "Stäng": "Close",
    "Pågående just nu": "Active right now", "Stoppade filer": "Blocked files", "Valda länder": "Selected countries",
    "Välj länder vars IP-serier ska blockeras i brandväggen. Sverige (SE) är spärrat för att undvika självlåsning.":
      "Select countries whose IP ranges should be blocked. Sweden (SE) is locked out to prevent self-lockout."
  };
  document.querySelectorAll("th, td, .stat-title, .stat-sub, .sub-meta, button").forEach(el => {
    if (el.children.length > 0) return;
    const txt = el.textContent.trim();
    if (!el.dataset.svOrig) {
      if (thMap[txt]) el.dataset.svOrig = txt;
      else return;
    }
    el.textContent = CURRENT_LANG === "en" ? thMap[el.dataset.svOrig] : el.dataset.svOrig;
  });
}
let MAP_FILTER = "all";
let LAST_MAP_POINTS = [];
let LAYOUT_STATE = __INITIAL_LAYOUT__;
let CURRENT_COLS = (LAYOUT_STATE && LAYOUT_STATE.cols) ? LAYOUT_STATE.cols : 3;
let CURRENT_LAYOUT = (LAYOUT_STATE && Array.isArray(LAYOUT_STATE.tiles)) ? LAYOUT_STATE.tiles : [];
let GEO_CATALOG = __GEO_CATALOG__;
let GEO_CATALOG_INIT = false;

function esc(val) {
  return String(val == null ? "" : val)
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;")
    .replace(/'/g, "&#39;");
}

function formatBytes(bytes) {
  if (bytes >= 1073741824) return (bytes / 1073741824).toFixed(2) + " GB";
  if (bytes >= 1048576) return (bytes / 1048576).toFixed(1) + " MB";
  return (bytes / 1024).toFixed(0) + " KB";
}

function formatRate(kbps) {
  if (kbps >= 1024) return (kbps / 1024).toFixed(2) + " MB/s";
  return kbps.toFixed(1) + " KB/s";
}

function tagClass(cat) {
  if (cat.includes("THREAT")) return "tag tag-threat";
  if (cat.includes("GEO") || cat.includes("BLOCKLIST")) return "tag tag-geo";
  if (cat.includes("MANUELL")) return "tag tag-manual";
  return "tag tag-ufw";
}

function copyText(txt) {
  navigator.clipboard.writeText(txt).catch(() => {});
}

function closeModal() {
  document.getElementById("inspect-modal").style.display = "none";
}

let TUT_INDEX = 0;
const TUT_STEPS = {
  sv: [
    { tile: "stats", title: "1. Välkommen till NetGuard UI", body: "NetGuard körs 100 % lokalt på <strong>127.0.0.1:8765</strong> och är osynlig för ditt Wi-Fi och internet.<br><br>Högst upp kan du när som helst byta språk (🇸🇪/🇬🇧), välja antal rutor i rad (3, 4 eller 6), klicka på <strong>⚙️ Anpassa Tiles</strong> för att dra-och-släppa moduler, eller öppna den här guiden igen." },
    { tile: "map", title: "2. Trafikkarta (100 % Offline)", body: "Kartan plottar aktiva anslutningar (grönt) och blockerade försök (rött/gult/blått) med en lokal GeoIP-databas.<br><br><strong>Tips:</strong> Klicka på valfri punkt på kartan för att se operatör, land, exakt orsak till bedömningen och knappar för att blockera eller vitlista." },
    { tile: "selftest", title: "3. Självtest, Quad9-lås & DoH-spärr", body: "Här verifierar du alla skyddslager ofarligt med ett klick på <strong>▶ Kör självtest</strong>.<br><br>• <strong>Tvinga Quad9:</strong> Ignorerar routerns okrypterade DHCP-DNS.<br>• <strong>Spärra Webbläsar-DoH:</strong> Hindrar Firefox/Chrome/Brave från att gå förbi Quad9 och StevenBlack.<br>• <strong>Fallback-DNS:</strong> Använd bara tillfälligt om ett publikt Wi-Fi blockerar port 853." },
    { tile: "geoblock", title: "4. Dynamisk Geoblockering & IP-kontroll", body: "Välj länder i rullistan för att blockera deras IP-serier i brandväggen (Sverige är spärrat mot självlåsning).<br><br>I rutan <strong>Snabblockera / Vitlista IP</strong> kan du manuellt blockera en IP/CIDR eller vitlista en adress du litar på." },
    { tile: "advisor", title: "5. Threat Advisor & Blockerade paket", body: "<strong>Threat Advisor</strong> lyfter bara fram sådant som kräver din uppmärksamhet (t.ex. karantänerade filer, blockerad utgående trafik eller DNS-problem) med färdiga åtgärdskommandon.<br><br>I <strong>Blockerade paket</strong> ser du exakt vilken lista som stoppade trafiken (Spamhaus, Abuse.ch, Blocklist.de, Geo-block eller UFW)." },
    { tile: "quarantine", title: "6. ClamAV Antivirus & Karantän", body: "ClamAV skannar automatiskt nya filer i din nedladdningsmapp samt hela hemkatalogen en gång per dygn.<br><br>Om en egen fil stoppas av misstag (falsklarm) klickar du på <strong>Godkänn risk & återställ</strong> — då vitlistas filens SHA256-hash och den flyttas tillbaka." },
    { tile: "components", title: "7. Felsökning & Underhåll", body: "Listorna uppdateras automatiskt måndag & torsdag 04:00, eller direkt med knappen <strong>🔄 Uppdatera alla listor nu</strong>.<br><br><strong>Om något krånglar (t.ex. VPN eller DNS):</strong> Öppna terminalen och kör:<br><pre>sudo ubuntu_security doctor</pre>Kommandot kontrollerar nätverk, DNS-krockar (t.ex. Tailscale + WireGuard) och alla tjänster automatiskt." }
  ],
  en: [
    { tile: "stats", title: "1. Welcome to NetGuard UI", body: "NetGuard runs 100% locally on <strong>127.0.0.1:8765</strong> and is invisible to your Wi-Fi and the internet.<br><br>In the top bar you can switch language (🇸🇪/🇬🇧), pick 3/4/6 tiles per row, click <strong>⚙️ Customize Tiles</strong> to drag-and-drop modules, or reopen this tutorial anytime." },
    { tile: "map", title: "2. Traffic Map (100% Offline)", body: "The map plots active connections (green) and blocked packets (red/yellow/blue) using a local GeoIP database.<br><br><strong>Tip:</strong> Click any pin to inspect ISP, country, exact reason for the verdict, and quick Block/Whitelist buttons." },
    { tile: "selftest", title: "3. Self-Test, Quad9 Lock & Browser DoH", body: "Verify all security layers safely with one click on <strong>▶ Run Self-Test</strong>.<br><br>• <strong>Force Quad9:</strong> Ignores your router's unencrypted DHCP-DNS.<br>• <strong>Block Browser DoH:</strong> Prevents Firefox/Chrome/Brave from bypassing Quad9 and StevenBlack.<br>• <strong>Fallback DNS:</strong> Only enable temporarily if a public Wi-Fi blocks port 853." },
    { tile: "geoblock", title: "4. Dynamic Geoblocking & IP Control", body: "Pick countries from the dropdown to block their IP ranges at the firewall level (Sweden is locked out to prevent self-lockout).<br><br>Use <strong>Quick Block / Whitelist IP</strong> to manually block an IP/CIDR or whitelist a trusted address." },
    { tile: "advisor", title: "5. Threat Advisor & Blocked Packets", body: "<strong>Threat Advisor</strong> highlights items that need your attention (quarantined files, blocked outbound threats, or DNS issues) with ready-to-copy commands.<br><br><strong>Blocked Packets</strong> shows the exact list that dropped each packet (Spamhaus, Abuse.ch, Blocklist.de, Geoblock, or UFW)." },
    { tile: "quarantine", title: "6. ClamAV Antivirus & Quarantine", body: "ClamAV automatically scans new files in your Downloads folder and runs a daily home scan.<br><br>If a legitimate file is flagged (false positive), click <strong>Approve risk & restore</strong> to whitelist its SHA256 hash and move it back." },
    { tile: "components", title: "7. Troubleshooting & Maintenance", body: "Lists update automatically every Mon & Thu at 04:00, or anytime via <strong>🔄 Update all lists now</strong>.<br><br><strong>If something breaks (e.g. VPN or DNS):</strong> Run in terminal:<br><pre>sudo ubuntu_security doctor</pre>It automatically checks connectivity, DNS/VPN conflicts (like Tailscale + WireGuard), and all services." }
  ]
};

function clearTutHighlight() {
  document.querySelectorAll(".tile.tut-highlight").forEach(el => el.classList.remove("tut-highlight"));
}

function renderTutorialStep() {
  const steps = TUT_STEPS[CURRENT_LANG] || TUT_STEPS.sv;
  if (TUT_INDEX < 0) TUT_INDEX = 0;
  if (TUT_INDEX >= steps.length) TUT_INDEX = steps.length - 1;
  const s = steps[TUT_INDEX];
  document.getElementById("tut-title").textContent = "🎓 " + s.title;
  document.getElementById("tut-step-badge").textContent = `${TUT_INDEX + 1} / ${steps.length}`;
  document.getElementById("tut-body").innerHTML = s.body;
  document.getElementById("tut-prev-btn").disabled = (TUT_INDEX === 0);
  document.getElementById("tut-prev-btn").textContent = CURRENT_LANG === "en" ? "← Previous" : "← Föregående";
  document.getElementById("tut-close-btn").textContent = CURRENT_LANG === "en" ? "Close" : "Stäng";
  const isLast = (TUT_INDEX === steps.length - 1);
  document.getElementById("tut-next-btn").textContent = isLast
    ? (CURRENT_LANG === "en" ? "✓ Finish" : "✓ Klar")
    : (CURRENT_LANG === "en" ? "Next →" : "Nästa →");

  clearTutHighlight();
  if (s.tile) {
    const el = document.querySelector(`[data-tile-id="${s.tile}"]`);
    if (el && !el.classList.contains("hidden-tile")) {
      el.classList.add("tut-highlight");
      el.scrollIntoView({ behavior: "smooth", block: "center" });
    }
  }
}

function openTutorial() {
  TUT_INDEX = 0;
  document.getElementById("tutorial-modal").style.display = "flex";
  renderTutorialStep();
}

function closeTutorial() {
  document.getElementById("tutorial-modal").style.display = "none";
  clearTutHighlight();
}

async function apiPost(url, payload = {}) {
  const res = await fetch(url, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      "X-NetGuard-Token": API_TOKEN
    },
    body: JSON.stringify(payload)
  });
  return res.json();
}

function applyLayout() {
  const grid = document.getElementById("tile-grid");
  const isEdit = document.body.classList.contains("edit-mode");
  grid.classList.remove("cols-3", "cols-4", "cols-6");
  grid.classList.add(`cols-${CURRENT_COLS}`);

  document.querySelectorAll('[data-action="set-cols"]').forEach(b => {
    b.classList.toggle("active", parseInt(b.dataset.cols, 10) === CURRENT_COLS);
  });

  const toggleBox = document.getElementById("tile-toggle-list");
  toggleBox.innerHTML = CURRENT_LAYOUT.map(t => `
    <button class="tile-toggle-btn ${t.visible ? 'on' : ''}" data-action="tile-toggle" data-id="${esc(t.id)}">
      ${t.visible ? '✓' : '+'} ${esc(tileTitle(t))}
    </button>
  `).join("");

  for (const item of CURRENT_LAYOUT) {
    const el = grid.querySelector(`[data-tile-id="${item.id}"]`);
    if (!el) continue;
    const effSpan = Math.max(1, Math.min(item.span || 1, CURRENT_COLS));
    el.classList.remove("span-1", "span-2", "span-3", "span-4", "span-5", "span-6", "hidden-tile");
    el.classList.add(`span-${effSpan}`);
    if (!item.visible) el.classList.add("hidden-tile");
    el.setAttribute("draggable", isEdit ? "true" : "false");

    const ctrl = el.querySelector(".tile-controls");
    if (ctrl) {
      ctrl.innerHTML = `
        <span style="color:var(--muted); font-weight:600; white-space:nowrap; overflow:hidden; text-overflow:ellipsis;">⋮⋮ ${esc(tileTitle(item))}</span>
        <div style="display:flex; gap:3px; align-items:center; flex-shrink:0;">
          <button class="btn-sm" data-action="tile-move" data-id="${esc(item.id)}" data-dir="-1" title="Flytta vänster/upp">←</button>
          <button class="btn-sm" data-action="tile-move" data-id="${esc(item.id)}" data-dir="1" title="Flytta höger/ner">→</button>
          <button class="btn-sm" data-action="tile-resize" data-id="${esc(item.id)}" data-delta="-1" ${effSpan<=1?'disabled':''} title="Minska bredd i sida">−</button>
          <span class="mono" style="font-size:0.72rem; min-width:20px; text-align:center;">${effSpan}x</span>
          <button class="btn-sm" data-action="tile-resize" data-id="${esc(item.id)}" data-delta="1" ${effSpan>=CURRENT_COLS?'disabled':''} title="Öka bredd i sida">+</button>
          <button class="btn-sm" data-action="tile-toggle" data-id="${esc(item.id)}" title="Dölj ruta">✕</button>
        </div>
      `;
    }
    grid.appendChild(el);
  }
}

async function persistLayout() {
  applyLayout();
  try {
    await apiPost("/api/layout", { cols: CURRENT_COLS, tiles: CURRENT_LAYOUT });
  } catch (e) {}
}

function initGeoDropdown() {
  if (GEO_CATALOG_INIT) return;
  GEO_CATALOG_INIT = true;
  const sel = document.getElementById("geo-select");
  sel.innerHTML = GEO_CATALOG.map(c => `<option value="${esc(c.code)}">${esc(c.flag)} ${esc(c.name)} (${esc(c.code.toUpperCase())})</option>`).join("");
}

async function geoAction(action, codeOverride = null) {
  const sel = document.getElementById("geo-select");
  const code = (codeOverride || sel.value || "").toLowerCase();
  if (!code) return;
  if (action === "add") {
    const info = GEO_CATALOG.find(c => c.code === code);
    if (info && info.warn) {
      if (!confirm(`VARNING: ${info.name} innehåller många stora moln- och webbtjänster (CDN/GitHub/Ubuntu).\nAtt geoblockera detta land kan göra att vanliga hemsidor slutar fungera.\n\nVill du ändå blockera ${code.toUpperCase()}?`)) {
        return;
      }
    }
  }
  const data = await apiPost("/api/geoblock", { action, country: code });
  if (!data.ok) alert("Fel: " + (data.error || "Okänt fel"));
  else refreshAll();
}

async function triggerUpdateAll() {
  const btn = document.getElementById("btn-upd-all");
  btn.disabled = true;
  btn.textContent = "⏳ Uppdaterar...";
  try {
    const data = await apiPost("/api/update");
    if (!data.ok) alert("Fel: " + (data.error || "Okänt fel"));
    refreshAll();
  } catch (e) {
    alert("Kunde inte starta uppdatering.");
  }
}

function renderWorldMap(points) {
  LAST_MAP_POINTS = points || [];
  const g = document.getElementById("map-points");
  const filtered = LAST_MAP_POINTS.filter(p => {
    if (MAP_FILTER === "active") return p.kind === "active";
    if (MAP_FILTER === "blocked") return p.kind !== "active";
    return true;
  });
  document.getElementById("map-count").textContent = filtered.length;

  const bucket = {};
  let svg = "";
  for (const p of filtered) {
    const key = `${p.lat.toFixed(1)},${p.lon.toFixed(1)}`;
    const idx = bucket[key] || 0;
    bucket[key] = idx + 1;

    let x = (p.lon + 180) * 1000 / 360;
    let y = (90 - p.lat) * 500 / 180;
    if (idx > 0) {
      const angle = idx * 2.39996;
      const rad = Math.min(18, 4.5 * Math.sqrt(idx));
      x += Math.cos(angle) * rad;
      y += Math.sin(angle) * rad;
    }
    const r = p.kind === "threat" ? 5.5 : 4.2;
    const tip = `${p.title}\nOperatör: ${p.org}\nBedömning: ${p.verdict}\nVarför: ${p.reason}`;
    svg += `<g data-action="inspect" data-ip="${esc(p.ip)}" data-port="${esc(p.port)}">`;
    if (p.kind === "threat") {
      svg += `<circle cx="${x.toFixed(1)}" cy="${y.toFixed(1)}" r="10" fill="${p.color}" fill-opacity="0.22"/>`;
    }
    svg += `<circle class="map-dot" cx="${x.toFixed(1)}" cy="${y.toFixed(1)}" r="${r}" fill="${p.color}" stroke="#0d1117" stroke-width="1"><title>${esc(tip)}</title></circle>`;
    svg += `</g>`;
  }
  g.innerHTML = svg;
}

function renderTrafficChart(history) {
  const svg = document.getElementById("traffic-svg");
  if (!history || history.length < 2) {
    svg.innerHTML = '<text x="450" y="92" fill="#8b949e" font-size="13" text-anchor="middle">Samlar in mätpunkter (uppdateras om några sekunder)...</text>';
    return;
  }
  const W = 900, H = 175, padL = 68, padR = 16, padT = 16, padB = 26;
  const plotW = W - padL - padR;
  const plotH = H - padT - padB;
  const maxVal = Math.max(10, ...history.map(p => Math.max(p.rx, p.tx))) * 1.15;

  let grid = "";
  for (let i = 0; i <= 3; i++) {
    const y = padT + (plotH * i / 3);
    const val = maxVal * (1 - i / 3);
    grid += `<line x1="${padL}" y1="${y}" x2="${W-padR}" y2="${y}" stroke="#21262d" stroke-width="1"/>`;
    grid += `<text x="${padL-8}" y="${y+4}" fill="#8b949e" font-size="10" text-anchor="end">${esc(formatRate(val))}</text>`;
  }

  const ptsRx = history.map((p, idx) => {
    const x = padL + (idx / (history.length - 1)) * plotW;
    const y = padT + plotH - (p.rx / maxVal) * plotH;
    return `${x.toFixed(1)},${y.toFixed(1)}`;
  });
  const ptsTx = history.map((p, idx) => {
    const x = padL + (idx / (history.length - 1)) * plotW;
    const y = padT + plotH - (p.tx / maxVal) * plotH;
    return `${x.toFixed(1)},${y.toFixed(1)}`;
  });

  const areaRx = `${padL},${padT+plotH} ${ptsRx.join(" ")} ${W-padR},${padT+plotH}`;
  svg.innerHTML = `
    ${grid}
    <polygon points="${areaRx}" fill="rgba(63,185,80,0.12)" />
    <polyline points="${ptsRx.join(" ")}" fill="none" stroke="#3fb950" stroke-width="2.2" />
    <polyline points="${ptsTx.join(" ")}" fill="none" stroke="#58a6ff" stroke-width="2" stroke-dasharray="4,2" />
    <text x="${padL}" y="${H-7}" fill="#8b949e" font-size="10">${esc(history[0].t)}</text>
    <text x="${padL + plotW/2}" y="${H-7}" fill="#8b949e" font-size="10" text-anchor="middle">${esc(history[Math.floor(history.length / 2)].t)}</text>
    <text x="${W-padR}" y="${H-7}" fill="#8b949e" font-size="10" text-anchor="end">${esc(history[history.length - 1].t)}</text>
  `;
}

async function inspectIP(ip, port = "-") {
  if (!ip || ip === "-") return;
  document.getElementById("m-ip").textContent = ip;
  document.getElementById("m-body").textContent = "Hämtar land, operatör (ASN), källista, värdnamn och Whois lokalt...";
  document.getElementById("inspect-modal").style.display = "flex";
  try {
    const res = await fetch("/api/inspect?ip=" + encodeURIComponent(ip) + "&port=" + encodeURIComponent(port));
    const d = await res.json();
    if (!d.ok) {
      document.getElementById("m-body").innerHTML = `<p style="color:var(--danger);">${esc(d.error)}</p>`;
      return;
    }
    const cmds = d.commands.map(c =>
      `<div class="cmd-box mono"><span>${esc(c)}</span><button class="btn-sm" data-action="copy" data-text="${esc(c)}">${tStr("lbl_copy")}</button></div>`
    ).join("");
    const setsHtml = d.sets_hit.length
      ? d.sets_hit.map(s => `<span class="tag tag-threat" style="margin-right:6px;">${esc(s)}</span>`).join("")
      : '<span class="status-ok">Ej listad på någon blocklista</span>';

    document.getElementById("m-body").innerHTML = `
      <div class="summary-box summary-${esc(d.risk_level)}">
        <strong>Bedömning: ${esc(d.verdict_label)}</strong><br>${esc(d.plain_summary)}
      </div>
      <div class="kv-grid">
        <div class="kv-item"><div class="stat-title">Land & Stad</div><div>${esc(d.flag)} ${esc(d.country)}</div><div class="sub-meta">${esc(d.city)}</div></div>
        <div class="kv-item"><div class="stat-title">Operatör / Ägare (ASN)</div><div>${esc(d.org)}</div></div>
        <div class="kv-item"><div class="stat-title">Värdnamn (Reverse DNS)</div><div class="mono" style="font-size:0.78rem;word-break:break-all;">${esc(d.rdns)}</div></div>
        <div class="kv-item"><div class="stat-title">Port & Tjänst</div><div>${esc(d.port_desc)}</div></div>
      </div>
      <div style="margin-bottom:12px;"><div class="stat-title" style="margin-bottom:5px;">Status i dina listor:</div>${setsHtml}</div>
      <div style="display:flex; gap:8px; margin-bottom:14px;">
        <button class="btn-danger" data-action="modal-block" data-ip="${esc(d.ip)}">Blockera IP</button>
        <button class="btn-ok" data-action="modal-whitelist" data-ip="${esc(d.ip)}">Vitlista (Godkänn risk)</button>
      </div>
      <div class="stat-title">Teknisk Whois-info</div>
      <pre>${esc(d.whois)}</pre>
      <div class="stat-title">Föreslagna terminalkommandon</div>
      ${cmds}
    `;
  } catch (e) {
    document.getElementById("m-body").textContent = "Fel vid granskning.";
  }
}

async function ipAction(action, ipOverride = null) {
  const ip = ipOverride || document.getElementById("ip-input").value.trim();
  if (!ip) return;
  const data = await apiPost("/api/ip", { action, ip });
  if (!data.ok) alert("Fel: " + (data.error || "Okänt fel"));
  else {
    if (!ipOverride) document.getElementById("ip-input").value = "";
    refreshAll();
  }
}

async function quarantineAction(action, filename) {
  const msg = action === "restore"
    ? `Är du säker på att du vill GODKÄNNA RISKEN för '${filename}'?\nFilen vitlistas via SHA256 i ClamAV (.sfp) och flyttas tillbaka till din nedladdningsmapp.`
    : `Radera '${filename}' permanent från karantänen?`;
  if (!confirm(msg)) return;
  const data = await apiPost("/api/quarantine", { action, filename });
  if (!data.ok) alert("Fel: " + (data.error || "Okänt fel"));
  else {
    if (data.note) alert(data.note);
    refreshAll();
  }
}

document.addEventListener("click", (e) => {
  if (e.target.id === "inspect-modal") {
    closeModal();
    return;
  }
  if (e.target.id === "tutorial-modal") {
    closeTutorial();
    return;
  }
  const btn = e.target.closest("[data-action]");
  if (!btn) return;
  const act = btn.dataset.action;

  if (act === "open-tutorial") {
    openTutorial();
  } else if (act === "tut-close") {
    closeTutorial();
  } else if (act === "tut-prev") {
    TUT_INDEX--;
    renderTutorialStep();
  } else if (act === "tut-next") {
    const steps = TUT_STEPS[CURRENT_LANG] || TUT_STEPS.sv;
    if (TUT_INDEX >= steps.length - 1) closeTutorial();
    else { TUT_INDEX++; renderTutorialStep(); }
  } else if (act === "toggle-edit") {
    document.body.classList.toggle("edit-mode");
    const isEdit = document.body.classList.contains("edit-mode");
    document.getElementById("btn-customize").classList.toggle("active", isEdit);
    applyLayout();
  } else if (act === "set-cols") {
    const c = parseInt(btn.dataset.cols, 10);
    if ([3, 4, 6].includes(c)) {
      CURRENT_COLS = c;
      CURRENT_LAYOUT.forEach(t => { if (t.span > CURRENT_COLS) t.span = CURRENT_COLS; });
      persistLayout();
    }
  } else if (act === "layout-uniform") {
    CURRENT_LAYOUT.forEach(t => { t.span = 1; });
    persistLayout();
  } else if (act === "tile-toggle") {
    const item = CURRENT_LAYOUT.find(t => t.id === btn.dataset.id);
    if (item) { item.visible = !item.visible; persistLayout(); }
  } else if (act === "tile-resize") {
    const item = CURRENT_LAYOUT.find(t => t.id === btn.dataset.id);
    const delta = parseInt(btn.dataset.delta, 10) || 0;
    if (item) {
      const cur = Math.min(item.span || 1, CURRENT_COLS);
      item.span = Math.max(1, Math.min(CURRENT_COLS, cur + delta));
      persistLayout();
    }
  } else if (act === "tile-move") {
    const idx = CURRENT_LAYOUT.findIndex(t => t.id === btn.dataset.id);
    const dir = parseInt(btn.dataset.dir, 10);
    const target = idx + dir;
    if (idx >= 0 && target >= 0 && target < CURRENT_LAYOUT.length) {
      const tmp = CURRENT_LAYOUT[idx];
      CURRENT_LAYOUT[idx] = CURRENT_LAYOUT[target];
      CURRENT_LAYOUT[target] = tmp;
      persistLayout();
    }
  } else if (act === "layout-reset") {
    apiPost("/api/layout", { reset: true }).then(res => {
      if (res.ok && res.layout) {
        CURRENT_COLS = res.layout.cols || 3;
        CURRENT_LAYOUT = res.layout.tiles || [];
        applyLayout();
      }
    });
  } else if (act === "geo-add") geoAction("add");
  else if (act === "geo-remove") geoAction("remove", btn.dataset.code);
  else if (act === "set-lang") {
    const nl = btn.dataset.lang === "en" ? "en" : "sv";
    CURRENT_LANG = nl;
    applyLang();
    applyLayout();
    apiPost("/api/lang", { lang: nl }).then(() => refreshAll());
  } else if (act === "toggle-quad9") {
    const btnQ = document.getElementById("btn-q9-lock");
    const want = btnQ.dataset.forced !== "true";
    btnQ.disabled = true;
    apiPost("/api/quad9-lock", { enable: want }).then(r => {
      btnQ.disabled = false;
      if (!r.ok) alert("Fel: " + (r.error || "Kunde inte ändra DHCP-DNS"));
      refreshAll();
    });
  } else if (act === "toggle-browser-doh") {
    const btnD = document.getElementById("btn-doh-lock");
    const want = btnD.dataset.locked !== "true";
    btnD.disabled = true;
    apiPost("/api/browser-doh", { enable: want }).then(r => {
      btnD.disabled = false;
      if (!r.ok) alert("Fel: " + (r.error || "Kunde inte ändra webbläsar-DoH"));
      refreshAll();
    });
  } else if (act === "toggle-dns-fb") {
    const btnF = document.getElementById("btn-dns-fb");
    const want = btnF.dataset.enabled !== "true";
    btnF.disabled = true;
    apiPost("/api/dns-fallback", { enable: want }).then(r => {
      btnF.disabled = false;
      if (!r.ok) alert("Fel: " + (r.error || "Kunde inte ändra Fallback-DNS"));
      refreshAll();
    });
  } else if (act === "run-selftest") {
    const box = document.getElementById("selftest-results");
    box.textContent = CURRENT_LANG === "en" ? "⏳ Running tests..." : "⏳ Kör tester...";
    apiPost("/api/selftest", { lang: CURRENT_LANG }).then(r => {
      if (!r.ok) { box.textContent = "Error: " + (r.error || "Unknown"); return; }
      box.innerHTML = "<table><tbody>" + r.checks.map(c =>
        `<tr><td><strong>${esc(c.name)}</strong><div class="sub-meta">${esc(c.detail)}</div></td><td style="text-align:right;white-space:nowrap;">${c.ok ? '<span class="status-ok">✓ OK</span>' : '<span style="color:var(--danger);font-weight:600;">✗ OBS</span>'}</td></tr>`
      ).join("") + "</tbody></table>";
    });
  } else if (act === "update-all") triggerUpdateAll();
  else if (act === "close-modal") closeModal();
  else if (act === "copy") copyText(btn.dataset.text || "");
  else if (act === "inspect") inspectIP(btn.dataset.ip, btn.dataset.port || "-");
  else if (act === "ip-block") ipAction("block", btn.dataset.ip);
  else if (act === "ip-unblock") ipAction("unblock", btn.dataset.ip);
  else if (act === "ip-unwhitelist") ipAction("unwhitelist", btn.dataset.ip);
  else if (act === "modal-block") { ipAction("block", btn.dataset.ip); closeModal(); }
  else if (act === "modal-whitelist") { ipAction("whitelist", btn.dataset.ip); closeModal(); }
  else if (act === "ip-input-block") ipAction("block");
  else if (act === "ip-input-whitelist") ipAction("whitelist");
  else if (act === "ip-input-inspect") inspectIP(document.getElementById("ip-input").value.trim());
  else if (act === "q-restore") quarantineAction("restore", btn.dataset.file);
  else if (act === "q-delete") quarantineAction("delete", btn.dataset.file);
  else if (act === "map-filter") {
    MAP_FILTER = btn.dataset.filter || "all";
    document.querySelectorAll('[data-action="map-filter"]').forEach(b => b.classList.remove("active"));
    btn.classList.add("active");
    renderWorldMap(LAST_MAP_POINTS);
  }
});

async function refreshAll() {
  try {
    const res = await fetch("/api/status");
    const d = await res.json();

    renderWorldMap(d.map_points);

    const totBytes = d.traffic.totals.rx_bytes + d.traffic.totals.tx_bytes;
    document.getElementById("st-data-total").textContent = formatBytes(totBytes);
    document.getElementById("st-data-split").textContent = `${tStr('lbl_down')}: ${formatBytes(d.traffic.totals.rx_bytes)} • ${tStr('lbl_up')}: ${formatBytes(d.traffic.totals.tx_bytes)}`;
    document.getElementById("tr-rx-now").textContent = formatRate(d.traffic.totals.rx_kbps);
    document.getElementById("tr-tx-now").textContent = formatRate(d.traffic.totals.tx_kbps);
    document.getElementById("tr-ifaces").textContent = d.traffic.totals.ifaces.join(", ") || "-";
    renderTrafficChart(d.traffic.history);

    // Geoblock UI
    const btnGeo = document.getElementById("btn-geo-add");
    btnGeo.disabled = !!d.geoblock.running;
    document.getElementById("geo-msg").textContent = d.geoblock.last_msg || "";
    document.getElementById("geo-active-list").innerHTML = d.geoblock.countries.map(c => `
      <span class="pill">${esc(c.flag)} ${esc(c.name)} (${esc(c.code.toUpperCase())}) <button class="btn-sm" data-action="geo-remove" data-code="${esc(c.code)}">×</button></span>
    `).join("") || '<span style="color:var(--muted);font-size:0.8rem;">Inga länder valda</span>';

    const btnUpd = document.getElementById("btn-upd-all");
    if (d.update_state.running) {
      btnUpd.disabled = true;
      btnUpd.textContent = tStr("btn_upd_busy");
    } else {
      btnUpd.disabled = false;
      btnUpd.textContent = tStr("btn_upd_ready");
    }
    document.getElementById("upd-msg").textContent = d.update_state.last_msg ? `${d.update_state.last_msg} ${d.update_state.last_time ? '('+d.update_state.last_time+')' : ''}` : "";

    document.getElementById("tbl-components").innerHTML = d.components.map(c => `
      <tr>
        <td><strong>${esc(c.name)}</strong></td>
        <td>${c.active ? `<span class="status-ok">${tStr('lbl_active')}</span>` : `<span class="status-off">${tStr('lbl_inactive')}</span>`}</td>
        <td style="color:var(--muted);">${esc(c.detail)}</td>
        <td class="mono" style="font-size:0.78rem;">${esc(c.updated)}</td>
      </tr>
    `).join("");

    document.getElementById("st-threat").textContent = (d.counts.threat_intel_v4 + d.counts.blocklist_de_v4).toLocaleString("sv-SE");
    document.getElementById("st-threat-sub").textContent = `${d.counts.threat_intel_v4.toLocaleString("sv-SE")} IN+UT • ${d.counts.blocklist_de_v4.toLocaleString("sv-SE")} IN`;
    document.getElementById("st-geo").textContent = (d.counts.geoblock_v4 + d.counts.geoblock_v6).toLocaleString("sv-SE");
    document.getElementById("st-geo-sub").textContent = d.geoblock.countries.map(c => c.flag + c.code.toUpperCase()).join(" ") || "Inga länder";
    document.getElementById("st-conn").textContent = d.connections.length;
    document.getElementById("st-quar").textContent = d.clamav.quarantine_count;
    document.getElementById("dl-dir").textContent = d.clamav.download_dir;
    document.getElementById("last-upd").textContent = new Date().toLocaleTimeString("sv-SE");
    if (d.quad9_lock) {
      document.getElementById("q9-lock-detail").textContent = d.quad9_lock.detail;
      const bq = document.getElementById("btn-q9-lock");
      bq.dataset.forced = d.quad9_lock.forced ? "true" : "false";
      bq.textContent = d.quad9_lock.forced ? tStr("btn_q9_allow") : tStr("btn_q9_force");
      bq.className = d.quad9_lock.forced ? "btn-warn" : "btn-primary";
    }
    if (d.browser_doh) {
      const dohEl = document.getElementById("doh-lock-detail");
      dohEl.textContent = d.browser_doh.detail;
      dohEl.style.color = d.browser_doh.locked ? "var(--ok)" : "var(--warn)";
      const bd = document.getElementById("btn-doh-lock");
      bd.dataset.locked = d.browser_doh.locked ? "true" : "false";
      if (d.browser_doh.locked) {
        bd.textContent = CURRENT_LANG === "en" ? "🔓 Allow Browser DoH" : "🔓 Tillåt Webbläsar-DoH";
        bd.className = "btn-warn";
      } else {
        bd.textContent = CURRENT_LANG === "en" ? "🛡️ Block Browser DoH" : "🛡️ Spärra Webbläsar-DoH";
        bd.className = "btn-primary";
      }
    }
    if (d.dns_fallback) {
      const fbEl = document.getElementById("dns-fb-detail");
      fbEl.textContent = d.dns_fallback.detail;
      fbEl.style.color = d.dns_fallback.blocked ? "var(--danger)" : (d.dns_fallback.enabled ? "var(--warn)" : "var(--muted)");
      const bf = document.getElementById("btn-dns-fb");
      bf.dataset.enabled = d.dns_fallback.enabled ? "true" : "false";
      if (d.dns_fallback.enabled) {
        bf.textContent = CURRENT_LANG === "en" ? "🔒 Disable Fallback DNS" : "🔒 Stäng av Fallback-DNS";
        bf.className = "btn-warn";
      } else {
        bf.textContent = CURRENT_LANG === "en" ? "⚠️ Enable Fallback DNS" : "⚠️ Aktivera Fallback-DNS";
        bf.className = d.dns_fallback.blocked ? "btn-danger" : "btn-sm";
      }
    }

    document.getElementById("av-mode").textContent = d.clamav.mode;
    document.getElementById("av-timer").innerHTML = d.clamav.daily_timer ? `<span class="status-ok">${CURRENT_LANG==='en'?'Active (daily)':'Aktiv (1x/dygn)'}</span>` : `<span class="status-off">${tStr('lbl_inactive')}</span>`;
    document.getElementById("av-dlwatch").innerHTML = d.clamav.download_watcher ? `<span class="status-ok">${CURRENT_LANG==='en'?'Active (auto-notify)':'Aktiv (notis)'}</span>` : `<span class="status-off">${tStr('lbl_inactive')}</span>`;
    document.getElementById("av-fresh").innerHTML = d.clamav.freshclam ? `<span class="status-ok">${tStr('lbl_active')}</span>` : `<span class="status-off">${CURRENT_LANG==='en'?'Manual':'Manuell'}</span>`;
    document.getElementById("av-log").textContent = d.clamav.last_scan_log;

    document.getElementById("advisor-box").innerHTML = d.advisor.map(a => `
      <div class="advisor-item advisor-${esc(a.level)}">
        <div style="font-weight:600; margin-bottom:4px;">${esc(a.title)}</div>
        <div style="font-size:0.82rem; color:var(--muted);">${esc(a.desc)}</div>
        <div class="cmd-box mono">
          <span>${esc(a.cmd)}</span>
          <div style="display:flex; gap:6px; flex-shrink:0;">
            ${a.inspect_ip ? `<button class="btn-sm" data-action="inspect" data-ip="${esc(a.inspect_ip)}" data-port="${esc(a.inspect_port)}">${tStr("lbl_inspect")}</button>` : ''}
            ${a.quick_block ? `<button class="btn-danger" style="padding:3px 8px;font-size:0.74rem;" data-action="ip-block" data-ip="${esc(a.quick_block)}">Blockera ${esc(a.quick_block)}</button>` : ''}
            <button class="btn-sm" data-action="copy" data-text="${esc(a.cmd)}">${tStr("lbl_copy")}</button>
          </div>
        </div>
      </div>
    `).join("");

    document.getElementById("tbl-conns").innerHTML = d.connections.map(c => `
      <tr>
        <td><strong>${esc(c.process)}</strong><div class="sub-meta">${esc(c.proto)}</div></td>
        <td><div class="mono">${esc(c.peer_ip)}</div><div class="sub-meta org-clip" title="${esc(c.org || '-')}">${esc(c.org || '-')}</div></td>
        <td>${esc(c.geo_label)}</td>
        <td><span class="tag tag-${esc(c.verdict_level)}" title="${esc(c.verdict_reason)}">${esc(c.verdict_label)}</span><div class="sub-meta reason-clip" title="${esc(c.verdict_reason)}">${esc(c.verdict_reason)}</div></td>
        <td><span class="mono">${esc(c.peer_port)}</span><div class="sub-meta org-clip" title="${esc(c.port_desc)}">${esc(c.port_desc)}</div></td>
        <td style="white-space:nowrap; text-align:right;">
          <button class="btn-sm" data-action="inspect" data-ip="${esc(c.peer_ip)}" data-port="${esc(c.peer_port)}">${tStr("lbl_inspect")}</button>
        </td>
      </tr>
    `).join("") || `<tr><td colspan="6" style="color:var(--muted);">${tStr("lbl_no_conn")}</td></tr>`;

    const evBody = document.getElementById("tbl-events");
    if (d.logs.events.length === 0) {
      evBody.innerHTML = `<tr><td colspan="6" style="color:var(--muted);">${tStr("lbl_no_ev")}</td></tr>`;
    } else {
      evBody.innerHTML = d.logs.events.map(e => `
        <tr>
          <td class="mono" style="font-size:0.72rem; white-space:nowrap;">${esc(e.time.split(" ")[1] || e.time)}<div class="sub-meta">${esc(e.time.split(" ")[0] || "")}</div></td>
          <td><span class="${tagClass(e.category)}" title="${esc(e.verdict_reason)}">${esc(e.category)}</span><div class="sub-meta reason-clip" title="${esc(e.verdict_reason)}">${esc(e.verdict_reason)}</div></td>
          <td><div class="mono">${esc(e.src)}</div><div class="sub-meta org-clip" title="${esc(e.org || '-')}">${esc(e.org || '-')}</div></td>
          <td>${esc(e.geo_label)}</td>
          <td><span class="mono">${esc(e.proto)}/${esc(e.dpt)}</span><div class="sub-meta org-clip" title="${esc(e.port_desc)}">${esc(e.port_desc)}</div></td>
          <td style="white-space:nowrap; text-align:right;">
            <button class="btn-sm" data-action="inspect" data-ip="${esc(e.src)}" data-port="${esc(e.dpt)}">${tStr("lbl_inspect")}</button>
            <button class="btn-sm" data-action="ip-block" data-ip="${esc(e.src)}">Block</button>
          </td>
        </tr>
      `).join("");
    }

    const lsBox = document.getElementById("last-scan-box");
    if (lsBox) {
      const ls = d.clamav.last_scan;
      if (ls && ls.filename) {
        let badgeCls = "tag-ok", badgeTxt = tStr("lbl_scan_clean");
        if (ls.result === "threat") { badgeCls = "tag-danger"; badgeTxt = tStr("lbl_scan_threat"); }
        else if (ls.result !== "clean") { badgeCls = "tag-warn"; badgeTxt = tStr("lbl_scan_error"); }
        lsBox.innerHTML = `<div style="display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap; gap:6px;">
          <div><strong style="color:var(--muted);">${esc(tStr("lbl_last_scan"))}</strong> <span class="mono">${esc(ls.filename)}</span> <span class="mono" style="color:var(--muted); font-size:0.75rem;">• ${esc(ls.time)}</span></div>
          <span class="tag ${badgeCls}">${esc(badgeTxt)}</span>
        </div>`;
      } else {
        lsBox.innerHTML = `<span style="color:var(--muted);">${esc(tStr("lbl_last_scan_none"))}</span>`;
      }
    }

    const qBody = document.getElementById("tbl-quarantine");
    if (d.clamav.quarantine_items.length === 0) {
      qBody.innerHTML = `<tr><td colspan="4" style="color:var(--muted);">${tStr("lbl_no_q")}</td></tr>`;
    } else {
      qBody.innerHTML = d.clamav.quarantine_items.map(q => `
        <tr>
          <td class="mono">${esc(q.name)}<div class="sub-meta">SHA256: ${esc(q.sha256.slice(0,24))}...</div></td>
          <td class="mono" style="font-size:0.78rem;">${esc(q.mtime)}</td>
          <td>${(q.size/1024).toFixed(1)} KB</td>
          <td style="white-space:nowrap;">
            <button class="btn-warn" style="padding:3px 7px;font-size:0.74rem;" data-action="q-restore" data-file="${esc(q.name)}">${tStr("lbl_restore")}</button>
            <button class="btn-danger" style="padding:3px 7px;font-size:0.74rem;" data-action="q-delete" data-file="${esc(q.name)}">${tStr("lbl_delete")}</button>
          </td>
        </tr>
      `).join("");
    }

    document.getElementById("tbl-top-ip").innerHTML = d.logs.top_sources.map(s => `
      <tr>
        <td><div class="mono">${esc(s.ip)}</div><div class="sub-meta">${esc(s.geo_label)}</div><div class="sub-meta">${esc(s.org || '')}</div></td>
        <td>${esc(s.count)}</td>
        <td style="white-space:nowrap;">
          <button class="btn-sm" data-action="inspect" data-ip="${esc(s.ip)}">${tStr("lbl_inspect")}</button>
          <button class="btn-sm" data-action="ip-block" data-ip="${esc(s.ip)}">+ Block</button>
        </td>
      </tr>
    `).join("");

    document.getElementById("tbl-top-port").innerHTML = d.logs.top_ports.map(p => `
      <tr><td><span class="mono">${esc(p.port)}</span><div class="sub-meta">${esc(p.desc)}</div></td><td>${esc(p.count)}</td></tr>
    `).join("");

    document.getElementById("list-manual").innerHTML = d.manual_list.map(ip => `
      <span class="pill mono">${esc(ip)} <button class="btn-sm" data-action="ip-unblock" data-ip="${esc(ip)}">×</button></span>
    `).join("") || `<span style="color:var(--muted);font-size:0.8rem;">${tStr("lbl_none")}</span>`;

    document.getElementById("list-white").innerHTML = d.white_list.map(ip => `
      <span class="pill mono">${esc(ip)} <button class="btn-sm" data-action="ip-unwhitelist" data-ip="${esc(ip)}">×</button></span>
    `).join("") || `<span style="color:var(--muted);font-size:0.8rem;">${tStr("lbl_none")}</span>`;

  } catch (err) {
    console.error(err);
  }
}

let DRAG_ID = null;
const tileGridEl = document.getElementById("tile-grid");
tileGridEl.addEventListener("dragstart", (e) => {
  if (!document.body.classList.contains("edit-mode")) return;
  const tile = e.target.closest(".tile");
  if (!tile) return;
  DRAG_ID = tile.dataset.tileId;
  tile.classList.add("dragging");
  e.dataTransfer.effectAllowed = "move";
  e.dataTransfer.setData("text/plain", DRAG_ID);
});
tileGridEl.addEventListener("dragover", (e) => {
  if (!DRAG_ID) return;
  e.preventDefault();
  const tile = e.target.closest(".tile");
  document.querySelectorAll(".tile.drag-over").forEach(t => { if (t !== tile) t.classList.remove("drag-over"); });
  if (tile && tile.dataset.tileId !== DRAG_ID) tile.classList.add("drag-over");
});
tileGridEl.addEventListener("dragleave", (e) => {
  const tile = e.target.closest(".tile");
  if (tile) tile.classList.remove("drag-over");
});
tileGridEl.addEventListener("drop", (e) => {
  if (!DRAG_ID) return;
  e.preventDefault();
  document.querySelectorAll(".tile.drag-over").forEach(t => t.classList.remove("drag-over"));
  const target = e.target.closest(".tile");
  if (!target || target.dataset.tileId === DRAG_ID) return;
  const fromIdx = CURRENT_LAYOUT.findIndex(t => t.id === DRAG_ID);
  const toIdx = CURRENT_LAYOUT.findIndex(t => t.id === target.dataset.tileId);
  if (fromIdx >= 0 && toIdx >= 0) {
    const [moved] = CURRENT_LAYOUT.splice(fromIdx, 1);
    CURRENT_LAYOUT.splice(toIdx, 0, moved);
    persistLayout();
  }
});
tileGridEl.addEventListener("dragend", () => {
  DRAG_ID = null;
  document.querySelectorAll(".tile.dragging, .tile.drag-over").forEach(t => t.classList.remove("dragging", "drag-over"));
});

initGeoDropdown();
applyLang();
applyLayout();
refreshAll();
setInterval(refreshAll, 5000);
</script>
</body>
</html>
"""

class NetGuardHandler(http.server.BaseHTTPRequestHandler):
    def log_message(self, format, *args):
        pass

    def _check_host(self):
        host = (self.headers.get("Host") or "").strip()
        if host != ALLOWED_HOST:
            self._send_json({"ok": False, "error": "Ogiltig Host-header."}, 403)
            return False
        return True

    def _check_csrf_and_token(self):
        if not self._check_host():
            return False
        origin = (self.headers.get("Origin") or "").strip()
        if origin and origin != ALLOWED_ORIGIN:
            self._send_json({"ok": False, "error": "CSRF-skydd: Ogiltig Origin."}, 403)
            return False
        sfs = (self.headers.get("Sec-Fetch-Site") or "").strip().lower()
        if sfs and sfs not in ("same-origin", "none"):
            self._send_json({"ok": False, "error": "CSRF-skydd: Blockerad cross-site-förfrågan."}, 403)
            return False
        tok = (self.headers.get("X-NetGuard-Token") or "").strip()
        if not tok or not hmac.compare_digest(tok, API_TOKEN):
            self._send_json({"ok": False, "error": "Saknar eller ogiltig X-NetGuard-Token."}, 403)
            return False
        return True

    def _send_security_headers(self, csp=None):
        self.send_header("X-Content-Type-Options", "nosniff")
        self.send_header("X-Frame-Options", "DENY")
        self.send_header("Referrer-Policy", "no-referrer")
        if csp:
            self.send_header("Content-Security-Policy", csp)

    def _send_json(self, obj, code=200):
        body = json.dumps(obj).encode("utf-8")
        self.send_response(code)
        self._send_security_headers()
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if not self._check_host():
            return
        parsed = urlparse(self.path)
        if parsed.path == "/":
            nonce = secrets.token_urlsafe(16)
            catalog_with_flags = [
                {"code": c["code"], "name": c["name"], "warn": c["warn"], "flag": code_to_flag(c["code"])}
                for c in GEOBLOCK_CATALOG
            ]
            html = (
                HTML_TEMPLATE
                .replace("__CSP_NONCE__", nonce)
                .replace("__API_TOKEN__", API_TOKEN)
                .replace("__INITIAL_LAYOUT__", json.dumps(load_layout()))
                .replace("__GEO_CATALOG__", json.dumps(catalog_with_flags))
                .replace("__INITIAL_LANG__", load_lang())
            )
            body = html.encode("utf-8")
            csp = f"default-src 'self'; script-src 'nonce-{nonce}'; style-src 'unsafe-inline'; img-src 'self' data:; base-uri 'none'; frame-ancestors 'none'"
            self.send_response(200)
            self._send_security_headers(csp=csp)
            self.send_header("Cache-Control", "no-store")
            self.send_header("Content-Type", "text/html; charset=utf-8")
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            self.wfile.write(body)
        elif parsed.path == "/api/status":
            cur_lang = load_lang()
            now_t = time.time()
            cached = None
            with STATUS_CACHE_LOCK:
                if (
                    STATUS_CACHE["data"] is not None
                    and STATUS_CACHE["lang"] == cur_lang
                    and (now_t - STATUS_CACHE["ts"]) < STATUS_CACHE_TTL
                ):
                    cached = dict(STATUS_CACHE["data"])

            if cached is None:
                counts = get_ipset_counts()
                logs = parse_firewall_logs()
                clamav = get_clamav_status()
                connections = get_active_connections()
                manual_list = get_ipset_members("manual_block_v4")
                geo_codes = load_geoblock_countries()
                geo_items = [
                    {"code": c, "name": VALID_GEO_CODES[c]["name"].split(" (")[0], "flag": code_to_flag(c)}
                    for c in geo_codes if c in VALID_GEO_CODES
                ]
                dns_fb = get_dns_fallback_status()
                cached = {
                    "counts": counts,
                    "components": get_security_components(counts, clamav, geo_codes),
                    "lang": cur_lang,
                    "quad9_lock": get_dhcp_dns_status(),
                    "browser_doh": get_browser_doh_status(),
                    "dns_fallback": dns_fb,
                    "geo_items": geo_items,
                    "logs": logs,
                    "connections": connections,
                    "map_points": build_map_points(connections, logs["events"]),
                    "manual_list": manual_list,
                    "white_list": get_ipset_members("whitelist_v4"),
                    "clamav": clamav,
                    "advisor": build_advisor(logs, clamav, manual_list, dns_fb=dns_fb)
                }
                with STATUS_CACHE_LOCK:
                    STATUS_CACHE["ts"] = now_t
                    STATUS_CACHE["lang"] = cur_lang
                    STATUS_CACHE["data"] = dict(cached)

            with TRAFFIC_LOCK:
                traffic_data = {
                    "totals": dict(TRAFFIC_TOTALS),
                    "history": list(TRAFFIC_HISTORY)
                }
            with UPDATE_LOCK:
                upd_state = dict(UPDATE_STATE)
            with GEO_LOCK:
                geo_state = dict(GEO_STATE)
            data = {
                "counts": cached["counts"],
                "components": cached["components"],
                "update_state": upd_state,
                "lang": cached["lang"],
                "quad9_lock": cached["quad9_lock"],
                "browser_doh": cached["browser_doh"],
                "dns_fallback": cached["dns_fallback"],
                "geoblock": {
                    "countries": cached["geo_items"],
                    "running": geo_state["running"],
                    "last_msg": geo_state["last_msg"]
                },
                "logs": cached["logs"],
                "connections": cached["connections"],
                "map_points": cached["map_points"],
                "manual_list": cached["manual_list"],
                "white_list": cached["white_list"],
                "clamav": cached["clamav"],
                "advisor": cached["advisor"],
                "traffic": traffic_data
            }
            self._send_json(data)
        elif parsed.path == "/api/inspect":
            qs = parse_qs(parsed.query)
            ip = qs.get("ip", [""])[0].strip()
            port = qs.get("port", ["-"])[0].strip()
            try:
                ipaddress.ip_address(ip.split("/")[0])
            except Exception:
                self._send_json({"ok": False, "error": "Ogiltig IP-adress."}, 400)
                return
            info = inspect_ip_deep(ip, port)
            info["ok"] = True
            self._send_json(info)
        else:
            self.send_error(404)

    def do_POST(self):
        if not self._check_csrf_and_token():
            return
        parsed = urlparse(self.path)
        length = int(self.headers.get("Content-Length", 0))
        raw = self.rfile.read(length).decode("utf-8")

        if parsed.path == "/api/lang":
            try:
                payload = json.loads(raw)
                saved = save_lang(payload.get("lang", "sv"))
                invalidate_status_cache()
                self._send_json({"ok": True, "lang": saved})
            except Exception as e:
                self._send_json({"ok": False, "error": str(e)}, 400)
            return

        if parsed.path == "/api/quad9-lock":
            try:
                payload = json.loads(raw)
                ok, msg = set_force_quad9(bool(payload.get("enable", True)))
                invalidate_status_cache()
                self._send_json({"ok": ok, "msg": msg, "error": "" if ok else msg}, 200 if ok else 400)
            except Exception as e:
                self._send_json({"ok": False, "error": str(e)}, 500)
            return

        if parsed.path == "/api/browser-doh":
            try:
                payload = json.loads(raw)
                ok, msg = set_browser_doh_lock(bool(payload.get("enable", True)))
                invalidate_status_cache()
                self._send_json({"ok": ok, "msg": msg, "error": "" if ok else msg}, 200 if ok else 400)
            except Exception as e:
                self._send_json({"ok": False, "error": str(e)}, 500)
            return

        if parsed.path == "/api/dns-fallback":
            try:
                payload = json.loads(raw)
                ok, msg = set_dns_fallback(bool(payload.get("enable", False)))
                invalidate_status_cache()
                self._send_json({"ok": ok, "msg": msg, "error": "" if ok else msg}, 200 if ok else 400)
            except Exception as e:
                self._send_json({"ok": False, "error": str(e)}, 500)
            return

        if parsed.path == "/api/selftest":
            try:
                payload = json.loads(raw) if raw.strip() else {}
                self._send_json({"ok": True, "checks": run_selftest(payload.get("lang"))})
            except Exception as e:
                self._send_json({"ok": False, "error": str(e)}, 500)
            return

        if parsed.path == "/api/update":
            with UPDATE_LOCK:
                already_running = UPDATE_STATE["running"]
            if not already_running:
                threading.Thread(target=run_update_worker, daemon=True).start()
            self._send_json({"ok": True})
            return

        if parsed.path == "/api/layout":
            try:
                payload = json.loads(raw)
                if payload.get("reset"):
                    saved = save_layout(DEFAULT_COLS, DEFAULT_LAYOUT)
                else:
                    cols = payload.get("cols", DEFAULT_COLS)
                    tiles = payload.get("tiles", payload.get("layout", []))
                    saved = save_layout(cols, tiles)
                self._send_json({"ok": True, "layout": saved})
            except Exception as e:
                self._send_json({"ok": False, "error": str(e)}, 400)
            return

        if parsed.path == "/api/geoblock":
            try:
                payload = json.loads(raw)
                action = payload.get("action", "")
                cc = payload.get("country", "").strip().lower()
                if cc == "se":
                    self._send_json({"ok": False, "error": "Sverige (SE) kan inte blockeras av säkerhetsskäl."}, 400)
                    return
                if cc not in VALID_GEO_CODES:
                    self._send_json({"ok": False, "error": "Ogiltig landskod."}, 400)
                    return
                with GEO_LOCK:
                    if GEO_STATE["running"]:
                        self._send_json({"ok": False, "error": "En geoblock-uppdatering pågår redan."}, 409)
                        return

                current = set(load_geoblock_countries())
                if action == "add":
                    current.add(cc)
                elif action == "remove":
                    current.discard(cc)
                else:
                    self._send_json({"ok": False, "error": "Okänd åtgärd."}, 400)
                    return

                clean = save_geoblock_countries(current)
                invalidate_status_cache()
                threading.Thread(target=rebuild_geoblock_worker, args=(clean,), daemon=True).start()
                self._send_json({"ok": True, "countries": clean})
            except Exception as e:
                self._send_json({"ok": False, "error": str(e)}, 500)
            return

        if parsed.path == "/api/ip":
            try:
                payload = json.loads(raw)
                action = payload.get("action", "")
                ip = payload.get("ip", "").strip()
                try:
                    net = ipaddress.ip_network(ip, strict=False)
                    if net.version != 4:
                        raise ValueError("IPv4 only")
                except Exception:
                    self._send_json({"ok": False, "error": "Ogiltig IPv4-adress eller CIDR."}, 400)
                    return

                if action == "block":
                    subprocess.run(["sudo", "-n", "/usr/local/sbin/netguard-helper", "ip-manage", "add", "manual_block_v4", ip], check=True)
                elif action == "unblock":
                    subprocess.run(["sudo", "-n", "/usr/local/sbin/netguard-helper", "ip-manage", "del", "manual_block_v4", ip], check=True)
                elif action == "whitelist":
                    subprocess.run(["sudo", "-n", "/usr/local/sbin/netguard-helper", "ip-manage", "add", "whitelist_v4", ip], check=True)
                elif action == "unwhitelist":
                    subprocess.run(["sudo", "-n", "/usr/local/sbin/netguard-helper", "ip-manage", "del", "whitelist_v4", ip], check=True)
                else:
                    self._send_json({"ok": False, "error": "Okänd åtgärd."}, 400)
                    return

                invalidate_status_cache()
                self._send_json({"ok": True})
            except Exception as e:
                self._send_json({"ok": False, "error": str(e)}, 500)

        elif parsed.path == "/api/quarantine":
            try:
                payload = json.loads(raw)
                action = payload.get("action", "")
                fname = os.path.basename(payload.get("filename", ""))
                fpath = os.path.join(QUARANTINE_DIR, fname)

                if not fname or fname.startswith("."):
                    self._send_json({"ok": False, "error": "Ogiltigt filnamn."}, 400)
                    return

                if action == "delete":
                    res = subprocess.run(["sudo", "-n", "/usr/local/sbin/netguard-helper", "quarantine-delete", fname])
                    if res.returncode != 0:
                        self._send_json({"ok": False, "error": "Filen hittades inte i karantänen."}, 404)
                        return
                    invalidate_status_cache()
                    self._send_json({"ok": True})
                elif action == "restore":
                    sig_name = find_quarantine_signature(fname) or ""
                    note = "" if sig_name else "Signaturnamn hittades inte i loggarna. Filen återställdes, men ClamAV kan karantänera den igen vid nästa skanning."
                    res = subprocess.run(["sudo", "-n", "/usr/local/sbin/netguard-helper", "quarantine-restore", fname, sig_name])
                    if res.returncode != 0:
                        self._send_json({"ok": False, "error": "Kunde inte återställa filen från karantänen."}, 404)
                        return
                    invalidate_status_cache()
                    self._send_json({"ok": True, "note": note})
                else:
                    self._send_json({"ok": False, "error": "Okänd karantänåtgärd."}, 400)
            except Exception as e:
                self._send_json({"ok": False, "error": str(e)}, 500)
        else:
            self.send_error(404)

class ThreadedHTTPServer(socketserver.ThreadingMixIn, http.server.HTTPServer):
    allow_reuse_address = True

if __name__ == "__main__":
    threading.Thread(target=traffic_sampler, daemon=True).start()
    threading.Thread(target=background_notifier, daemon=True).start()
    with ThreadedHTTPServer((HOST, PORT), NetGuardHandler) as httpd:
        print(f"NetGuard UI v5.5.2 körs lokalt på http://{HOST}:{PORT}")
        httpd.serve_forever()
PYEOF

    chown root:netguard /opt/netguard-ui/app.py
    chmod 750 /opt/netguard-ui/app.py
    if ! python3 -m py_compile /opt/netguard-ui/app.py; then
        msg "      FEL: Syntaxfel i /opt/netguard-ui/app.py. Avbryter omstart av netguard-ui." \
            "      ERROR: Syntax error in /opt/netguard-ui/app.py. Aborting service restart." >&2
        exit 1
    fi
    mkdir -p /etc/iptables /etc/systemd/resolved.conf.d /etc/firefox/policies /etc/opt/chrome/policies/managed /etc/chromium/policies/managed /etc/brave/policies/managed /var/quarantine /var/lib/clamav
    cat << 'SEOF' > /etc/systemd/system/netguard-ui.service
[Unit]
Description=NetGuard Lokal Säkerhets-, Tiles-, Karta- och GeoIP-UI (127.0.0.1:8765)
After=network.target ufw.service ipset-restore.service

[Service]
Type=simple
User=netguard
Group=netguard
SupplementaryGroups=systemd-journal adm
ExecStart=/usr/bin/python3 /opt/netguard-ui/app.py
Restart=always
RestartSec=3
PrivateTmp=true
ProtectSystem=full
ProtectKernelTunables=true
ProtectKernelModules=true
ProtectControlGroups=true
RestrictAddressFamilies=AF_INET AF_INET6 AF_UNIX AF_NETLINK
ReadWritePaths=/var/lib/netguard-ui /etc/iptables /etc/systemd/resolved.conf.d /etc/firefox/policies /etc/opt/chrome/policies/managed /etc/chromium/policies/managed /etc/brave/policies/managed /etc/hosts /var/quarantine /var/lib/clamav

[Install]
WantedBy=multi-user.target
SEOF

    cat << 'UEOF' > /etc/systemd/system/ubuntu-security-update.service
[Unit]
Description=Automatisk uppdatering av NetGuard blocklistor & ClamAV
After=network-online.target
Wants=network-online.target

[Service]
Type=oneshot
ExecStart=/usr/local/bin/ubuntu_security update
UEOF

    cat << 'TEOF' > /etc/systemd/system/ubuntu-security-update.timer
[Unit]
Description=Kör ubuntu_security update måndagar och torsdagar

[Timer]
OnCalendar=Mon,Thu 04:00
RandomizedDelaySec=30m
Persistent=true

[Install]
WantedBy=timers.target
TEOF

    systemctl daemon-reload
    systemctl enable --now netguard-ui.service
    systemctl restart netguard-ui.service
    systemctl enable --now ubuntu-security-update.timer

    APP_DIR="$TARGET_HOME/.local/share/applications"
    mkdir -p "$APP_DIR"
    cat << 'DEOF' > "$APP_DIR/netguard-ui.desktop"
[Desktop Entry]
Name=NetGuard UI (Säkerhet, Tiles & Karta)
Comment=Öppna lokal säkerhetsöversikt på 127.0.0.1:8765
Exec=xdg-open http://127.0.0.1:8765
Icon=security-high
Terminal=false
Type=Application
Categories=System;Security;Network;
DEOF
    chown "$TARGET_USER:$TARGET_USER" "$APP_DIR/netguard-ui.desktop"

    msg "      Klart! NetGuard UI v5.5.2 körs på: http://127.0.0.1:8765" \
        "      Done! NetGuard UI v5.5.2 is running at: http://127.0.0.1:8765"
else
    msg "      Hoppade över steg 5." "      Skipped step 5."
fi

# ------------------------------------------------------------------------------
# 6. NÄTVERKSÖVERSIKT / NETWORK OVERVIEW (Skrivskyddad / Read-Only)
# ------------------------------------------------------------------------------
echo ""
echo "-----------------------------------------------------------------"
msg "[6/9] NÄTVERKSÖVERSIKT (Skrivskyddad kontroll)" \
    "[6/9] NETWORK OVERVIEW (Read-Only Check)"
echo "-----------------------------------------------------------------"
msg "Vad det är: Visar nätverkskort, DNS-status, lyssnande portar, anslutningar och UFW utan att ändra något." \
    "What it is: Displays interfaces, DNS status, listening ports, active connections, and UFW without changing anything."

if confirm "Vill du visa nätverksöversikten nu?" "Show network overview now?"; then
    echo "--- Interfaces ---"
    ip -brief addr
    echo ""
    echo "--- DNS ---"
    resolvectl status | grep -E "Current DNS|DNS Servers|DNSOverTLS" | head -n 10 || true
    echo ""
    echo "--- Listening Ports ---"
    ss -tulpn
    echo ""
    echo "--- Established Connections ---"
    ss -tupn state established
    echo ""
    echo "--- UFW Status ---"
    ufw status verbose
else
    msg "      Hoppade över steg 6." "      Skipped step 6."
fi

# ------------------------------------------------------------------------------
# 7. CLAMAV (LÄTTVIKTIG DAGLIG SKANNING — 0 MB RAM I VILA)
# ------------------------------------------------------------------------------
echo ""
echo "-----------------------------------------------------------------"
msg "[7/9] CLAMAV ANTIVIRUS (Lättviktig daglig skanning, 0 MB i vila)" \
    "[7/9] CLAMAV ANTIVIRUS (Lightweight Daily Scan, 0 MB RAM Idle)"
echo "-----------------------------------------------------------------"
msg "Vad det är: Installerar endast clamav (0 MB RAM i vila) med daglig skanning av $TARGET_HOME + automatisk skanning och skrivbordsnotis för nya filer i $DOWNLOAD_DIR." \
    "What it is: Installs only clamav (0 MB RAM idle) with a daily scan of $TARGET_HOME + automatic scan and desktop notifications for new files in $DOWNLOAD_DIR."

if confirm "Vill du aktivera lättviktig daglig ClamAV-skanning?" \
           "Enable lightweight daily ClamAV scanning?"; then
    apt-get update -qq
    apt-get install -y -qq clamav libnotify-bin

    systemctl disable --now clamonacc.service clamav-daemon.service clamav-daemon.socket 2>/dev/null || true
    rm -f /etc/systemd/system/clamonacc.service
    if [[ -f /etc/clamav/clamd.conf ]]; then
        sed -i '/# === NETGUARD CLAMAV START ===/,/# === NETGUARD CLAMAV END ===/d' /etc/clamav/clamd.conf
    fi

    mkdir -p /var/quarantine /var/log/ubuntu-security-suite
    chmod 700 /var/quarantine

    systemctl stop clamav-freshclam >/dev/null 2>&1 || true
    freshclam --quiet || true
    systemctl start clamav-freshclam >/dev/null 2>&1 || true

    cat << EOF > /etc/systemd/system/clamav-daily-scan.service
[Unit]
Description=Daglig lättviktig ClamAV-skanning av $TARGET_HOME

[Service]
Type=oneshot
Nice=15
IOSchedulingClass=idle
ExecStart=/bin/bash -c 'mkdir -p /var/log/ubuntu-security-suite && find /var/log/ubuntu-security-suite -name "daily-scan-*.log" -mtime +30 -delete 2>/dev/null || true; /usr/bin/clamscan -r -i --move=/var/quarantine --exclude-dir="^${TARGET_HOME}/\.(ollama|android|gradle|cache|local/share/Steam|local/share/Trash)" "${TARGET_HOME}" > /var/log/ubuntu-security-suite/daily-scan-\$(date +%%F).log'
EOF

    cat << 'EOF' > /etc/systemd/system/clamav-daily-scan.timer
[Unit]
Description=Kör lättviktig ClamAV hemkatalog-skanning en gång per dag

[Timer]
OnCalendar=daily
RandomizedDelaySec=15m
Persistent=true

[Install]
WantedBy=timers.target
EOF

    cat << EOF > /usr/local/bin/netguard-scan-downloads.sh
#!/bin/bash
set -u

TARGET_USER="${TARGET_USER}"
TARGET_UID="${TARGET_UID}"
DL_DIR="${DOWNLOAD_DIR}"
STATE_FILE="/var/lib/netguard-ui/scanned_downloads.txt"
LAST_SCAN_FILE="/var/lib/netguard-ui/last_download_scan.json"
LOG_FILE="/var/log/ubuntu-security-suite/download-scan.log"
LANG_FILE="/var/lib/netguard-ui/lang.json"

mkdir -p /var/quarantine /var/lib/netguard-ui /var/log/ubuntu-security-suite
touch "\$STATE_FILE"

IS_EN=0
if [[ -f "\$LANG_FILE" ]] && grep -q '"en"' "\$LANG_FILE"; then
    IS_EN=1
fi

notify_user() {
    local urgency="\$1"
    local title="\$2"
    local body="\$3"
    local dbus="/run/user/\${TARGET_UID}/bus"
    [[ -S "\$dbus" ]] || return 0
    sudo -u "\$TARGET_USER" env DISPLAY=:0 DBUS_SESSION_BUS_ADDRESS="unix:path=\$dbus" \
        notify-send -u "\$urgency" -i security-high "\$title" "\$body" 2>/dev/null || true
}

for f in "\$DL_DIR"/*; do
    [[ -f "\$f" ]] || continue
    fname=\$(basename "\$f")
    [[ "\$fname" == .* || "\$fname" == *.part || "\$fname" == *.crdownload || "\$fname" == *.tmp ]] && continue

    sig=\$(stat -c '%n|%s|%Y' "\$f" 2>/dev/null) || continue
    grep -Fxq "\$sig" "\$STATE_FILE" && continue

    echo "\$sig" >> "\$STATE_FILE"

    if [[ \$IS_EN -eq 1 ]]; then
        notify_user normal "NetGuard ClamAV" "Scanning file \"\$fname\" in ./downloads"
    else
        notify_user normal "NetGuard ClamAV" "Söker igenom fil \"\$fname\" i ./downloads"
    fi

    rc=0
    /usr/bin/clamscan -i --no-summary --move=/var/quarantine "\$f" >> "\$LOG_FILE" 2>&1 || rc=\$?

    scan_time=\$(date '+%Y-%m-%d %H:%M:%S')
    scan_result="error"
    if [[ \$rc -eq 1 ]]; then
        scan_result="threat"
        if [[ \$IS_EN -eq 1 ]]; then
            notify_user critical "NetGuard ClamAV — THREAT DETECTED!" "File \"\$fname\" was moved to quarantine. Open NetGuard UI to review."
        else
            notify_user critical "NetGuard ClamAV — HOT UPPTÄCKT!" "Filen \"\$fname\" flyttades till karantän. Öppna NetGuard UI för att granska."
        fi
    elif [[ \$rc -eq 0 ]]; then
        scan_result="clean"
        if [[ \$IS_EN -eq 1 ]]; then
            notify_user low "NetGuard ClamAV" "File \"\$fname\" is clean."
        else
            notify_user low "NetGuard ClamAV" "Filen \"\$fname\" är ren."
        fi
    fi

    python3 -c 'import json, sys; open(sys.argv[1], "w", encoding="utf-8").write(json.dumps({"filename": sys.argv[2], "time": sys.argv[3], "result": sys.argv[4]}))' "\$LAST_SCAN_FILE" "\$fname" "\$scan_time" "\$scan_result" 2>/dev/null || true
    chmod 644 "\$LAST_SCAN_FILE" 2>/dev/null || true
done
EOF
    chmod 755 /usr/local/bin/netguard-scan-downloads.sh

    find "$DOWNLOAD_DIR" -maxdepth 1 -type f -exec stat -c '%n|%s|%Y' {} + > /var/lib/netguard-ui/scanned_downloads.txt 2>/dev/null || touch /var/lib/netguard-ui/scanned_downloads.txt
    chmod 644 /var/lib/netguard-ui/scanned_downloads.txt

    cat << 'EOF' > /etc/systemd/system/netguard-downloads.service
[Unit]
Description=NetGuard automatisk ClamAV-skanning av nya nedladdningar

[Service]
Type=oneshot
Nice=15
IOSchedulingClass=idle
ExecStart=/usr/local/bin/netguard-scan-downloads.sh
EOF

    cat << EOF > /etc/systemd/system/netguard-downloads.path
[Unit]
Description=Övervaka $DOWNLOAD_DIR efter nya filer (0 MB RAM i vila)

[Path]
PathChanged=$DOWNLOAD_DIR

[Install]
WantedBy=multi-user.target
EOF

    cat << 'EOF' > /etc/logrotate.d/ubuntu-security-suite
/var/log/ubuntu-security-suite/download-scan.log {
    weekly
    rotate 4
    compress
    missingok
    notifempty
    create 0640 root adm
}
EOF

    systemctl daemon-reload
    systemctl enable --now clamav-daily-scan.timer
    systemctl enable --now netguard-downloads.path
    msg "      Klart! Daglig ClamAV-skanning + automatisk nedladdningsvakt med notis ($DOWNLOAD_DIR) aktiverad." \
        "      Done! Daily ClamAV scan + automatic Downloads watcher with notifications ($DOWNLOAD_DIR) enabled."

    if confirm "Vill du även köra en första skanning av $TARGET_HOME direkt nu?" \
               "Run an initial scan of $TARGET_HOME right now?"; then
        LOGFILE="/var/log/ubuntu-security-suite/manual-scan-$(date +%F_%H%M).log"
        clamscan -r -i --move=/var/quarantine \
          --exclude-dir="^${TARGET_HOME}/\.(ollama|android|gradle|cache|local/share/Steam|local/share/Trash)" \
          "$TARGET_HOME" | tee "$LOGFILE" || true
        echo "      Log: $LOGFILE"
    fi
else
    msg "      Hoppade över steg 7." "      Skipped step 7."
fi

# ------------------------------------------------------------------------------
# 8. WIREGUARD VPN
# ------------------------------------------------------------------------------
echo ""
echo "-----------------------------------------------------------------"
msg "[8/9] WIREGUARD VPN (Importera .conf-fil)" \
    "[8/9] WIREGUARD VPN (Import .conf Profile)"
echo "-----------------------------------------------------------------"
msg "Vad det är: Installerar wireguard-tools och importerar en vanlig .conf-fil (Mullvad, Proton VPN m.fl.) i NetworkManager." \
    "What it is: Installs wireguard-tools and imports a standard .conf file (Mullvad, Proton VPN, etc.) into NetworkManager."

if confirm "Vill du importera en WireGuard .conf-fil nu?" \
           "Import a WireGuard .conf file now?"; then
    apt-get update -qq
    apt-get install -y -qq wireguard-tools

    echo ""
    if [[ "$UI_LANG" == "en" ]]; then
        read -r -e -p ">>> Path to your WireGuard .conf file (e.g. $DOWNLOAD_DIR/wg-se.conf): " WG_FILE
    else
        read -r -e -p ">>> Sökväg till din WireGuard .conf-fil (t.ex. $DOWNLOAD_DIR/wg-se.conf): " WG_FILE
    fi
    WG_FILE="${WG_FILE/#\~/$TARGET_HOME}"

    if [[ ! -f "$WG_FILE" ]]; then
        msg "      Fel: Hittade ingen fil på '$WG_FILE'." "      Error: File not found at '$WG_FILE'." >&2
    elif ! grep -q "^\[Interface\]" "$WG_FILE" || ! grep -q "^\[Peer\]" "$WG_FILE"; then
        msg "      Fel: Filen saknar [Interface] eller [Peer]." "      Error: File missing [Interface] or [Peer]." >&2
    else
        WG_NAME=$(basename "$WG_FILE" .conf)
        nmcli connection delete "$WG_NAME" >/dev/null 2>&1 || true
        nmcli connection import type wireguard file "$WG_FILE"
        msg "      Klart! Profilen '$WG_NAME' är importerad." "      Done! Profile '$WG_NAME' imported."

        if confirm "Vill du ansluta till '$WG_NAME' direkt nu?" "Connect to '$WG_NAME' right now?"; then
            nmcli connection up "$WG_NAME"
            wg show interfaces
        fi
    fi
else
    msg "      Hoppade över steg 8." "      Skipped step 8."
fi

# ------------------------------------------------------------------------------
# 9. KÄRNHÄRDNING / KERNEL HARDENING (sysctl)
# ------------------------------------------------------------------------------
echo ""
echo "-----------------------------------------------------------------"
msg "[9/9] KÄRNHÄRDNING (/etc/sysctl.d/zz-netguard.conf)" \
    "[9/9] KERNEL HARDENING (/etc/sysctl.d/zz-netguard.conf)"
echo "-----------------------------------------------------------------"
msg "Vad det är: Skärper kärnans nätverks- och säkerhetsparametrar (rp_filter=2, syncookies, dmesg/kptr-skydd) utan att störa spel eller VPN." \
    "What it is: Tightens kernel networking & security parameters (rp_filter=2, syncookies, dmesg/kptr restrictions) without breaking gaming or VPN."

if confirm "Vill du aktivera kärnhärdning via sysctl?" \
           "Enable kernel hardening via sysctl?"; then
    rm -f /etc/sysctl.d/99-netguard.conf
    cat << 'EOF' > /etc/sysctl.d/zz-netguard.conf
net.ipv4.conf.all.rp_filter = 2
net.ipv4.conf.default.rp_filter = 2
net.ipv4.tcp_syncookies = 1
net.ipv4.conf.all.accept_redirects = 0
net.ipv6.conf.all.accept_redirects = 0
net.ipv4.conf.all.send_redirects = 0
kernel.kptr_restrict = 2
kernel.dmesg_restrict = 1
EOF
    sysctl --system >/dev/null 2>&1 || sysctl -p /etc/sysctl.d/zz-netguard.conf
    ACTUAL_RP=$(sysctl -n net.ipv4.conf.all.rp_filter 2>/dev/null || echo "")
    if [[ "$ACTUAL_RP" != "2" ]]; then
        msg "      OBS: net.ipv4.conf.all.rp_filter blev '$ACTUAL_RP' istället för '2' (överskriven av annan fil):" \
            "      NOTE: net.ipv4.conf.all.rp_filter is '$ACTUAL_RP' instead of '2' (overridden by another file):"
        grep -rn "rp_filter" /etc/sysctl.conf /etc/sysctl.d/ /etc/ufw/sysctl.conf 2>/dev/null || true
    else
        msg "      Klart! Kärnhärdning (sysctl) är aktiv (rp_filter=2)." \
            "      Done! Kernel hardening (sysctl) is active (rp_filter=2)."
    fi
else
    msg "      Hoppade över steg 9." "      Skipped step 9."
fi

echo ""
echo "================================================================="
msg " FÄRDIGT! Öppna http://127.0.0.1:8765 för NetGuard UI v5.5.2." \
    " DONE! Open http://127.0.0.1:8765 for NetGuard UI v5.5.2."
msg " Uppdatera alla listor när som helst: sudo ubuntu_security update" \
    " Update all lists anytime: sudo ubuntu_security update"
echo "================================================================="
