# Rust Workspace Support in devenv

This example demonstrates how to use devenv's `languages.rust.import` with Rust workspaces.

## Key Features

- **Automatic Detection**: devenv automatically detects if a project is a workspace by checking for `workspace.members` in `Cargo.toml`
- **Backward Compatibility**: Single-crate projects continue to work exactly as before
- **Full Access**: Workspace projects return the complete structure with `workspaceMembers` and `allWorkspaceMembers`

## Usage

### For Workspaces

```nix
let
  workspace = config.languages.rust.import ./. { };
in {
  # Access individual workspace members
  packages = [
    workspace.workspaceMembers.cli-app.build
    workspace.workspaceMembers.lib-crate.build
  ];

  outputs = {
    # Individual members
    cli = workspace.workspaceMembers.cli-app.build;
    
    # All members combined
    all = workspace.allWorkspaceMembers;
  };
}
```

### For Single Crates (unchanged)

```nix
let
  myapp = config.languages.rust.import ./app { };
in {
  packages = [ myapp ];  # Still works as before
}
```

## System Dependencies

You can still use `buildRustCrateForPkgs` for system dependencies:

```nix
workspace = config.languages.rust.import ./. {
  buildRustCrateForPkgs = pkgs: pkgs.buildRustCrate.override {
    defaultCrateOverrides = pkgs.defaultCrateOverrides // {
      wayland-sys = attrs: {
        nativeBuildInputs = [ pkgs.pkg-config ];
        buildInputs = [ pkgs.wayland ];
      };
    };
  };
};
```