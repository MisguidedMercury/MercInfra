# Development toolchains for Laptop:
# Rust, Blood, Dart / Flutter (Web + Linux), Python, and Nix.
# Imports declarative Zed (all LSPs wired) alongside the shared Helix setup.
{ pkgs, ... }:
{
  imports = [
    ./zed.nix
  ];

  home.packages = with pkgs; [
    # ── Rust ─────────────────────────────────────────────────────────────────
    rustup
    rust-analyzer
    cargo-watch
    cargo-nextest
    bacon

    # ── Blood (compiler + blood-dev + `blood lsp` + native linker) ───────────
    blood
    clang
    lld

    # ── Dart & Flutter (Web + Linux Desktop + Android tooling) ───────────────
    flutter
    dart
    chromium # Used by `flutter run -d chrome` for Flutter Web development
    cmake
    ninja
    pkg-config
    gtk3
    android-tools

    # ── Python ───────────────────────────────────────────────────────────────
    (python3.withPackages (ps: with ps; [ pip ]))
    uv
    ruff
    basedpyright

    # ── Nix & General Dev Utilities ──────────────────────────────────────────
    nixd
    nil
    nixfmt
    nixfmt-tree
    gnumake
    gdb
    just
    hyperfine
    tokei
    httpie
  ];

  # Sensible developer environment variables
  home.sessionVariables = {
    CHROME_EXECUTABLE = "${pkgs.chromium}/bin/chromium";
    RUST_BACKTRACE = "1";
    CARGO_TERM_COLOR = "always";
    UV_PYTHON_PREFERENCE = "only-system";
  };

  home.sessionPath = [
    "$HOME/.cargo/bin"
    "$HOME/.pub-cache/bin"
    "$HOME/.local/bin"
  ];
}
