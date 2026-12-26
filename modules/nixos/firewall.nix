# firewalld, with the ports the installed Flatpak applications listen on, and
# SSH reachable only over Tailscale with a key. Steam's services ship with
# firewalld; the others are defined here.
{
  flake.modules.nixos.firewall =
    { lib, ... }:
    let
      port = protocol: port: { inherit protocol port; };
      both = number: [
        (port "tcp" number)
        (port "udp" number)
      ];
      apps = [
        "steam-streaming" # Remote Play and Steam Link
        "steam-lan-transfer" # game downloads from another PC
        "localsend"
        "sunshine" # streaming to Moonlight
        "qbittorrent"
      ];
    in
    {
      networking.nftables.enable = true;
      networking.firewall = {
        enable = true;
        backend = "firewalld";
      };
      services.firewalld = {
        enable = true;
        settings.DefaultZone = lib.mkForce "public";
        services = {
          localsend.ports = both 53317;
          sunshine.ports = [
            (port "tcp" 47984)
            (port "tcp" 47989)
            (port "tcp" 48010)
            (port "udp" {
              from = 47998;
              to = 48000;
            })
          ];
          # The port set in qBittorrent: Options > Connection.
          qbittorrent.ports = both 40981;
        };
        zones = {
          public = {
            services = [
              "mdns"
              "dhcpv6-client"
            ];
            forward = true;
          };
          tailnet = {
            interfaces = [ "tailscale0" ];
            services = [ "ssh" ] ++ apps;
          };
        };
      };
      # Applications reachable from any network in the default zone. The NixOS
      # module has no option for policies. UDP 41641 is Tailscale.
      environment.etc."firewalld/policies/lan-apps.xml".text = ''
        <?xml version="1.0" encoding="utf-8"?>
        <policy priority="-1" target="CONTINUE">
          <short>LAN applications</short>
          <ingress-zone name="public"/>
          <egress-zone name="HOST"/>
          ${lib.concatMapStringsSep "\n  " (s: ''<service name="${s}"/>'') apps}
          <port protocol="udp" port="41641"/>
        </policy>
      '';

      services.openssh = {
        enable = true;
        openFirewall = false;
        startWhenNeeded = true;
        settings = {
          AuthenticationMethods = "publickey";
          PasswordAuthentication = false;
          PermitRootLogin = "no";
        };
      };
      # Bound to the interface and started when it appears, not at boot.
      systemd.sockets.sshd = {
        wantedBy = lib.mkForce [ ];
        socketConfig.BindToDevice = "tailscale0";
      };
      services.udev.extraRules = ''
        ACTION=="add", SUBSYSTEM=="net", KERNEL=="tailscale0", TAG+="systemd", ENV{SYSTEMD_WANTS}+="sshd.socket"
      '';
    };
}
