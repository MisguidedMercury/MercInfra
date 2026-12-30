# Wallpapers

Drop your wallpaper collection directly into this directory!

## Included Default

- `solitude-default.png` — Minimalist dark Solitude-palette (`#101315` / `#798186` / `#de6145`) wallpaper used by default for the **Limine bootloader**.

## How Wallpapers Are Consumed

| Component | Configuration |
| :--- | :--- |
| **Limine Bootloader** | References `solitude.defaultWallpaper` (`wallpapers/solitude-default.png`) in `modules/nixos/core/boot-limine.nix`. |
| **COSMIC Desktop (Desktop & Laptop)** | Home Manager links this entire folder to `~/Pictures/Wallpapers`. Open **COSMIC Settings → Desktop → Wallpaper** to pick or slideshow any image dropped here. |

## Adding More Wallpapers

1. Drop `.png`, `.jpg`, or `.webp` files into `wallpapers/`.
2. Stage them with `git add wallpapers/` (Nix flakes only see git-tracked files!).
3. Rebuild (`rebuild` or `sudo nixos-rebuild switch --flake .#<Host>`).
4. To change the Limine boot wallpaper, update `defaultWallpaper` in [`lib/solitude.nix`](../lib/solitude.nix).
