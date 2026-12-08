{
  flake.modules.nixos.sleipnir =
    {
      config,
      lib,
      pkgs,
      modulesPath,
      ...
    }:
    {
      boot.initrd.availableKernelModules = [
        "nvme"
        "xhci_pci"
        "usbhid"
        "usb_storage"
        "sd_mod"
        "sdhci_pci"
      ];
      boot.kernelModules = [ "kvm-amd" ];

      # The image is built without access to EFI variables, so the firmware has
      # to find systemd-boot via the removable-media fallback path
      # (\EFI\BOOT\BOOTX64.EFI), which bootctl installs alongside the normal entry.
      boot.loader.systemd-boot.enable = true;
      boot.loader.efi.canTouchEfiVariables = false;
      boot.loader.systemd-boot.configurationLimit = 10;

      # Filesystems are addressed by the labels make-disk-image writes, so the
      # flashed image and later `nixos-rebuild switch` runs agree on disks.
      fileSystems."/" = {
        device = "/dev/disk/by-label/nixos";
        fsType = "ext4";
        # The image is only as big as the closure; grow it to fill the NVMe on
        # first boot.
        autoResize = true;
      };

      fileSystems."/boot" = {
        device = "/dev/disk/by-label/ESP";
        fsType = "vfat";
        options = [
          "fmask=0077"
          "dmask=0077"
        ];
      };

      boot.growPartition = true;

      zramSwap.enable = true;

      hardware.enableRedistributableFirmware = lib.mkDefault true;
      hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;

      # Raw GPT disk image: 1 GiB ESP (room for several Jovian kernel
      # generations) + ext4 root sized to the closure.
      system.build.nvmeImage = import "${modulesPath}/../lib/make-disk-image.nix" {
        inherit config lib pkgs;
        name = "sleipnir-nvme-image";
        format = "raw";
        partitionTableType = "efi";
        bootSize = "1G";
        additionalSpace = "2G";
        label = "nixos";
        copyChannel = false;
      };
    };
}
