# MSI Vector Intel/Nvidia - Minimal Impermanent NixOS

Basic idea: separate the hardware specific configuration,
like drivers and kernel parameters and keep this repository's `*.nix` files
as minimal as possible. 

Also, to keep fragile custom configuration from accumulating, make directories
where persistence is not absolutely needed mounted to volatile memory so that the user must 
put everything into version control and create nix flakes.

__We do not want the user to manually manage binaries and configuration.__

We want the user to create nix flakes in version control and build everything with nix,
and cache all builds in a nix binary cache.

The nix caching system allows projects to be built remotely,
and, once for every version, so that end users of packages do not
need to build from scratch on every machine.

## Style Guide

* Keep the number of services as minimal as possible to reduce startup time.
* Anything not strictly hardware-specific, like editor configurations, do not go here.

## Resources

* [https://search.nixos.org]() contains references for packages names and config options

## Usage

### 0) Get install tools through nix shell

```bash
nix-shell -p util-linux btrfs-progs
```

### 1) Locate a storage device

```bash
lsblk -f
```

```bash
export DEVICE=/dev/SOMETHING
```

### 2) Ensure no important data remains! Then wipe and partition the device.

```bash
(
  set +ex
  sudo umount -q /dev/disk/by-partuuid/8c972c04-1fe8-4df8-8f43-28ec96c7bc5c
  sudo umount -q /dev/disk/by-partuuid/77bdbc60-3677-491e-a167-410a0e7c3c7c
  sudo umount -q /dev/disk/by-partuuid/21ac402a-c226-47df-8c6a-4cac3b991dc7

  set -ex # Exit on error and print commands
  ls "$DEVICE"
  echo -e "size=128M,type=uefi,uuid=8c972c04-1fe8-4df8-8f43-28ec96c7bc5c,bootable\nsize=32G,type=linux,uuid=77bdbc60-3677-491e-a167-410a0e7c3c7c\nsize=+,type=linux,uuid=21ac402a-c226-47df-8c6a-4cac3b991dc7" | sudo sfdisk --wipe always "$DEVICE"
  sleep 2  sudo mkfs.fat -F 32 -I /dev/disk/by-partuuid/8c972c04-1fe8-4df8-8f43-28ec96c7bc5c
  sudo mkfs.btrfs -f /dev/disk/by-partuuid/77bdbc60-3677-491e-a167-410a0e7c3c7c 
  sudo mkfs.btrfs -f /dev/disk/by-partuuid/21ac402a-c226-47df-8c6a-4cac3b991dc7 
)
```

### 3) Mount directories and install the operating system flake

```bash
(
  set -ex # Exit on error and print commands
  sudo mkdir -p /mnt/ad0eb812-d2c5-42b8-9b1e-846281cfecd1/{boot,persistent,nix}
  sudo mount -o umask=0077 /dev/disk/by-partuuid/8c972c04-1fe8-4df8-8f43-28ec96c7bc5c /mnt/ad0eb812-d2c5-42b8-9b1e-846281cfecd1/boot
  sudo mount /dev/disk/by-partuuid/77bdbc60-3677-491e-a167-410a0e7c3c7c /mnt/ad0eb812-d2c5-42b8-9b1e-846281cfecd1/persistent

  sudo mount /dev/disk/by-partuuid/21ac402a-c226-47df-8c6a-4cac3b991dc7  /mnt/ad0eb812-d2c5-42b8-9b1e-846281cfecd1/nix

  sudo nixos-install --flake .#vector --cores 0 --root /mnt/ad0eb812-d2c5-42b8-9b1e-846281cfecd1
)
```

### 4) Reboot, and select the correct bootloader in the bios

### 5) Connect to the internet on the new installation

This has to be done only once, since `/etc/NetworkManager/system-connections`
is one of the few persisted exception directories.

```bash
nmcli device wifi list

nmcli device wifi connect SOME_SSID_HERE password SOME_PASSWORD_HERE
```

### 6) Run the desired UI environment flake

You need to do this on every start.
To switch environments, simply specify another nix package.

You now have a fresh environment on every boot.

```bash
nix run SOMETHING_WITH/FLAKE.NIX#OPTIONAL_OUTPUT_PATH
```
