{pkgs, ...}: let
  mounts = ["Dev" "Dump" "BigStore"];
  fsckNtfs = pkgs.writeShellApplication {
    name = "fsck.ntfs";
    runtimeInputs = [pkgs.ntfs3g];
    text = ''exec ntfsfix -d "''${!#}"'';
  };
in {
  systemd = {
    generatorPath = [fsckNtfs];
    services."systemd-fsck@".path = [fsckNtfs];
  };

  fileSystems = builtins.listToAttrs (map (name: {
      name = "/run/media/${name}";
      value = {
        label = name;
        fsType = "ntfs";
        options = [
          "auto"
          "defaults"
          "nouser"
          "nofail"
          "nodev"
          "permissions"
          "exec"
          "uid=1000"
          "gid=100"
          "x-gvfs-show"
        ];
      };
    })
    mounts);
}
