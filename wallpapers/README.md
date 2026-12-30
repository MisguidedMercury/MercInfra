# Wallpapers

Drop your wallpaper collection directly into this directory!

## Included Default

- `solitude-default.png` — Minimalist dark Solitude-palette (`#101315` / `#798186` / `#de6145`) wallpaper used by default for the **Limine bootloader**, **Noctalia Greeter**, and **Noctalia Shell**.

## How Wallpapers Are Consumed

| Component | Configuration |
| :--- | :--- |
| **Limine Bootloader** | References `solitude.defaultWallpaper` (`wallpapers/solitude-default.png`) in `modules/nixos/core/boot-limine.nix`. |
| **Noctalia Greeter** | Uses `wallpapers/solitude-default.png` in `modules/nixos/desktop/umbriel-noctalia.nix`. |
| **Noctalia Shell (Laptop)** | Reads your collection from `~/Pictures/Wallpapers`, which Home Manager automatically links to this `wallpapers/` folder! |
| **COSMIC Desktop (Desktop)** | Browse `~/Pictures/Wallpapers` in **COSMIC Settings → Desktop → Wallpaper** to pick or slideshow any image dropped here. |

## Adding More Wallpapers

1. Drop `.png`, `.jpg`, or `.webp` files into `wallpapers/`.
2. Stage them with `git add wallpapers/` (Nix flakes only see git-tracked files!).
3. Rebuild (`nh os switch` or `sudo nixos-rebuild switch --flake .#<Host>`).
4. To change the Limine / Greeter boot wallpaper, update `defaultWallpaper` in [`lib/solitude.nix`](../lib/solitude.nix).
