{ pkgs, lib, config, ... }:

let
  # Test workspace import - should return full workspace structure
  workspace = config.languages.rust.import ./. {
    buildRustCrateForPkgs = pkgs: pkgs.buildRustCrate.override {
      defaultCrateOverrides = pkgs.defaultCrateOverrides // {
        # Example override for workspace
        example-lib = attrs: {
          buildInputs = lib.optionals pkgs.stdenv.isLinux [ pkgs.openssl ];
        };
      };
    };
  };
in
{
  languages.rust = {
    enable = true;
    channel = "stable";
    components = [ "rustc" "cargo" "clippy" "rustfmt" ];
  };

  # For workspaces, access individual workspace members
  packages = [
    # Access specific workspace member builds
    workspace.workspaceMembers.cli-app.build
    workspace.workspaceMembers.lib-crate.build
  ];

  # Expose workspace outputs for devenv build
  outputs = {
    inherit workspace;
    # Individual workspace members
    cli-app = workspace.workspaceMembers.cli-app.build;
    lib-crate = workspace.workspaceMembers.lib-crate.build;
    # All workspace members combined
    all = workspace.allWorkspaceMembers;
  };

  enterShell = ''
    echo "🦀 Rust workspace development environment"
    echo "Available workspace members:"
    echo "  - cli-app"
    echo "  - lib-crate"
  '';
}