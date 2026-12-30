#!/usr/bin/env bash
# MercInfra Automated Live ISO Installer
# Partitions with Disko (Btrfs + LUKS2), generates hardware-configuration.nix,
# installs NixOS from the MercInfra flake, sets up host-specific LUKS unlock
# (TPM2 on Desktop/Server, passphrase on Laptop, unattended keyfile on RPi),
# and clones MercInfra into /home/mercury/MercInfra.
set -euo pipefail

REPO_URL="${MERC_REPO_URL:-https://github.com/MisguidedMercury/MercInfra.git}"
WORKDIR="/tmp/MercInfra"
KEY_FILE="/tmp/disko.key"
RPI_KEY_FILE="/tmp/rpi-luks.key"

cleanup() {
  rm -f "$KEY_FILE" "$RPI_KEY_FILE"
}
trap cleanup EXIT

# Colors (Solitude-inspired ANSI)
BOLD='\033[1m'
DIM='\033[2m'
EMBER='\033[38;2;222;97;69m'
SLATE='\033[38;2;121;129;134m'
RESET='\033[0m'

info()  { echo -e "${SLATE}==> ${BOLD}$*${RESET}"; }
warn()  { echo -e "${EMBER}!!  $*${RESET}"; }
error() { echo -e "${EMBER}ERR $*${RESET}" >&2; exit 1; }

if [[ "${EUID}" -ne 0 ]]; then
  error "Please run this installer as root (prefix with sudo)."
fi

HOST=""
DISK=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    --host) HOST="$2"; shift 2 ;;
    --disk) DISK="$2"; shift 2 ;;
    -h|--help)
      echo "Usage: merc-install [--host Desktop|Laptop|RPi|Server] [--disk /dev/nvme0n1]"
      exit 0
      ;;
    *) error "Unknown argument: $1" ;;
  esac
done

echo -e "${BOLD}"
echo "┌─────────────────────────────────────────────────────────────┐"
echo "│                 MercInfra // NixOS Installer                │"
echo "│       Btrfs + LUKS2 + Limine + Plymouth + Tailscale         │"
echo "└─────────────────────────────────────────────────────────────┘"
echo -e "${RESET}"

# ── 1. Select Host ───────────────────────────────────────────────────────────
if [[ -z "$HOST" ]]; then
  echo "Select the host profile to install:"
  echo "  1) Desktop  — Ryzen 5600X / Arc B570 | COSMIC | Gaming | LUKS + TPM2"
  echo "  2) Laptop   — i5-11500H / RTX 3050 Ti | Umbriel/Noctalia | Dev | LUKS Passphrase"
  echo "  3) RPi      — Raspberry Pi 5 8GB | Media Stack + AdGuard | LUKS Local Keyfile"
  echo "  4) Server   — Future Home Server | Media Stack + VMs | LUKS + TPM2"
  echo
  read -rp "Enter choice [1-4] or host name: " choice
  case "$choice" in
    1|Desktop|desktop) HOST="Desktop" ;;
    2|Laptop|laptop)   HOST="Laptop" ;;
    3|RPi|rpi)         HOST="RPi" ;;
    4|Server|server)   HOST="Server" ;;
    *) error "Invalid host selection: $choice" ;;
  esac
fi

case "$HOST" in
  Desktop|Laptop|RPi|Server) ;;
  *) error "Host must be one of: Desktop, Laptop, RPi, Server" ;;
esac
info "Selected host profile: ${HOST}"

# ── 2. Select Target Disk ────────────────────────────────────────────────────
echo
info "Available block devices:"
lsblk -d -p -n -o NAME,SIZE,MODEL,TRAN | grep -Ev 'loop|ram|sr[0-9]' || lsblk -d -p -o NAME,SIZE,MODEL,TRAN
echo

if [[ -z "$DISK" ]]; then
  read -rp "Enter target disk path (e.g. /dev/nvme0n1, /dev/sda, /dev/mmcblk0): " DISK
fi

[[ -b "$DISK" ]] || error "Block device not found: $DISK"

