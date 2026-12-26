# User, locale, networking and host tools. Language runtimes and SDKs are
# deliberately absent: development happens in Distrobox. python3 is here
# because the desktop menus are written in it.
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
        uid = 1000;
        description = settings.fullName;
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

      programs.git = {
        enable = true;
        config = {
          user = {
            name = settings.fullName;
            email = settings.email;
          };
          init.defaultBranch = "main";
          credential."https://github.com".helper = "!${pkgs.gh}/bin/gh auth git-credential";
        };
      };

      # NixOS adds nano, perl and strace by default.
      programs.nano.enable = false;
      environment.defaultPackages = [ ];

      networking.networkmanager = {
        enable = true;
        plugins = [ pkgs.networkmanager-openvpn ];
      };
      services.tailscale.enable = true;

      # Skip packages' HTML/info "doc" outputs (man pages stay).
      documentation.doc.enable = false;

      environment.systemPackages = with pkgs; [
        # core
        bat
        btop
        curl
        delta
        distrobox
        eza
        fastfetch
        gh
        gnumake
        gnutar
        python3
        rsync
        skopeo
        starship
        stow
        traceroute
        tree
        unzip
        vim
        xz
        zip
        zsh-completions
        # files and archives
        bzip2
        fd
        file
        fzf
        gzip
        jq
        p7zip
        poppler-utils
        ripgrep
        zoxide
        zstd
        # hardware diagnostics
        rocmPackages.amdsmi
        ethtool
        evtest
        iw
        libcamera
        libimobiledevice
        libinput
        libva-utils
        libwacom
        lm_sensors
        mesa-demos
        nvme-cli
        nvtop
        pciutils
        usbutils
        vulkan-tools
      ];
    };
}
