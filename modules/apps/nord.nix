# Module to wrap the nordvpn package as it doesn't work well with nix.
# Taken from https://gist.github.com/myypo/31c52196f7987ef62f54092cb07aefd7 with some editing
#
# If the build fails then the version is likely too out of date, to update check the latest version at
# https://nordvpn.com/blog/nordvpn-linux-release-notes/ and change the "version" variable below :)
# (The hash will also need updating - read the error message)
{ ... }:
{
  flake.modules.nixos.nord =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      nordVpnPkg = pkgs.callPackage (
        {
          autoPatchelfHook,
          buildFHSEnv,
          dpkg,
          fetchurl,
          lib,
          stdenv,
          sysctl,
          iptables,
          iproute2,
          nftables, # Needed for 5.0.x +
          procps,
          cacert,
          libnl, # Needed for 3.9.x +
          libcap_ng, # Needed for 3.9.x +
          sqlite, # Needed for 4.1.x +
          libxml2,
          libidn2,
          zlib,
          wireguard-tools,
          openresolv,
        }:
        let
          pname = "nordvpn";
          version = "5.2.0";

          nordVPNBase = stdenv.mkDerivation {
            inherit pname version;

            src = fetchurl {
              url = "https://repo.nordvpn.com/deb/nordvpn/debian/pool/main/n/nordvpn/nordvpn_${version}_amd64.deb";
              # "https://repo.nordvpn.com/deb/nordvpn/debian/pool/main/n/nordvpn/nordvpn_4.2.3_amd64.deb"
              hash = "sha256-mFBwH1iedC5NksQ+7h8hiCYt23H0DlRT06KteVA9uJs=";
            };

            buildInputs = [
              libxml2
              libidn2
              libnl
              sqlite
              libcap_ng
            ];
            nativeBuildInputs = [
              dpkg
              autoPatchelfHook
              stdenv.cc.cc.lib
            ];

            dontConfigure = true;
            dontBuild = true;

            unpackPhase = ''
              runHook preUnpack
              dpkg --extract $src .
              runHook postUnpack
            '';

            installPhase = ''
              runHook preInstall
              mkdir -p $out
              mv usr/* $out/
              mv var/ $out/
              mv etc/ $out/
              runHook postInstall
            '';
          };

          nordVPNfhs = buildFHSEnv {
            name = "nordvpnd";
            runScript = "nordvpnd";

            # hardcoded path to /sbin/ip
            targetPkgs = pkgs: [
              sqlite # Needed for 4.1.x +
              nordVPNBase
              sysctl
              iptables
              nftables # Needed for 5.0.x +
              iproute2
              procps
              cacert
              libnl # Needed for 3.9.x +
              libcap_ng # Needed for 3.9.x +
              libxml2
              libidn2
              zlib
              wireguard-tools
              openresolv
            ];
          };
        in
        stdenv.mkDerivation {
          inherit pname version;

          dontUnpack = true;
          dontConfigure = true;
          dontBuild = true;

          installPhase = ''
            runHook preInstall
            mkdir -p $out/bin $out/share
            ln -s ${nordVPNBase}/bin/nordvpn $out/bin
            ln -s ${nordVPNfhs}/bin/nordvpnd $out/bin
            ln -s ${nordVPNBase}/share/* $out/share/
            ln -s ${nordVPNBase}/var $out/
            runHook postInstall
          '';

          meta = with lib; {
            description = "CLI client for NordVPN";
            homepage = "https://www.nordvpn.com";
            license = licenses.unfreeRedistributable;
            maintainers = with maintainers; [ dr460nf1r3 ];
            platforms = [ "x86_64-linux" ];
          };
        }
      ) { };
    in
    # with lib;
    {
      # options.flonc.services.custom.nordvpn.enable = mkOption {
      #   type = types.bool;
      #   default = false;
      #   description = ''
      #     Whether to enable the NordVPN daemon. Note that you'll have to set
      #     `networking.firewall.checkReversePath = false;`, add UDP 1194
      #     and TCP 443 to the list of allowed ports in the firewall and add your
      #     user to the "nordvpn" group (`users.users.<username>.extraGroups`).
      #   '';
      # };

      # config = mkIf config.flonc.services.custom.nordvpn.enable {
      # TODO: make sure this works
      networking.firewall.checkReversePath = "loose";

      environment.systemPackages = [ nordVpnPkg ];

      services.resolved.enable = true;

      users.groups.nordvpn = { };
      users.groups.nordvpn.members = [ "flonc" ];
      systemd = {
        services.nordvpn = {
          description = "NordVPN daemon.";
          serviceConfig = {
            ExecStart = "${nordVpnPkg}/bin/nordvpnd";
            ExecStartPre = pkgs.writeShellScript "nordvpn-start" ''
              mkdir -m 700 -p /var/lib/nordvpn;
              if [ -z "$(ls -A /var/lib/nordvpn)" ]; then
                cp -r ${nordVpnPkg}/var/lib/nordvpn/* /var/lib/nordvpn;
              fi
            '';
            NonBlocking = true;
            KillMode = "process";
            Restart = "on-failure";
            RestartSec = 5;
            RuntimeDirectory = "nordvpn";
            RuntimeDirectoryMode = "0750";
            Group = "nordvpn";
          };
          wantedBy = [ "multi-user.target" ];
          after = [ "network-online.target" ];
          wants = [ "network-online.target" ];
        };
      };
      # };
    };
}
