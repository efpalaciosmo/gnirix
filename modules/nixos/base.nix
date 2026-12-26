# User, locale and networking.
{
  flake.modules.nixos.base =
    { pkgs, settings, ... }:
    {
      networking.hostName = settings.hostName;
      time.timeZone = settings.timeZone;
      i18n.defaultLocale = "en_US.UTF-8";
      i18n.extraLocaleSettings.LC_TIME = "es_CO.UTF-8";

      users.users.${settings.username} = {
        isNormalUser = true;
        description = settings.description;
        extraGroups = [
          "wheel"
          "networkmanager"
          "video"
          "audio"
          "input"
          "uinput"
          "i2c"
        ];
        shell = pkgs.zsh;
      };
      programs.zsh.enable = true;

      networking.networkmanager = {
        enable = true;
        plugins = [ pkgs.networkmanager-openvpn ];
      };
      networking.firewall.enable = true;
      services.tailscale.enable = true;
      services.openssh.enable = false;

      environment.systemPackages = with pkgs; [
        btop
        curl
        distrobox
        fastfetch
        git
        gnumake
        gnutar
        python3
        skopeo
        stow
        traceroute
        unzip
        vim
        xz
        pam_u2f
        ethtool
        iw
        lm_sensors
        nvme-cli
        pciutils
        usbutils
        nvtop
        libva-utils
        vulkan-tools
        mesa-demos
        libimobiledevice
      ];
    };
}
