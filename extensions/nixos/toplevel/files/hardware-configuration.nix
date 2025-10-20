{ ... }: {
  fileSystems."/" = {
    device = "/dev/root";
    fsType = "ext3";
  };
}
