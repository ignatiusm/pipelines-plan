{
  description = "Omnibenchmark pipelines-plan flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    flake-utils.url = "github:numtide/flake-utils";
    denet.url = "github:btraven00/denet/v0.11.3";
  };

  outputs = { self, nixpkgs, flake-utils, denet }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};

        fhsEnv = pkgs.buildFHSEnv {
           name = "ob-fhs";
           targetPkgs = pkgs: [
            pkgs.python312
            pkgs.uv
            pkgs.micromamba
            denet.packages.${system}.default
            pkgs.stdenv.cc.cc.lib
            pkgs.zlib
            pkgs.which
            pkgs.gnutar
            pkgs.gzip
            pkgs.curl
          ];
          runScript = "bash";
          profile = ''
            unset GTK_PATH # was pointing to /gnu/store
            export MAMBA_ROOT_PREFIX="$PWD/.micromamba"
            export PATH="$MAMBA_ROOT_PREFIX/envs/conda-base/bin:$PATH"
            export VIRTUAL_ENV="$PWD/.venv"
            export PATH="$VIRTUAL_ENV/bin:$PATH"
          '';
        };
      in
      {
        devShells.default = pkgs.mkShell {
          packages = [
            pkgs.python312
            pkgs.uv
            pkgs.micromamba
           ] ++ pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux [
            pkgs.apptainer
            fhsEnv
          ];

           shellHook = ''
              # Keep Micromamba environments local to this project directory
              export MAMBA_ROOT_PREFIX="$PWD/.micromamba"
              mkdir -p "$MAMBA_ROOT_PREFIX"

              if [ ! -d "$MAMBA_ROOT_PREFIX/envs/conda-base" ]; then
                micromamba create -y -p "$MAMBA_ROOT_PREFIX/envs/conda-base" -c conda-forge conda
              fi
              export PATH="$MAMBA_ROOT_PREFIX/envs/conda-base/bin:$PATH"

              if [ ! -d ".venv" ]; then
                uv venv --python 3.12
                uv pip install omnibenchmark
              fi

              export VIRTUAL_ENV="$PWD/.venv"
              export PATH="$VIRTUAL_ENV/bin:$PATH"

              export R_LIBS_USER="/dev/null"
              export R_PROFILE_USER="/dev/null"
              export R_ENVIRON_USER="/dev/null"
            '';
          };
        }
    );
}
