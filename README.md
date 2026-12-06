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
