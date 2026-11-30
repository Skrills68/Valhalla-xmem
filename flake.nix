{
  description = "Development environment for Valhalla-xmem";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { nixpkgs, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
      python = pkgs.python3.withPackages (p: with p; [ mako pyyaml packaging pyside6 ]);
      mingw = pkgs.pkgsCross.mingwW64;
      crossCompiler = name: pkgs.writeShellScriptBin "x86_64-w64-mingw32-${name}" ''
        exec ${mingw.stdenv.cc}/bin/x86_64-w64-mingw32-${name} -L${mingw.windows.pthreads}/lib "$@"
      '';
    in {
      devShells.${system}.default = pkgs.mkShell {
        packages = with pkgs; [
          rustup cargo-xwin clang llvmPackages.clang-unwrapped llvmPackages.llvm lld
          meson ninja pkg-config glslang spirv-tools bison flex git cmake wayland-scanner
          (crossCompiler "gcc") (crossCompiler "g++") mingw.stdenv.cc
          wineWow64Packages.stable python steam-run
        ];
        buildInputs = with pkgs; [
          libdrm wayland wayland-protocols libx11 libxcb xcbutilkeysyms
          libxrandr libxshmfence libxxf86vm libxext libxau libxdmcp
          libxfixes libxrender xorgproto expat zlib zstd elfutils libunwind
        ];
        CC_x86_64_pc_windows_msvc = "${pkgs.llvmPackages.clang-unwrapped}/bin/clang-cl";
        CARGO_BUILD_JOBS = "6";
        shellHook = ''
          export PROTON_DIR="''${PROTON_DIR:-$HOME/.local/share/Steam/steamapps/common/Proton 11.0}"
          if [ -x "$PROTON_DIR/files/bin/wine" ]; then
            export WINE_BIN="''${WINE_BIN:-$PROTON_DIR/files/bin/wine}"
            export WINESERVER_BIN="''${WINESERVER_BIN:-$PROTON_DIR/files/bin/wineserver}"
          fi
        '';
      };
    };
}
