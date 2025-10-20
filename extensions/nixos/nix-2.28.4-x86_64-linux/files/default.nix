{ pkgs ? import <nixpkgs> { system = "i686-linux"; } }:
pkgs.pkgsCross.gnu64.nix
