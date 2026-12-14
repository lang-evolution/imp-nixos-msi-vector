# MSI Vector Intel/Nvidia - Minimal Impermanent NixOS

It installs drivers and hardware specific configuration for
the Intel and Nvidia based MSI vector laptop using a nix os flake.

It boots to terminal with the root `/` directory mounted
to a tmpfs ramdisk, and runs a hardcoded bash expression every startup.

## Usage

* Create the partitions with these hardcoded UUIDs:
  * `8c972c04-1fe8-4df8-8f43-28ec96c7bc5c` - ``
  * `77bdbc60-3677-491e-a167-410a0e7c3c7c` - ``
* `bin/install.sh '<BASH_COMMAND>'`

example: `bin/install.sh 'nmcli def wifi connect SomeRouter password 12345678'`


## Style Guide

* Keep the number of services as minimal as possible to reduce startup time.
