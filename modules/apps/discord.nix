{ inputs, ... }:
{
  flake-file.inputs = {
    nixcord = {
      url = "github:kaylorben/nixcord";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    discord-ipc = {
      url = "github:FloncDev/discord-ipc-bridge";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  flake.modules.homeManager.discord =
    { pkgs, ... }:
    {
      imports = [
        inputs.nixcord.homeModules.nixcord
      ];

      programs.nixcord = {
        enable = true;
        discord = {
          enable = true;
          vencord.enable = true;
        };

        config = {
          themeLinks = [
            "https://catppuccin.github.io/discord/dist/catppuccin-mocha-mauve.theme.css"
          ];

          plugins = {
            betterFolders.enable = false;
            accountPanelServerProfile.enable = true;
            betterRoleContext.enable = true;
            betterSessions.enable = true;
            biggerStreamPreview.enable = true;
            blurNsfw.enable = true;
            callTimer.enable = true;
            clearUrls.enable = true;
            consoleShortcuts.enable = true;
            copyFileContents.enable = true;
            dontRoundMyTimestamps.enable = true;
            experiments.enable = true;
            fakeNitro.enable = true;
            favoriteEmojiFirst.enable = true;
            fixCodeblockGap.enable = true;
            fixSpotifyEmbeds.enable = true;
            # fixYoutubeEmbeds.enable = true;
            forceOwnerCrown.enable = true;
            #friendsSince.enable = true;
            fullSearchContext.enable = true;
            gameActivityToggle.enable = true;
            greetStickerPicker.enable = true;
            imageZoom.enable = true;
            memberCount.enable = true;
            mentionAvatars.enable = true;
            messageClickActions.enable = true;
            messageLatency.enable = true;
            messageLinkEmbeds.enable = true;
            messageLogger.enable = true;
            # messageTags.enable = true;
            # moreKaomoji.enable = true;
            # moreUserTags.enable = true;
            # noScreensharePreview.enable = true;
            notificationVolume.enable = true;
            noUnblockToJump.enable = true;
            onePingPerDm.enable = true;
            openInApp.enable = true;
            platformIndicators.enable = true;
            previewMessage.enable = true;
            quickReply.enable = true;
            relationshipNotifier.enable = true;
            replyTimestamp.enable = true;
            sendTimestamps.enable = true;
            serverInfo.enable = true;
            shikiCodeblocks.enable = true;
            spotifyControls.enable = true;
            spotifyCrack.enable = true;
            spotifyShareCommands.enable = true;
            typingIndicator.enable = true;
            unindent.enable = true;
            viewIcons.enable = true;
            viewRaw.enable = true;
            voiceChatDoubleClick.enable = true;
            voiceDownload.enable = true;
            voiceMessages.enable = true;
            volumeBooster.enable = true;
            whoReacted.enable = true;
            # youtubeAdblock.enable = true;
          };
        };
      };
    };

  flake.modules.nixos.discord-ipc-bridge = { config, ... }: {
    imports = [
      inputs.discord-ipc.nixosModules.default
    ];

    sops.templates."discord-ipc.env" = {
      content = ''
        CLIENT_ID=${config.sops.placeholder.ipc_client_id}
        CLIENT_SECRET=${config.sops.placeholder.ipc_client_secret}
      '';
      owner = config.users.users.flonc.name;
      mode = "0400";
    };

    services.discord-ipc-bridge = {
      enable = true;
      environmentFile = config.sops.templates."discord-ipc.env".path;
    };
  };
}
