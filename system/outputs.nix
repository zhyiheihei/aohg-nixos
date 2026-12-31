# Outputs for the TB321FU dinit system, in the same shape aohg-nixos uses
# (`nixosConfigurations.<host>`) but built with the dinit framework's
# dinit system through profiles/system.nix.
sources:
let
  tablet = import ./profiles/system.nix {
    profile = ../hosts/tb321fu/default.nix;
    system = "aarch64-linux";
  };
in
{
  nixosConfigurations.tb321fu = tablet.sys;

  packages.aarch64-linux.tb321fu = tablet.bootFiles;
}
