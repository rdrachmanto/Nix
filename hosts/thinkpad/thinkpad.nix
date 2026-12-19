{ config, pkgs, inputs, ... }:
{
  nix.settings.extra-trusted-substituters = "https://cache.nixos-cuda.org";
  nix.settings.extra-trusted-public-keys = "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M=";

  imports = [
    ../../base.nix
    ./hardware-configuration.nix
  ];

  # Set timezone
  time.timeZone = "America/New_York";

  # Set device hostname
  networking.hostName = "rd-thinkpad";

  # Enable Ethernet sharing Wifi
  networking.firewall.trustedInterfaces = [ "enp0s31f6" ];


  environment.systemPackages = with pkgs; [
    # WM-specific settings
    # bar, notifications, OSD, launcher, etc.
    # inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default
    jq

    libnotify
    fuzzel
    brightnessctl
    awww
    udiskie

    inputs.qml-niri.packages.${pkgs.stdenv.hostPlatform.system}.quickshell
    pkgs.kdePackages.qtdeclarative
    
    grim
    slurp
    
    wl-clipboard
    wl-clip-persist
    cliphist

    # Desktop
    firefox
    alacritty
    qbittorrent

    adwaita-icon-theme
    nautilus
    
    celluloid
    zathura
    onlyoffice-desktopeditors
    swayimg

    powertop
    nvtopPackages.nvidia

    yt-dlp

    (pkgs.texlive.combine {
      inherit (pkgs.texlive) scheme-medium
        wrapfig capt-of;
      # Add other packages here
    })
    texlive.combined.scheme-medium
    texlivePackages.wrapfig2
    typst
    tinymist

    claude-code

    # Programming languages
    dbeaver-bin

    phpPackages.composer
    php
    phpactor
    phpstan

    gnumake
    gcc
    
    nil
    nixfmt

    vscode-langservers-extracted
    emmet-language-server

    micromamba
    python313
    python313Packages.virtualenv
    python313Packages.pip
    python313Packages.ruff
    basedpyright

    bash-language-server

    janet
    jpm

    # arduino-cli
    # R  # Don't forget to do `install.packages("languageserver")` in the R console
    
    # Dev Niceties
    emacs-pgtk
    vscode-fhs

    winbox4
    
    # Niri-specific
    xwayland-satellite
  ];

  programs = {
    nix-ld.enable = true;
    nix-ld.libraries = with pkgs; [
      stdenv.cc.cc.lib   # libstdc++
      zlib
      glib
      libGL
      libX11
    ];

    niri.enable = true;
    xwayland.enable = true;

    neovim = {
      enable = true;
      vimAlias = true;
      viAlias = true;
    };

    zsh = {
      enable = true;
      autosuggestions.enable = true;
      enableCompletion = true;
      enableLsColors = true;
    };
    
    git = {
      enable = true;
      config = {
        init = {
          defaultBranch = "main";
        };
      };
    };

    direnv = {
      enable = true;
      nix-direnv.enable = true;
    };

    java = {
      enable = true;
      package = pkgs.jdk17;
    };

    steam = {
      enable = true;
      remotePlay.openFirewall = true; # Open ports in the firewall for Steam Remote Play
      dedicatedServer.openFirewall = true; # Open ports in the firewall for Source Dedicated Server
      extraCompatPackages = with pkgs; [ proton-ge-bin ];
      extraPackages = with pkgs; [ gamescope ];
    };
  };

  fonts = {
    fontconfig.enable = true;
    packages = with pkgs; [
      nerd-fonts.iosevka
      maple-mono.NF
    ];
  };

  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-gnome
    ];
  };

  services = {
    # xserver.enable = true;

    xserver.videoDrivers = [
      "modesetting"
      "nvidia"
    ];
    flatpak.enable = true;
    udisks2.enable = true;
    gvfs.enable = true;
    upower = {
      enable = true;
    };
    fwupd.enable = true;

    pipewire.wireplumber.extraConfig."10-bluez" = {
      "monitor.bluez.properties" = {
        "bluez5.roles" = [ "a2dp_sink" "a2dp_source" "hfp_ag" "hsp_ag" ];
        "bluez5.hfphsp-backend" = "native";
        "bluez5.enable-msbc" = true;
      };
    };

    greetd = {
      enable = true;
      settings.default_session = {
        command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --cmd niri-session";
        user = "greeter";
      };
    };

    auto-cpufreq = {
      enable = true;
      settings.battery = {
        governor = "powersave";
        turbo = "never";
      };
      settings.charger = {
        governor = "performance";
        turbo = "auto";
      };
    };

    avahi = {
      enable = true;
      nssmdns4 = true;
    };

    syncthing = {
      enable = true;
      user = "rd";
      dataDir = "/home/rd";

      overrideDevices = true;
      overrideFolders = true;
      guiAddress = "127.0.0.1:8384";
      openDefaultPorts = true;
      
      settings = {
        devices = {
          "rd-batavia" = {
            id = "MGJE545-NVYE7C7-L6QWLCQ-DERIKOF-LS3XWYC-YFE4JX2-LAAX5WO-MNNJ2AR";
            addresses = [ "tcp://100.118.182.21" ];
          };
        };
        folders = {
          "Documents" = {
            path = "/home/rd/Documents";
            devices = [ "rd-batavia" ];
            ignorePerms = false;
          };
          "Research" = {
            path = "/home/rd/Research";
            devices = [ "rd-batavia" ];
            ignorePerms = false;
          };
        };
      };
    };
  };

  systemd.user.services.bt-agent = {
     description = "Bluetooth pairing agent";
     wantedBy = [ "graphical-session.target" ];
     partOf = [ "graphical-session.target" ];
     serviceConfig = {
       ExecStart = "${pkgs.bluez-tools}/bin/bt-agent -c NoInputNoOutput";
       Restart = "on-failure";
     };
   };

  virtualisation.podman = {
    enable = true;
    dockerCompat = true;
  };

  hardware = {
    graphics.enable = true;
    bluetooth = {
      enable = true;
      settings.General = {
        ControllerMode = "dual";
        Experimental = true;
        JustWorksRepairing = "always";
      };
    };      
    nvidia = {
      modesetting.enable = true;
      powerManagement.enable = false;
      powerManagement.finegrained = false;
      open = true;
      nvidiaSettings = true;

      package = config.boot.kernelPackages.nvidiaPackages.stable;

      prime = {
        offload = {
          enable = true;
          enableOffloadCmd = true;
        };
        intelBusId = "PCI:0:2:0";
        nvidiaBusId = "PCI:1:0:0";
      };
    };
  };

  # Power management
  powerManagement.enable = true;

  environment.variables = {
    GSK_RENDER = "ngl";
    GSK_RENDERER = "ngl";
  };
  
  environment.etc."xdg-desktop-portal/niri-portals.conf".text = ''
    [preferred]
    org.freedesktop.impl.portal.FileChooser=gnome;
    org.freedesktop.impl.portal.Access=gnome;
    org.freedesktop.impl.portal.Notification=gnome;
    org.freedesktop.impl.portal.Secret=gnome-keyring;
  '';  

  security.polkit.enable = true;
  security.soteria.enable = true;
}
