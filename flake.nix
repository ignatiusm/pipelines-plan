{
  description = "Omnibenchmark pipelines-plan flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, flake-utils }:
    flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in
      {
        devShells.default = pkgs.mkShell {
          packages = [
            pkgs.python312
            pkgs.uv
            pkgs.micromamba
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

            source .venv/bin/activate
          '';
        };
      }
    );
}
