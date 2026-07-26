{
  description = "Test-runner for Nix";

  inputs = {
    flake-compat = {
      url = "github:edolstra/flake-compat";
      flake = false;
    };

    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    # std dogfoods growOn with its default systems list, which still names
    # x86_64-darwin. std types that list against its own nixpkgs, so it only
    # evaluates against one that still knows the system -- leave std on the
    # nixpkgs it pins rather than following ours.
    std.url = "github:divnix/std";

    std-data-collection = {
      url = "github:divnix/std-data-collection";
      inputs.std.follows = "std";
    };
  };

  outputs = {
    std,
    self,
    ...
  } @ inputs:
    std.growOn {
      inherit inputs;
      cellsFrom = ./nix;
      # std defaults this to a list including x86_64-darwin and types it
      # against lib.systems.doubles.all, which no longer has that system.
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      cellBlocks = with std.blockTypes; [
        # repo
        (devshells "devshells")
        (nixago "configs")
        (data "tests")

        # app
        (installables "packages")

        # lib
        (functions "nixt")
        (functions "types")
      ];
    }
    {
      packages = std.harvest self ["app" "packages"];
      devShells = std.harvest self ["repo" "devshells"];
      lib = std.pick self ["lib" "nixt"];
      __nixt = std.pick self ["lib" "tests"];
    };
}
