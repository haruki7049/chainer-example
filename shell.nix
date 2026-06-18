{
  pkgs ? import <nixpkgs> { },
}:

let
  lib = pkgs.lib;
in

pkgs.mkShell {
  nativeBuildInputs = [
    pkgs.zig_0_15
    pkgs.zls_0_15
    pkgs.pkg-config
  ];

  buildInputs = lib.optionals pkgs.stdenv.isLinux [
    pkgs.alsa-lib
    pkgs.libpulseaudio
    pkgs.pipewire
  ];

  shellHook = ''
    # Remove NIX_CFLAGS_COMPILE because zig cannot understand it
    unset NIX_CFLAGS_COMPILE
  '';
}
