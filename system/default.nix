# Entry point mirroring the aohg-nixos repository: the pins come from `npins/`
# (maintained with `npins update`) and the outputs are described in outputs.nix.
#
#   nix build -f ./default.nix packages.aarch64-linux.tb321fu
#   nix build -f ./default.nix nixosConfigurations.tb321fu.config.system.build.toplevel
#
# The dinit-specific build entry stays `./profiles/system.nix -A bootFiles`
# (that is what `nrs` calls).
let
  inputs = import ../npins;
in
import ./outputs.nix inputs
