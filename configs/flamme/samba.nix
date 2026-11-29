{
  config,
  username,
  ...
}: let
  server = "fern.home.arpa";
in {
  boot.supportedFilesystems = ["cifs"];

  age.secrets.fern-samba = {
    file = ../../users + "/${username}/fern-samba.age";
    owner = "root";
    mode = "0400";
  };

  systemd.tmpfiles.rules = [
    "d /fern 0755 root root -"
  ];

  # Mount fern's whole filesystem, not just the dev share, so the machine can
  # reach every file the server exports.
  fileSystems."/fern" = {
    device = "//${server}/fern";
    fsType = "cifs";
    options = [
      "credentials=${config.age.secrets.fern-samba.path}"
      "uid=${username}"
      "gid=${config.users.users.${username}.group}"
      "file_mode=0644"
      "dir_mode=0755"
      "iocharset=utf8"
      "_netdev"
      "nofail"
      "noauto"
      "x-systemd.automount"
      "x-systemd.idle-timeout=120"
      "x-systemd.mount-timeout=30"
    ];
  };
}
