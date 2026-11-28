{
  inputs,
  self,
  lib,
  ...
}:
{
  # TODO: Make package groups
  flake.modules = lib.mkMerge [
    (self.factory.user "flonc" true)
    {
      nixos.flonc =
        { pkgs, ... }:
        {
          users.users.flonc = {
            hashedPassword = "$y$j9T$D9ygqQDxr4hbRvEMUaJNo.$NWpgsQ/giGjeoC6cVwHciTbT2jrUJDcL2QlMB2nEES3";
            isNormalUser = true;
            extraGroups = [
              "wheel"
              "dialout"
            ];
          };

          environment.systemPackages = with pkgs; [

          ];
          # ...

          services.udev.packages = [
            (pkgs.writeTextFile {
              name = "echo-unlock";
              text = ''
                		# USB access for the Echos' unlock and install without running the scripts as root.
                		# MediaTek bootrom (0e8d:0003) and preloader (0e8d:2000) are not covered by android-udev; Amazon fastboot/adb partly is:
                		# not the Echo Show 5 2nd gen's adb (1949:01e8, Amazon's id: the second line), nor the Shows' MediaTek fastboot (0bb4:0c01).
                		SUBSYSTEM=="usb", ATTR{idVendor}=="0e8d", MODE="0660", TAG+="uaccess"
                		SUBSYSTEM=="usb", ATTR{idVendor}=="1949", MODE="0660", TAG+="uaccess"
                		SUBSYSTEM=="usb", ATTR{idVendor}=="0bb4", ATTR{idProduct}=="0c01", MODE="0660", TAG+="uaccess"
                		# Keep ModemManager from probing the bootrom's serial port.
                		ATTRS{idVendor}=="0e8d", ENV{ID_MM_DEVICE_IGNORE}="1"
                	      '';
              destination = "/etc/udev/rules.d/51-echo-unlock.rules";
            })
          ];
        };

      darwin.flonc = {
        # ...
      };

      homeManager.flonc = { pkgs, ... }: {
        # ...
        imports = with self.modules.homeManager; [
          kitty
          cli
          neovim
        ];

        programs.git = {
          settings = {
            user.name = "FloncDev";
            user.email = "37045958+FloncDev@users.noreply.github.com";
          };

          # TODO: Figure out what to do with GPG key
          # TODO Have GPG key saved with nix config, also this will need to change per-device
          # signing.key = "C4BB780AFDE394ED";
        };

        xdg.mimeApps = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
          enable = true;
          defaultApplications = {
            "text/html" = "firefox.desktop";
            "x-scheme-handler/http" = "firefox.desktop";
            "x-scheme-handler/https" = "firefox.desktop";
            "x-scheme-handler/about" = "firefox.desktop";
            "x-scheme-handler/unknown" = "firefox.desktop";
          };
        };
      };
    }
  ];

  flake.homeConfigurations = inputs.self.lib.mkHomeManager "x86_64-linux" "flonc";
}
