# Nix package config reference: https://mynixos.com/
(
  {
    pkgs,
    lib,
    system,
    ...
  }:
  {
    # -------------------------- NIX

    system.stateVersion = "27.05";

    nixpkgs.hostPlatform = lib.mkDefault system;

    nix.settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      substituters = [
        "https://cache.nixos.org/"
      ];
      trusted-public-keys = [
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPSg4ndgN7CFOA"
        "hydra.iohk.io:f/Ea+s+dFdK+Ko0PQ0MDT5iBDBuxc+MGUo8KctK7cPY"
      ];
    };

    # -------------------------- LOCALIZATION

    # Select internationalisation properties.
    i18n.defaultLocale = "en_US.UTF-8";

    # -------------------------- PACKAGES

    environment.systemPackages = with pkgs; [
      nmcli # wifi
    ];

    #
    #
    # Run additional packages inline with:
    #
    # `nix-shell -p <package name>` (find <package name> on https://search.nixos.org/packages)
    #
    #
    # Or specify package dependencies in a script (example with pijul version control):
    #
    # ```bash
    #  #! /usr/bin/env nix-shell
    #  #! nix-shell -i bash -p pijul
    #
    #  pijul $@
    # ```
    #

    # -------------------------- MOUNT POINTS

    fileSystems."/" = {
      device = "none";
      fsType = "tmpfs";
      options = [
        "size=3G"
        "mode=755"
      ]; # mode=755 so only root can write to those files
    };

    fileSystems."/home/imp" = {
      device = "none";
      fsType = "tmpfs";
      options = [
        "size=4G"
        "mode=777"
      ];
    };

    fileSystems."/nix" = {
      device = "/dev/disk/by-partuuid/77bdbc60-3677-491e-a167-410a0e7c3c7c";
      fsType = "ext4";
    };

    fileSystems."/boot" = {
      device = "/dev/disk/by-partuuid/8c972c04-1fe8-4df8-8f43-28ec96c7bc5c";
      fsType = "vfat";
    };

    # -------------------------- USER

    users.users.imp = {
      createHome = true;
      isNormalUser = true;
      extraGroups = [
        "audio"
        "dfu_utils"
        "docker"
        "jackaudio"
        "lp"
        "networkmanager"
        "scanner"
        "video"
        "wheel"
        "wireshark"
      ];
      initialPassword = "refresh";
    };

    virtualisation.docker.enable = true;

    # -------------------------- NETWORK

    networking = {
      hostName = "vector";
      firewall = {
        allowedTCPPorts = [ ];
        checkReversePath = false;
        enable = true;
      };
      networkmanager = {
        enable = true;
        wifi.powersave = true;
      };
    };

    # -------------------------- SOUND

    services.blueman.enable = true;
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
      # Disable due to env var conflict: LD_LIBRARY_PATH
      # If you use JACK applications, you can also enable this:
      # jack.enable = true;
    };
    # Needed by pipewire
    security.rtkit.enable = true;

    # -------------------------- GRAPHICS

    # Enable OpenGL
    hardware = {
      sane.enable = true;
      graphics = {
        enable = true;
        enable32Bit = true;
      };
    };

    boot.kernel.sysctl."net.ipv4.ip_forward" = 1;

    # TODO
    services.logind.settings.Login.HandleLidSwitch = "poweroff";

    boot.initrd.availableKernelModules = [
      "vmd"
      "xhci_pci"
      "thunderbolt"
      "nvme"
      "usb_storage"
      "usbhid"
      "sd_mod"
      "rtsx_pci_sdmmc"
    ];
    boot.initrd.kernelModules = [ ];
    boot.kernelModules = [
      "kvm-intel"
      "nvidia"
      "nvidia-modeset"
      "nvidia-uvm"
      "nvidia-drm"
    ];

    boot.extraModulePackages = [ ];
    boot.tmp.useTmpfs = true;

    boot.kernelParams = [
      "pcie_aspm=off"
      "button.lid_init_state=open"
      "video=efifb"
      "video=vesafb"
      "nvidia-drm.modeset=1"
    ];

    fileSystems."/home/" = {
      device = "none";
      fsType = "tmpfs";
      options = [
        "size=3G"
      ];
    };

    fileSystems."/" = {
      device = "/dev/mapper/nixos_data_project";
      fsType = "ext4";
    };

    boot.initrd.luks.devices."nixos_data_project".device = "/dev/nvme0n1p2";

    fileSystems."/boot" = {
      device = "/dev/disk/by-label/nixos_boot";
      fsType = "vfat";
      options = [
        "fmask=0077"
        "dmask=0077"
      ];
    };

    hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;

    nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  }
)
