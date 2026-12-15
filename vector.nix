# Nix package config reference: https://mynixos.com/
#
# Follow the readme: https://github.com/nix-community/impermanence
#
# Useful: https://search.nixos.org
#
(
  {
    config,
    lib,
    system,
    modulesPath,
    pkgs,
    ...
  }:
  {
    # -------------------------- NIX

    imports = [
      (modulesPath + "/installer/scan/not-detected.nix")
    ];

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

    i18n.defaultLocale = "en_US.UTF-8";
    services.chrony.enable = true; # automatic time configuration

    # -------------------------- PACKAGES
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

    # environment.systemPackages = with pkgs; [
    # ];

    # -------------------------- MOUNT POINTS

    fileSystems."/" = {
      device = "none";
      fsType = "tmpfs";
      options = [
        "defaults"
        "size=25%"
        "mode=755"
      ];
    };

    fileSystems."/boot" = {
      device = "/dev/disk/by-partuuid/8c972c04-1fe8-4df8-8f43-28ec96c7bc5c";
      fsType = "vfat";
      options = [
        "umask=0077"
      ];
    };

    fileSystems."/persistent" = {
      device = "/dev/disk/by-partuuid/77bdbc60-3677-491e-a167-410a0e7c3c7c";
      neededForBoot = true;
      fsType = "btrfs";
    };

    fileSystems."/nix" = {
      device = "/dev/disk/by-partuuid/21ac402a-c226-47df-8c6a-4cac3b991dc7";
      fsType = "btrfs";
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

    hardware = {
      sane.enable = true;
      graphics = {
        enable = true;
        enable32Bit = true;
      };
    };

    # -------------------------- BOOT

    boot = {
      loader.limine.enable = true;
      loader.systemd-boot.enable = false;
      loader.timeout = 2;

      kernel.sysctl."net.ipv4.ip_forward" = 1;
      initrd.availableKernelModules = [
        "vmd"
        "xhci_pci"
        "thunderbolt"
        "nvme"
        "usb_storage"
        "usbhid"
        "sd_mod"
        "rtsx_pci_sdmmc"
      ];
      initrd.kernelModules = [ ];
      kernelModules = [
        "kvm-intel"
        "nvidia"
        "nvidia-modeset"
        "nvidia-uvm"
        "nvidia-drm"
      ];
      extraModulePackages = [ ];
      kernelParams = [
        "pcie_aspm=off"
        "button.lid_init_state=open"
        "video=efifb"
        "video=vesafb"
        "nvidia-drm.modeset=1"
      ];

      # Mount /tmp to ramdisk
      tmp.useTmpfs = true;
    };

    # -------------------------- CPU

    hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;

    # -------------------------- MISC

    services.logind.settings.Login.HandleLidSwitch = "poweroff";

    # Autologin as "imp" user
    services.greetd = {
      enable = true;
      settings = {
        default_session = {
          command = "${pkgs.bash}/bin/bash";
          user = "imp";
        };
      };
    };

    # -------------------------- PERSISTENT DIRECTORIES

    environment.persistence."/persistent" = {
      hideMounts = true;
      directories = [
        "/var/log"
        "/var/lib/bluetooth"
        "/var/lib/nixos"
        "/var/lib/systemd/coredump"
        "/etc/NetworkManager/system-connections"
        {
          directory = "/var/lib/colord";
          user = "colord";
          group = "colord";
          mode = "u=rwx,g=rx,o=";
        }
      ];
      files = [
        "/etc/machine-id"
        {
          file = "/var/keys/secret_file";
          parentDirectory = {
            mode = "u=rwx,g=,o=";
          };
        }
      ];
    };
  }
)
