# Declarative Nix package for the Blood programming language (anomalyco/blood).
# Installs the prebuilt compiler, `blood-dev`, `blood lsp`, and bundled `std-store/`
# with proper NixOS ELF patching and Clang/LLD on PATH for native linking.
{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  clang,
  lld,
  glibc,
  zlib,
}:
let
  version = "0.0.28";

  sources = {
    x86_64-linux = {
      url = "https://github.com/anomalyco/blood/releases/download/v${version}/blood-${version}-linux-x86_64.tar.gz";
      sha256 = "6722f48ec0407017595c0539682077132385607710f1657e3766884a6483365b";
    };
    aarch64-linux = {
      url = "https://github.com/anomalyco/blood/releases/download/v${version}/blood-${version}-linux-arm64.tar.gz";
      sha256 = "657610f36a2c0b04148a651f2f1308f58ef304e11f2991a4b7e0ad2207db1bce";
    };
  };

  srcInfo =
    sources.${stdenv.hostPlatform.system}
      or (throw "Unsupported system for Blood: ${stdenv.hostPlatform.system}");
in
stdenv.mkDerivation {
  pname = "blood";
  inherit version;

  src = fetchurl {
    inherit (srcInfo) url sha256;
  };

  sourceRoot = ".";

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
  ];

  buildInputs = [
    stdenv.cc.cc.lib
    glibc
    zlib
  ];

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/lib/blood" "$out/bin"
    cp -r blood blood-dev std-store "$out/lib/blood/"
    chmod +x "$out/lib/blood/blood" "$out/lib/blood/blood-dev"

    # Blood resolves `std-store` relative to the executable, so keep binaries in
    # `$out/lib/blood` and wrap them into `$out/bin` with Clang/LLD on PATH.
    makeWrapper "$out/lib/blood/blood" "$out/bin/blood" \
      --prefix PATH : "${lib.makeBinPath [ clang lld ]}"
    makeWrapper "$out/lib/blood/blood-dev" "$out/bin/blood-dev" \
      --prefix PATH : "${lib.makeBinPath [ clang lld ]}"

    runHook postInstall
  '';

  meta = {
    description = "A stupidly fast language for building anything (compiler + LSP)";
    homepage = "https://github.com/anomalyco/blood";
    license = lib.licenses.mit;
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
    mainProgram = "blood";
  };
}