echo
warn "ALL DATA ON ${DISK} WILL BE PERMANENTLY DESTROYED!"
read -rp "Type YES in all caps to format ${DISK} and install ${HOST}: " confirm
[[ "$confirm" == "YES" ]] || error "Installation aborted."

# ── 3. LUKS Passphrase (and RPi keyfile) ─────────────────────────────────────
echo
if [[ "$HOST" == "Laptop" ]]; then
  info "Set the LUKS disk encryption passphrase (required at every boot on Laptop):"
else
  info "Set a LUKS recovery passphrase (auto-unlock will be configured for ${HOST}, passphrase is your fallback):"
fi

while true; do
  read -rsp "LUKS Passphrase: " pass1; echo
  read -rsp "Confirm Passphrase: " pass2; echo
  if [[ -n "$pass1" && "$pass1" == "$pass2" ]]; then
    umask 077
    printf '%s' "$pass1" > "$KEY_FILE"
    unset pass1 pass2
    break
  fi
  warn "Passphrases did not match or were empty. Please try again."
done

if [[ "$HOST" == "RPi" ]]; then
  info "Generating 4096-byte unattended LUKS keyfile for RPi offsite auto-unlock..."
  umask 077
  dd if=/dev/urandom of="$RPI_KEY_FILE" bs=1024 count=4 status=none
fi

# ── 4. Clone MercInfra into working directory ────────────────────────────────
info "Cloning MercInfra (${REPO_URL}) into ${WORKDIR}..."
rm -rf "$WORKDIR"
git clone --depth=1 "$REPO_URL" "$WORKDIR"
cd "$WORKDIR"

# Patch Disko target device cleanly for this machine
info "Setting Disko target device to ${DISK} in hosts/${HOST}/disko.nix..."
sed -i -E "s|device = lib\.mkDefault \"[^\"]+\";|device = lib.mkDefault \"${DISK}\";|" "hosts/${HOST}/disko.nix"

# ── 5. Partition, Encrypt, Format, and Mount via Disko ───────────────────────
info "Running Disko (destroy, format, mount) for ${HOST}..."
disko --mode destroy,format,mount "./hosts/${HOST}/disko.nix"

# Persist RPi keyfile onto the mounted /boot/firmware partition so initrd embeds it
if [[ "$HOST" == "RPi" ]]; then
  info "Installing unattended keyfile to /mnt/boot/firmware/luks.key..."
  install -m 0600 "$RPI_KEY_FILE" /mnt/boot/firmware/luks.key
fi

# Attempt immediate TPM2 enrollment on Desktop / Server if TPM2 is exposed in the Live ISO
TPM2_ENROLLED=false
if [[ "$HOST" == "Desktop" || "$HOST" == "Server" ]]; then
  LUKS_PART="/dev/disk/by-partlabel/disk-main-luks"
  if [[ -c /dev/tpmrm0 && -e "$LUKS_PART" ]]; then
    info "TPM2 detected! Enrolling TPM2 PCRs 0+7 for passwordless LUKS unlock..."
    if systemd-cryptenroll --tpm2-device=auto --tpm2-pcrs=0+7 --unlock-key-file="$KEY_FILE" "$LUKS_PART"; then
      TPM2_ENROLLED=true
      info "TPM2 auto-unlock enrolled successfully!"
    else
      warn "TPM2 enrollment inside Live ISO failed — you can run it right after first boot."
    fi
  else
    warn "TPM2 device not detected in Live ISO — enroll after first boot (command shown at end)."
  fi
fi

# ── 6. Generate Hardware Configuration (and detect Laptop PRIME Bus IDs) ─────
info "Generating hardware-configuration.nix (without filesystems, since Disko owns them)..."
nixos-generate-config --no-filesystems --root /mnt
cp /mnt/etc/nixos/hardware-configuration.nix "hosts/${HOST}/hardware-configuration.nix"

