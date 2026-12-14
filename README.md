# MSI Vector Intel/Nvidia - Minimal Impermanent NixOS

It installs drivers and hardware specific configuration for
the Intel and Nvidia based MSI vector laptop using a nix os flake.

It boots to terminal with the root `/` directory mounted
to a tmpfs ramdisk. The default password is `refresh`.

## Style Guide

Keep the number of services as minimal as possible to reduce startup time.
