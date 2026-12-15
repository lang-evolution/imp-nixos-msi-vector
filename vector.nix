# Nix package config reference: https://mynixos.com/
#
# Follows: https://nixos.wiki/wiki/Impermanence
#
# Useful: https://search.nixos.org
#
(
  {
    config,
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

    fileSystems."/boot" = {
      device = "/dev/disk/by-partuuid/8c972c04-1fe8-4df8-8f43-28ec96c7bc5c";
      fsType = "vfat";
    };

    fileSystems."/nix" = {
      device = "/dev/disk/by-partuuid/77bdbc60-3677-491e-a167-410a0e7c3c7c";
      fsType = "ext4";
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
        # wifi.powersave = true;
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

    boot.loader.limine = {
      enable = true;
      style = {
        wallpaperStyle = "centered";
        wallpapers = [ pkgs.nixos-artwork.wallpapers.recursive.gnomeFilePath ];
      };
    };

    # -------------------------- CPU

    hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;

    # -------------------------- MISC

    services.logind.settings.Login.HandleLidSwitch = "poweroff";

    # -------------------------- PERSISTENT DIRECTORIES

    imports = [
      "${
        builtins.fetchTarball {
          url = "https://github.com/nix-community/impermanence/archive/master.tar.gz";
          sha256 = "0d5kqn1ymwwgwxf79vxvy7ywvnpc35ys5wzicgwjw2mrc5fxwi5k";
        }
      }/nixos.nix"
    ];

    environment.persistence."/nix/persist/system" = {
      hideMounts = true;
      directories = [
        "/var/log"
        "/var/lib/bluetooth"
        "/var/lib/nixos"
        "/var/lib/systemd/coredump"
        "/var/lib/systemd/timers"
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
          file = "/etc/nix/id_rsa";
          parentDirectory = {
            mode = "u=rwx,g=,o=";
          };
        }
      ];
    };
  }
)
