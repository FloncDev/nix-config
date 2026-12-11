{
  flake.modules.nixos.glance = {
    services.glance = {
      enable = true;
      settings = {
        server.port = 8420;
        server.host = "0.0.0.0";

        theme = {
          background-color = "240 21 15";
          contrast-multiplier = 1.2;
          primary-color = "217 92 83";
          positive-color = "115 54 76";
          negative-color = "347 70 65";
        };

        pages = [
          {
            name = "Home";
            hide-desktop-navigation = true;
            center-vertically = true;
            columns = [
              {
                size = "small";
                widgets = [
                  {
                    type = "clock";
                    hour-format = "12h";
                  }
                  { type = "calendar"; }
                ];
              }
              {
                size = "full";
                widgets = [
                  # Spacer to push the search down
                  {
                    type = "html";
                    source = ''<div style="height: 10vh"></div>'';
                  }
                  {
                    type = "search";
                    search-engine = "google";
                    autofocus = true;
                  }
                ];
              }
              {
                size = "small";
                widgets = [
                  {
                    type = "bookmarks";
                    groups = [
                      {
                        links = [
                          {
                            title = "Youtube";
                            url = "https://youtube.com";
                          }
                          {
                            title = "Instagram";
                            url = "https://instagram.com";
                          }
                          {
                            title = "Home Assistant";
                            url = "https://home.flonc.dev";
                          }
                        ];
                      }
                      {
                        color = "267 84 81";
                        links = [
                          {
                            title = "Canvas";
                            url = "https://canvas.manchester.ac.uk/";
                          }
                          {
                            title = "Gitlab";
                            url = "https://gitlab.cs.man.ac.uk";
                          }
                          {
                            title = "Outlook";
                            url = "https://outlook.office.com";
                          }
                        ];
                      }
                    ];
                  }
                  {
                    type = "weather";
                    location = "Manchester, United Kingdom";
                  }
                ];
              }
            ];
          }
        ];
      };
    };
  };
}
