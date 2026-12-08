{ inputs, ... }:
let
  nym = "parrisj";
in
{
  flake.modules.nixos.sleipnir =
    { pkgs, ... }:
    {
      imports = [
        inputs.jovian.nixosModules.default
      ]
      ++ (with inputs.self.modules.nixos; [
        base
      ]);

      users.users."${nym}" = {
        home = "/home/${nym}";
        shell = "${pkgs.zsh}/bin/zsh";
        isNormalUser = true;
        extraGroups = [
          "wheel"
          "networkmanager"
          "video"
          "input"
        ];
      };

      jovian = {
        devices.steamdeck.enable = true;

        steam = {
          enable = true;
          autoStart = true;
          user = nym;
          desktopSession = "plasma";
        };

        decky-loader.enable = true;
      };

      services.desktopManager.plasma6.enable = true;

      networking = {
        hostName = "sleipnir"; # Odin's eight-legged steed
        networkmanager.enable = true;
      };

      hardware.bluetooth.enable = true;

      hardware.graphics.enable32Bit = true;

      programs.zsh.enable = true;

      environment.systemPackages = with pkgs; [
        firefox
        git
        htop
        mangohud
        protonup-qt
        inputs.recomplauncher.packages.${pkgs.stdenv.hostPlatform.system}.default
      ];

      system.stateVersion = "26.11";
    };

  flake.nixosConfigurations = inputs.self.lib.mkNixos "x86_64-linux" "sleipnir";

  # For the initial install I made the call to disassemble my steamdeck instead of baby
  # sitting an installer. That and I didn't have a usbc dock :) .
  #
  # Generate with `nix build .#sleipnir-image`. Image will be result/nixos.img.
  flake.packages.x86_64-linux.sleipnir-image =
    inputs.self.nixosConfigurations.sleipnir.config.system.build.nvmeImage;
}
