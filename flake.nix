{
  description = "prometea — abstract Prometheus semantic model";

  inputs = {
    nixpkgs.url = "https://flakehub.com/f/NixOS/nixpkgs/0.2511.912939";
    piforge = {
      url   = "github:avit-io/piforge";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, piforge }:
    let
      system  = "x86_64-linux";
      pkgs    = nixpkgs.legacyPackages.${system};
      stdlib28 = piforge.packages.${system}."stdlib-28";

      prometeaLib = pkgs.stdenv.mkDerivation {
        name      = "prometea-agda-lib";
        src       = builtins.path { path = ./.; name = "prometea-src"; };
        dontBuild = true;
        installPhase = ''
          mkdir -p $out
          cp -r Prometea $out/
          printf 'name: prometea\ninclude: .\ndepend: standard-library\n' \
            > $out/prometea.agda-lib
        '';
      };

      # Shared with agdovana: same piforge stdlib-28 → same cache dir is fine.
      copyStdlib = ''
        _cache="''${XDG_CACHE_HOME:-$HOME/.cache}/piforge"
        _stdlib="$_cache/stdlib-2.3"
        if [ ! -d "$_stdlib" ]; then
          echo "prometea: copying stdlib 2.3 to $_stdlib (one-time setup)..." >&2
          mkdir -p "$_stdlib"
          cp -r ${stdlib28}/. "$_stdlib/"
          chmod -R u+w "$_stdlib"
        fi
      '';

      # Requires _cache to be set (call after copyStdlib).
      copyPrometea = ''
        _prometea="$_cache/prometea"
        if [ ! -d "$_prometea" ]; then
          echo "prometea: copying library to $_prometea (one-time setup)..." >&2
          mkdir -p "$_prometea"
          cp -r ${prometeaLib}/. "$_prometea/"
          chmod -R u+w "$_prometea"
          printf 'name: prometea\ninclude: .\ndepend: standard-library\n' \
            > "$_prometea/prometea.agda-lib"
        fi
      '';

    in
    {
      packages.${system} = {
        lib     = prometeaLib;
        default = prometeaLib;
      };

      # Dev shell for working on prometea itself: stdlib only in AGDA_DIR.
      # Agda resolves prometea.agda-lib by walking up from the source file.
      devShells.${system}.default = piforge.lib.agda.mkShell {
        inherit pkgs;
        version             = "v28";
        useRuntimeLibraries = true;
        extraPackages       = with pkgs; [ watchexec ];
        shellHook           = copyStdlib + ''
          mkdir -p "$_cache/prometea-dev"
          printf '%s\n' "$_stdlib/standard-library.agda-lib" \
            > "$_cache/prometea-dev/libraries"
          export AGDA_DIR="$_cache/prometea-dev"
        '';
      };

      # For consumers: stdlib + prometea in AGDA_DIR.
      # Pass a shellHook to append extra setup or override AGDA_DIR further.
      lib.mkShell = { pkgs, extraPackages ? [], shellHook ? "" }:
        piforge.lib.agda.mkShell {
          inherit pkgs;
          version             = "v28";
          useRuntimeLibraries = true;
          inherit extraPackages;
          shellHook = copyStdlib + copyPrometea + ''
            mkdir -p "$_cache/prometea-env"
            printf '%s\n%s\n' \
              "$_stdlib/standard-library.agda-lib" \
              "$_prometea/prometea.agda-lib" \
              > "$_cache/prometea-env/libraries"
            export AGDA_DIR="$_cache/prometea-env"
          '' + shellHook;
        };
    };
}
