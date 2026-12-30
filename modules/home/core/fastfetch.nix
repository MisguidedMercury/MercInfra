# Custom Solitude-styled Fastfetch featuring dynamic OS Age + Tailscale IP.
# Runs identically across Desktop, Laptop, RPi, and Server (`ff` or `fastfetch`).
{ pkgs, ... }:
let
  # Calculates OS age in days (and years/months when older) from root `/` birth time,
  # gracefully falling back to `/etc/machine-id` mtime if btime isn't reported.
  osAgeCmd = pkgs.writeShellScript "merc-os-age" ''
    birth=$(stat -c %W / 2>/dev/null || echo 0)
    if [ -z "$birth" ] || [ "$birth" -le 0 ] 2>/dev/null; then
      birth=$(stat -c %Y /etc/machine-id 2>/dev/null || date +%s)
    fi
    now=$(date +%s)
    days=$(( (now - birth) / 86400 ))
    if [ "$days" -lt 0 ]; then days=0; fi
    if [ "$days" -eq 1 ]; then
      echo "1 day"
    elif [ "$days" -lt 365 ]; then
      echo "$days days"
    else
      years=$(( days / 365 ))
      rem=$(( days % 365 ))
      echo "''${years}y ''${rem}d (''${days} days)"
    fi
  '';

  tailscaleIpCmd = pkgs.writeShellScript "merc-ts-ip" ''
    if command -v tailscale >/dev/null 2>&1; then
      ip=$(tailscale ip -4 2>/dev/null | head -n1)
      if [ -n "$ip" ]; then
        echo "$ip"
      else
        echo "not connected (run: sudo tailscale up)"
      fi
    else
      echo "unavailable"
    fi
  '';
in
{
  programs.fastfetch = {
    enable = true;
    settings = {
      "$schema" = "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json";
      logo = {
        type = "small";
        source = "nixos";
        padding = {
          top = 1;
          left = 2;
          right = 3;
        };
        color = {
          "1" = "38;2;121;129;134"; # Solitude accent (#798186)
          "2" = "38;2;222;97;69"; # Solitude ember (#de6145)
        };
      };
      display = {
        separator = "  ";
        color = {
          keys = "38;2;121;129;134"; # Solitude slate accent
          title = "38;2;222;97;69"; # Solitude ember
        };
      };
      modules = [
        {
          type = "title";
          format = "{#1}{user-name}{#38;2;121;129;134}@{#38;2;222;97;69}{host-name}";
        }
        {
          type = "separator";
          string = "─";
        }
        {
          type = "os";
          key = "󱄅 OS      ";
        }
        {
          type = "kernel";
          key = "󰌽 Kernel  ";
        }
        {
          type = "command";
          key = "󰃰 OS Age  ";
          text = "${osAgeCmd}";
        }
        {
          type = "uptime";
          key = "󰅐 Uptime  ";
        }
        {
          type = "packages";
          key = "󰏖 Packages";
        }
        {
          type = "shell";
          key = "󰆍 Shell   ";
        }
        {
          type = "wm";
          key = "󰖲 WM / DE ";
        }
        {
          type = "terminal";
          key = "󰞷 Terminal";
        }
        {
          type = "cpu";
          key = "󰻠 CPU     ";
          showPeCoreCount = true;
        }
        {
          type = "gpu";
          key = "󰢮 GPU     ";
        }
        {
          type = "memory";
          key = "󰍛 Memory  ";
        }
        {
          type = "disk";
          key = "󰋊 Disk (/)";
          folders = "/";
        }
        {
          type = "command";
          key = "󰖂 Mesh IP ";
          text = "${tailscaleIpCmd}";
        }
        "break"
        {
          type = "colors";
          symbol = "circle";
        }
      ];
    };
  };
}