if [[ "$HOST" == "Laptop" ]]; then
  info "Detecting Intel & NVIDIA PCI Bus IDs for Laptop PRIME offload..."
  to_nix_pci() {
    # Convert lspci slot `00:02.0` -> `PCI:0:2:0`
    local slot="$1"
    local bus dev fn
    bus=$((16#${slot%%:*}))
    local rest="${slot#*:}"
    dev=$((16#${rest%%.*}))
    fn=$((16#${rest#*.}))
    echo "PCI:${bus}:${dev}:${fn}"
  }
  INTEL_SLOT=$(lspci -D | grep -iE 'vga|display' | grep -i 'intel' | head -n1 | awk '{print $1}' | sed 's/^0000://') || true
  NVIDIA_SLOT=$(lspci -D | grep -iE 'vga|3d' | grep -i 'nvidia' | head -n1 | awk '{print $1}' | sed 's/^0000://') || true
  if [[ -n "${INTEL_SLOT:-}" && -n "${NVIDIA_SLOT:-}" ]]; then
    INTEL_PCI=$(to_nix_pci "$INTEL_SLOT")
    NVIDIA_PCI=$(to_nix_pci "$NVIDIA_SLOT")
    info "Detected Intel=${INTEL_PCI}, NVIDIA=${NVIDIA_PCI} — updating hosts/Laptop/default.nix"
    sed -i -E "s|intelBusId = \"[^\"]+\";|intelBusId = \"${INTEL_PCI}\";|" hosts/Laptop/default.nix
    sed -i -E "s|nvidiaBusId = \"[^\"]+\";|nvidiaBusId = \"${NVIDIA_PCI}\";|" hosts/Laptop/default.nix
  else
    warn "Could not auto-detect both GPUs via lspci; keeping default PCI:0:2:0 / PCI:1:0:0."
  fi
fi

# Stage updated host files so Nix flake evaluation includes them
git add -A

# ── 7. Install NixOS ─────────────────────────────────────────────────────────
info "Installing NixOS configuration .#${HOST}..."
nixos-install --no-root-passwd --flake "${WORKDIR}#${HOST}"

# ── 8. Copy MercInfra Repo to /home/mercury/MercInfra ────────────────────────
info "Copying MercInfra repository to /mnt/home/mercury/MercInfra..."
mkdir -p /mnt/home/mercury
cp -a "$WORKDIR" /mnt/home/mercury/MercInfra
# mercury is the first normal user (UID 1000, GID 100 users)
chown -R 1000:100 /mnt/home/mercury/MercInfra

echo
echo -e "${BOLD}┌─────────────────────────────────────────────────────────────┐"
echo -e "│             MercInfra (${HOST}) Install Complete!             │"
echo -e "└─────────────────────────────────────────────────────────────┘${RESET}"
echo
echo -e "${SLATE}Next steps after reboot:${RESET}"
echo "  1. Remove the Live ISO and run:  reboot"
echo "  2. Log in as user:               mercury  (initial password: chloe)"
echo "  3. Change your password:         passwd"
echo "  4. Join your Tailscale mesh:     sudo tailscale up"
echo "  5. Open Cockpit from your phone: http://${HOST}:9090 (over Tailscale)"
if [[ ("$HOST" == "Desktop" || "$HOST" == "Server") && "$TPM2_ENROLLED" == "false" ]]; then
  echo
  warn "Enroll TPM2 auto-unlock after your first boot so you never type the disk password again:"
  echo "     sudo systemd-cryptenroll --tpm2-device=auto --tpm2-pcrs=0+7 /dev/disk/by-partlabel/disk-main-luks"
fi
if [[ "$HOST" == "Laptop" ]]; then
  echo
  echo -e "${DIM}Tip (Zed + Blood): In Zed, run 'zed: install dev extension' and select ~/.local/share/mercinfra/blood-zed-ext${RESET}"
fi
if [[ "$HOST" == "RPi" || "$HOST" == "Server" ]]; then
  echo
  echo -e "${DIM}Tip (Service Portal): Open http://${HOST}/ over Tailscale for links to every running service!${RESET}"
fi
