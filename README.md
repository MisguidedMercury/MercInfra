# MercInfra

**Mercury's Endgame NixOS Infrastructure** — a modular, purely declarative NixOS + Home Manager + Disko flake spanning a gaming desktop, a developer laptop, an offsite Raspberry Pi 5, and a drop-in future home server.

Built around **Btrfs + LUKS2**, a **Solitude-themed Limine bootloader**, a **NixOS BGRT Plymouth splash screen**, **Tailscale mesh networking**, **Cockpit** across every host, **Omarchy Solitude** aesthetics, and **Google Fonts**.

---

## Quick Install (NixOS Live ISO)

Boot the target machine from the **NixOS Minimal (or Graphical) Live ISO** (for Raspberry Pi 5, boot the [nixos-raspberrypi installer SD image](https://github.com/nvmd/nixos-raspberrypi)), connect to the internet, and copy/paste:

```bash
sudo nix --extra-experimental-features "nix-command flakes" run github:MisguidedMercury/MercInfra#install
```

**Alternative (direct script via curl):**

```bash
curl -fsSL https://raw.githubusercontent.com/MisguidedMercury/MercInfra/main/scripts/install.sh | sudo bash
```

**Non-interactive flags (optional):**

```bash
sudo nix --extra-experimental-features "nix-command flakes" run github:MisguidedMercury/MercInfra#install -- --host Desktop --disk /dev/nvme0n1
```

### What the Installer Automates
1. Prompts you to pick a host (`Desktop`, `Laptop`, `RPi`, or `Server`) and target block device (with an explicit `YES` confirmation before touching any disk).
2. Prompts for your LUKS encryption passphrase and configures host-specific unlock:
   - **`Desktop` & `Server`**: Enrolls TPM2 (PCRs `0+7`) for passwordless encrypted boots with your passphrase as recovery fallback.
   - **`Laptop`**: Strict interactive LUKS passphrase prompt at the NixOS Plymouth splash screen.
   - **`RPi`**: Generates a 4096-byte local keyfile on `/boot/firmware/luks.key` (LUKS slot 1) embedded into initrd for zero-touch offsite reboots, with your passphrase in slot 0 as recovery fallback.
3. Runs **Disko** (`destroy,format,mount`) to partition GPT + 1G FAT32 `/boot` (or `/boot/firmware`) + LUKS2 + compressed **Btrfs** subvolumes (`/@`, `/@home`, `/@nix`, `/@persist`, `/@log`, and `/@srv` on `RPi`/`Server`).
4. Runs `nixos-generate-config --no-filesystems` into `hosts/<Host>/hardware-configuration.nix` (and auto-detects Intel/NVIDIA PCI Bus IDs on `Laptop`).
5. Installs NixOS from the flake and copies the repository into `/home/mercury/MercInfra` so `rebuild` works immediately after reboot.

---

## Fleet Overview

| Host | Hardware | Arch | Desktop / UI | LUKS Unlock | Primary Role |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **`Desktop`** | Ryzen 5 5600X + Intel Arc B570 | `x86_64` | **COSMIC Desktop** + COSMIC Greeter | **TPM2 auto-unlock** (passphrase fallback) | Gaming (Steam + ProtonPlus) & Browsing |
| **`Laptop`** | Core i5-11500H + RTX 3050 Ti (PRIME offload) | `x86_64` | **COSMIC Desktop** + COSMIC Greeter | **Passphrase typed at boot** | Dev (Rust, Blood, Dart/Flutter, Python), Light Gaming, Media Consumption |
| **`RPi`** | Raspberry Pi 5 (8GB) | `aarch64` | Headless + Cockpit + Caddy Portal | **Unattended local keyfile** (offsite-ready) | Offsite Media Stack + AdGuard Home → Future DNS & Flutter Control Plane |
| **`Server`** | Future Home Server / Mini PC | `x86_64` | Headless + Cockpit + Caddy Portal + KVM | **TPM2 auto-unlock** (passphrase fallback) | Dedicated Media Stack + Virtual Machines (KVM/libvirt) |

**Shared across all four hosts:**
- **User:** `mercury` (initial bootstrap password: `chloe`, shell: `zsh`)
- **Timezone / Locale:** `America/Chicago` / `en_US.UTF-8`
- **Mesh VPN:** **Tailscale** (`tailscale0` trusted in firewall)
- **Web Management:** **Cockpit** on port `9090` (with `cockpit-files`, `cockpit-podman`, and `cockpit-machines` on KVM hosts)
- **Telemetry Hook:** Prometheus `node_exporter` on port `9100` over Tailscale (ready for the future Flutter control plane!)
- **Filesystem:** Btrfs (`compress=zstd:1`, `noatime`, monthly auto-scrub) + weekly `fstrim` + `zramSwap` + `systemd-oomd`
- **Theme & Typography:** **Omarchy Solitude** (`#101315`, `#cacccc`, `#798186`, `#de6145`) + **Google Fonts** (`Inter`, `JetBrains Mono`, `Space Grotesk`, `Fira Code`, `Newsreader`)

---

## First-Boot Post-Install Checklist

After rebooting into your freshly installed host:

1. **Log in** as `mercury` with initial password `chloe`.
2. **Immediately change your password** (remember this repo is public!):
   ```bash
   passwd
   ```
3. **Connect to Tailscale:**
   ```bash
   sudo tailscale up
   ```
4. **Authenticate GitHub (stays attached to Git permanently):**
   ```bash
   gh auth login
   ```
   *(Git is declaratively wired to `gh auth git-credential` and GNOME Keyring unlocks automatically at COSMIC login, so `git push`/`pull` stays authenticated across reboots and rebuilds.)*
5. **Verify Cockpit from your phone or another Tailscale device:**
   Open `http://<host>:9090` (e.g., `http://desktop:9090`, `http://laptop:9090`, `http://rpi:9090`).
6. **Desktop / Server TPM2 check (if not enrolled during Live ISO):**
   ```bash
   sudo systemd-cryptenroll --tpm2-device=auto --tpm2-pcrs=0+7 /dev/disk/by-partlabel/disk-main-luks
   ```
7. **Gaming (Desktop & Laptop):**
   - Launch **ProtonPlus** to download the latest **CachyOS Proton** builds into Steam.
   - On **Laptop**, launch games on the RTX 3050 Ti with Steam launch options:
     ```text
     nvidia-offload gamemoderun %command%
     ```
   - On **Desktop**, launch games with:
     ```text
     gamemoderun %command%
     ```
8. **Zed + Blood Syntax Highlighting (Laptop):**
   - `blood` (`v0.0.28`) and `blood lsp` are pre-installed and wired into Zed & Helix.
   - To enable Blood syntax highlighting in Zed, press `Ctrl+Shift+P` → **`zed: install dev extension`** → select `~/.local/share/mercinfra/blood-zed-ext`.

---

## Self-Hosted Services & Pi → Server Migration

On `RPi` (and `Server`), **Caddy** hosts a Solitude-styled **MercInfra Service Portal** at **`http://rpi/`** (over Tailscale) with one-click links to every active service—no ports to memorize on your phone!

| Service | Purpose | Port | Role Module |
| :--- | :--- | :--- | :--- |
| **Service Portal** | Solitude landing page linking all active services | `80` | `services/reverse-proxy.nix` |
| **Cockpit** | Web system, file, container, and VM management | `9090` | `core/cockpit.nix` |
| **AdGuard Home** | Network-wide DNS & ad-blocking (`DNSStubListener=no`) | `3000` (UI), `53` (DNS) | `services/adguard.nix` |
| **Jellyfin** | Movies, TV shows, and anime streaming | `8096` | `services/media-stack.nix` |
| **Audiobookshelf** | Audiobooks & podcasts | `8000` | `services/media-stack.nix` |
| **Navidrome** | Music library & Subsonic streaming | `4533` | `services/media-stack.nix` |
| **Kavita** | Books, comics, and manga (auto-generates TokenKey) | `5000` | `services/media-stack.nix` |
| **Seerr** | Unified media requests for Jellyfin | `5055` | `services/media-stack.nix` |
| **Sonarr** | TV & anime automation | `8989` | `services/media-stack.nix` |
| **Radarr** | Movie automation | `7878` | `services/media-stack.nix` |
| **Lidarr** | Music automation | `8686` | `services/media-stack.nix` |
| **Prowlarr** | Indexer management | `9696` | `services/media-stack.nix` |
| **Bazarr** | Subtitle automation | `6767` | `services/media-stack.nix` |
| **qBittorrent** | Download client | `8080` | `services/media-stack.nix` |

### Unified Media Directory Layout (`/srv/media`)
All media services share the `media` Unix group and use a TRaSH-Guides directory layout under `/srv/media` so *arr imports use instant zero-copy Btrfs hardlinks:
```text
/srv/media/
├── movies/
├── tv/
├── anime/
├── music/
├── audiobooks/
├── podcasts/
├── books/
├── comics/
└── downloads/
    ├── complete/
    └── incomplete/
```

### Migrating Media from `RPi` to `Server` (Later)
When your dedicated Mini PC / Home Server arrives:
1. Install `Server` using the Live ISO command (`--host Server`). `merc.services.mediaStack.enable` is already `true` on `Server`!
2. Sync your media and service databases from `RPi` to `Server` over Tailscale:
   ```bash
   sudo rsync -aHAX --info=progress2 /srv/media/ mercury@server:/srv/media/
   ```
3. In [`hosts/RPi/default.nix`](hosts/RPi/default.nix), flip one line:
   ```nix
   merc.services.mediaStack.enable = false;
   ```
4. Rebuild `RPi` (`./scripts/merc-rebuild.sh RPi rpi`). `RPi` now stays lean as your dedicated **AdGuard Home DNS** + **MercInfra Flutter Control Plane** host!

---

## Development Stack & Editors (`Laptop`)

### Languages & Built-in LSPs
| Language | Toolchain | LSP / Formatter (Zed & Helix) |
| :--- | :--- | :--- |
| **Rust** | `rustup`, `cargo`, `clippy`, `rustfmt`, `cargo-nextest`, `bacon` | `rust-analyzer` (clippy on save) |
| **Blood** | `pkgs.blood` (`v0.0.28` + `blood-dev` + `clang`/`lld`) | `blood lsp` + bundled Zed extension |
| **Dart / Flutter** | `flutter`, `dart`, `chromium` (Web), `gtk3`/`cmake`/`ninja` (Linux), `android-tools` | `dart language-server` |
| **Python** | `python3`, `uv` | `basedpyright` + `ruff` |
| **Nix** | `nh`, `nixfmt-tree`, `sops`, `age` | `nixd` + `nixfmt` |

### Helix Quick-Start Cheatsheet
Helix (`hx`) is pre-configured across every host with the Solitude theme and approachable bindings:
- `i` — Enter **Insert** mode (`Esc` returns to **Normal** mode)
- `Ctrl+S` or `Space w` — Save file
- `Ctrl+Q` or `Space q` — Quit
- `Space f` — Fuzzy-find file in project
- `Space /` — Global ripgrep search
- `Space k` — Hover LSP docs (`g d` = go to definition, `Space a` = code actions)

---

## Theme, Wallpapers & Custom Fastfetch

- **Single Source of Truth:** [`lib/solitude.nix`](lib/solitude.nix) defines every hex color from [Omarchy Solitude](https://github.com/HANCORE-linux/omarchy-solitude-theme) (`#101315` bg, `#cacccc` fg, `#798186` slate accent, `#de6145` terracotta ember) and Google Fonts (`Inter`, `JetBrains Mono`, `Space Grotesk`).
- **Themed everywhere:** Limine bootloader, Kitty, Zsh/Starship, Fastfetch, Zed, Helix, btop, Delta, Lazygit, and the Caddy Service Portal.
- **Wallpapers:** Drop images into [`wallpapers/`](wallpapers/), run `git add wallpapers/`, and rebuild. They appear automatically in `~/Pictures/Wallpapers` on `Desktop` and `Laptop`.
- **Custom Fastfetch (`ff`):** Solitude-colored NixOS logo, **dynamic OS Age** (calculated from `/` birth time), Uptime, Kernel, Shell, WM/DE, CPU/GPU, RAM, Disk, and live Tailscale Mesh IP.

---

## Sensible Aliases & Defaults

| Category | Aliases |
| :--- | :--- |
| **NixOS / Fleet** | `rebuild` / `nrs` (`nh os switch ~/MercInfra`), `nrt` (test), `nrb` (boot), `nru` (flake update + switch), `ncg` (clean old generations), `mconf` (open MercInfra in Zed/Helix) |
| **Modern CLI** | `ls` / `ll` / `la` / `lt` (`eza`), `cat` (`bat`), `grep` (`rg`), `find` (`fd`), `top` (`btop`), `cd` (`zoxide`), `ff` (`fastfetch`) |
| **Git** | `g`, `gs`, `ga`, `gaa`, `gc`, `gcm`, `gp`, `gpl`, `gd`, `gds`, `gl`, `gco`, `gsw`, `gb`, `lg` (`lazygit`) |
| **Tailscale & SSH** | `ts`, `tsip`, `tsup`, `ssh-desktop`, `ssh-laptop`, `ssh-rpi`, `ssh-server` |
| **Dev (Laptop)** | `b` (`blood`), `br`, `bt`, `bc` · `cr`, `ct`, `cck`, `ccl` (Cargo) · `fl`, `flr`, `flt` (Flutter) · `py`, `uvr` (`uv run`) |
| **Systemd / Net** | `sc` (`sudo systemctl`), `scu`, `jctl`, `ports` (`ss -tulanp`), `myip` |

---

## Repository Architecture

```text
MercInfra/
├── flake.nix                         # flake-parts entrypoint, inputs, hosts, installer app
├── lib/
│   ├── default.nix                   # mkHost (x86_64) & mkRpiHost (aarch64) builders
│   └── solitude.nix                  # Omarchy Solitude palette + Google Fonts single source of truth
├── pkgs/blood/default.nix            # Declarative Nix package for Blood v0.0.28 + `blood lsp`
├── wallpapers/                       # Your wallpaper collection (linked to ~/Pictures/Wallpapers)
├── hosts/
│   ├── Desktop/                      # Ryzen 5600X + Arc B570 | COSMIC | Gaming | LUKS+TPM2
│   ├── Laptop/                       # i5-11500H + RTX 3050 Ti | COSMIC | Dev | LUKS passphrase
│   ├── RPi/                          # Raspberry Pi 5 8GB | Media + AdGuard | LUKS keyfile
│   └── Server/                       # Future Home Server | Media + KVM | LUKS+TPM2
├── modules/
│   ├── nixos/
│   │   ├── core/                     # nix, locale, users, networking/tailscale, limine/plymouth, btrfs, fonts, cockpit, sops
│   │   ├── hardware/                 # amd-cpu, intel-cpu, intel-arc, nvidia-prime, rpi5
│   │   ├── desktop/                  # common, cosmic (shared across Desktop & Laptop)
│   │   ├── gaming/                   # Steam, ProtonPlus, GameMode, Gamescope, MangoHud
│   │   ├── dev/                      # virtualization (libvirtd/QEMU/KVM + swtpm)
│   │   └── services/                 # media-stack, adguard, reverse-proxy, merc-control-plane
│   └── home/
│       ├── core/                     # zsh/starship/aliases, kitty, fastfetch (OS age), git/delta, firefox/discord/btop
│       └── dev/                      # Rust/Blood/Dart/Flutter/Python toolchains, Zed (all LSPs), Helix
├── secrets/                          # sops-nix `.sops.yaml` template & setup guide
└── scripts/
    ├── install.sh                    # Automated Live ISO installer (Disko + Btrfs + LUKS)
    └── merc-rebuild.sh               # Local rebuild & remote Tailscale deploy helper
```

---

## Extending MercInfra

- **Add a new host:** Copy `hosts/Server/` to `hosts/<NewHost>/`, add a `mkHost` entry in `flake.nix`, and run the installer.
- **Swap to a future custom compositor (DenialWM-style):** Create `modules/nixos/desktop/my-wm.nix`, then swap the single import line in `hosts/Laptop/default.nix` or `hosts/Desktop/default.nix`.
- **Add encrypted secrets:** Follow [`secrets/README.md`](secrets/README.md) to enroll age keys and flip `merc.sops.enable = true`.
- **Future Flutter Control Plane:** Every host already exposes Prometheus `node_exporter` metrics on port `9100` (over Tailscale), `systemd` over SSH/D-Bus, and `libvirtd` on KVM hosts (`Laptop`/`Server`). When we build the Flutter web app, we'll package it under `pkgs/` and toggle `merc.services.controlPlane.enableDashboard = true;` on `RPi`.

---

## Maintenance & Troubleshooting

```bash
# Rebuild current host
rebuild

# Update all flake inputs (nixpkgs, home-manager, disko, blood-src, etc.) & rebuild
nru

# Deploy RPi remotely from Laptop over Tailscale
./scripts/merc-rebuild.sh RPi rpi

# Clean old Nix generations older than 7 days (keep last 5)
ncg

# Verify Intel Arc B570 hardware acceleration (Desktop)
vulkaninfo --summary && vainfo

# Verify NVIDIA PRIME offload (Laptop)
nvidia-offload glxinfo | grep "OpenGL renderer"
```
