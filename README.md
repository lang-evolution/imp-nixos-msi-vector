# MSI Vector Intel/Nvidia - Minimal Impermanent NixOS

It installs drivers and hardware specific configuration for
the Intel and Nvidia based MSI vector laptop using a nix os flake.

It boots to terminal with the root `/` directory mounted
to a tmpfs ramdisk, and runs a hardcoded bash expression `STARTUP_CMD` every startup.

## Style Guide

* Keep the number of services as minimal as possible to reduce startup time.

## Usage

### 0) Locate a storage device

```bash
nix-shell -p util-linux btrfs-progs
```

### 1) Locate a storage device

```bash
lsblk -f
```

```bash
export DEVICE=/dev/SOMTHING
```

### 2) Ensure no important data remains! Then wipe and partition the device.

Replace`/dev/sdX` below with the device from step 1.

```bash
ls "$DEVICE" && \
echo -e "size=128M,type=uefi,uuid=8c972c04-1fe8-4df8-8f43-28ec96c7bc5c,bootable\nsize=+,type=linux,uuid=77bdbc60-3677-491e-a167-410a0e7c3c7c" | sudo sfdisk --wipe always "$DEVICE" && \
sleep 2 && \
sudo mkfs.fat -F 32 -I /dev/disk/by-partuuid/8c972c04-1fe8-4df8-8f43-28ec96c7bc5c && \
sudo mkfs.btrfs -f /dev/disk/by-partuuid/77bdbc60-3677-491e-a167-410a0e7c3c7c 
```

### 3) Install the operating system flake

REMOVE THIS!!!

```bash
sudo mkdir -p /mnt/ad0eb812-d2c5-42b8-9b1e-846281cfecd1/{boot,nix} && \
sudo mount /dev/disk/by-partuuid/8c972c04-1fe8-4df8-8f43-28ec96c7bc5c /mnt/ad0eb812-d2c5-42b8-9b1e-846281cfecd1/boot && \
sudo mount /dev/disk/by-partuuid/77bdbc60-3677-491e-a167-410a0e7c3c7c /mnt/ad0eb812-d2c5-42b8-9b1e-846281cfecd1/nix && \
sudo nixos-install --flake .#vector --root /mnt/ad0eb812-d2c5-42b8-9b1e-846281cfecd1
```
END END REMOVE THIS!!!


```bash
sudo nixos-install --flake .#vector
```
