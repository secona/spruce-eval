{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
  };

  outputs =
    inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [ "x86_64-linux" ];

      perSystem =
        { system, ... }:
        let
          pkgs = import inputs.nixpkgs {
            inherit system;
            config.allowUnfree = true;
          };

          cudaToolkit = let
            cuda = pkgs.cudaPackages_13;
          in
            pkgs.symlinkJoin {
              name = "spruce-cuda-toolkit";
              paths = [
                cuda.cuda_nvcc
                cuda.cuda_crt
                cuda.cuda_cudart
                cuda.libcusparse.include
                (pkgs.lib.getLib cuda.libcusparse)
                (pkgs.lib.getDev cuda.cccl)
              ];
            };
        in
        {
          devShells.default =
            (pkgs.buildFHSEnv {
              name = "spruce-eval";
              targetPkgs = pkgs: [
                pkgs.cmake
                pkgs.ninja
                pkgs.clang
                pkgs.clang-tools
                pkgs.lld
                pkgs.git
                pkgs.pkg-config
                pkgs.python313
                pkgs.zlib
                pkgs.zlib.dev
                pkgs.libxml2
                pkgs.libxml2.dev
                cudaToolkit
              ];
              profile = ''
                export CUDAToolkit_ROOT="${cudaToolkit}"
                export SPRUCE_EVAL_BIN_DIR="$PWD/build/bin"
                if [ -d "$HOME/src/github/secona/llvm-project/build-spruce/lib/cmake/llvm" ]; then
                  export LLVM_DIR="''${LLVM_DIR:-$HOME/src/github/secona/llvm-project/build-spruce/lib/cmake/llvm}"
                fi
                export LD_LIBRARY_PATH="/run/opengl-driver/lib:${
                  pkgs.lib.makeLibraryPath [
                    pkgs.zlib
                    pkgs.libxml2
                    pkgs.stdenv.cc.cc.lib
                    cudaToolkit
                  ]
                }:''${LD_LIBRARY_PATH:-}"
              '';
            }).env;
        };
    };
}
