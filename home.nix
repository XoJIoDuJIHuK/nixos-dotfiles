{ config, pkgs, pkgs-unstable, username, hostname, inputs, self, caelestia-shell, ... }:
let
  dotfilesDir = "/home/${username}/.dotfiles";
  cwim-kanban = pkgs.callPackage ./configs/cwim-kanban.nix { };
in {
  imports = [
    ./configs/mail.nix
    caelestia-shell.homeManagerModules.default
  ];

  home.username = username;
  home.homeDirectory = "/home/${username}";

  fonts.fontconfig.enable = true;

  home.packages = with pkgs; [
    cwim-kanban

    firefox
    brave
    qutebrowser
    inputs.zen-browser.packages."${pkgs.stdenv.hostPlatform.system}".default

    git
    neovim
    htop
    btop
    fastfetch
    kitty
    keepassxc
    syncthing
    gcc # for nvim
    fd # `file` alternative for nvim

    steam
    lutris
    protonup-qt

    hyprland
    hypridle
    hyprlock
    hyprpaper
    hyprshade

    rofi
    waybar
    wlogout
    waypaper

    sing-box
    zsh
    fzf # for nvim
    ripgrep # for nvim
    jq  # for nvim
    eza  # modern ls replacement
    zoxide  # smart cd
    wlogout  # for logging out screen
    killall  # for waybar
    cliphist # speaks for itself
    (python3.withPackages (ps: with ps; [
      psycopg2
    ])) # already ships python binary
    postgresql
    wl-clipboard
    chroma # for syntax highlighting in ccat
    wget # for mason
    unzip
    brightnessctl
    hyprpicker  # color picker
    pulseaudio
    grimblast # for screenshots
    pinta # for screenshot editing
    numbat # tui calculator
    qbittorrent
    uv
    tmux
    lazydocker
    lazygit
    lazysql
    telegram-desktop
    # session-desktop # node js error. unable to update
    yazi
    nautilus
    claude-code
    thunderbird
    pdftk
    nodejs_24  # just for npm for nvim plugins. what a waste
    deno  # for yt-dlp
    pnpm
    yarn # for frontend projects that require it. also a waste
    # mongodb-compass
    prettier
    # nomachine-client # hash does not match for some reason, unable to update;
    dwarf-fortress
    yt-dlp
    ffmpeg
    gnumake
    cmake  # to build caelestia
    ninja  # to build caelestia
    ncdu # tui for examining occupied space
    nix-tree # tui for examining space occupied by each package with dependencies
    mpv
    deepfilternet  # for noise suppression in discord
    nvtopPackages.full  # btop for gpus
    usbutils # for android phone connection
    simple-mtpfs # for android phone connection
    # …/.dotfiles  master INS ❯ mkdir ~/android-mount
    # …/.dotfiles  master INS ❯ simple-mtpfs ~/android-mount
    # …/.dotfiles  master INS ❯ simple-mtpfs --list-devices
    trashy
    pandoc # for md2pdf: `pandoc document.md --pdf-engine=weasyprint -o document.pdf`
    krita
    prusa-slicer

    bitwarden-desktop
    bitwarden-cli

    # office suites
    libreoffice-qt-fresh
    hunspell
    hunspellDicts.uk_UA
    texliveMedium # for formulas in libreoffice. bruh

    # fonts
    nerd-fonts.jetbrains-mono
    nerd-fonts.fira-code
    fira-sans
    nerd-fonts.iosevka
    nerd-fonts.hack
    font-awesome
    inter

    docker
    docker-compose
    dotenv-cli
    snip # tool to use with opencode, reduces output of cli command calls
    # NOTE: opencode itself is installed via programs.opencode below;
    # don't add it to home.packages again or buildEnv fails on conflicting share/config.json
    pkgs-unstable.orca-slicer
  ];

  home.pointerCursor = {
    gtk.enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Classic";
    size = 24;
  };

  programs.starship = {
    enable = true;
    enableZshIntegration = true;
  };

  xdg = {
    # creates cascade of symlinks. to check if everything works fine, use `realpath` on a symlink
    configFile = {
      "btop".source          = config.lib.file.mkOutOfStoreSymlink "${dotfilesDir}/configs/btop";
      "caelestia".source     = config.lib.file.mkOutOfStoreSymlink "${dotfilesDir}/configs/caelestia";
      "foot".source          = config.lib.file.mkOutOfStoreSymlink "${dotfilesDir}/configs/foot";
      "hypr".source          = config.lib.file.mkOutOfStoreSymlink "${dotfilesDir}/configs/hypr";
      "kitty".source         = config.lib.file.mkOutOfStoreSymlink "${dotfilesDir}/configs/kitty";
      "nvim".source          = config.lib.file.mkOutOfStoreSymlink "${dotfilesDir}/configs/nvim";
      "rofi".source          = config.lib.file.mkOutOfStoreSymlink "${dotfilesDir}/configs/rofi";
      "waybar".source        = config.lib.file.mkOutOfStoreSymlink "${dotfilesDir}/configs/waybar";
      "waypaper".source      = config.lib.file.mkOutOfStoreSymlink "${dotfilesDir}/configs/waypaper";
      "yazi".source          = config.lib.file.mkOutOfStoreSymlink "${dotfilesDir}/configs/yazi";
      "starship.toml".source = config.lib.file.mkOutOfStoreSymlink "${dotfilesDir}/configs/starship.toml";
      "pipewire/pipewire.conf.d/99-input-denoising.conf".text = ''
context.modules = [
  {
    name = libpipewire-module-filter-chain
    args = {
      node.description =  "DeepFilter Noise Canceling Source"
      media.name =  "DeepFilter Noise Canceling Source"
      filter.graph = {
        nodes = [
          {
            type = ladspa
            name = "DeepFilter Mono"
            # FIXED: Correct filename is libdeep_filter_ladspa.so
            plugin = "${pkgs.deepfilternet}/lib/ladspa/libdeep_filter_ladspa.so"
            # FIXED: Correct label for DeepFilterNet
            label = "deep_filter_mono"
          }
        ]
      }
      capture.props = {
        node.name =  "capture.DeepFilter_source"
        node.passive = true
        audio.rate = 48000
      }
      playback.props = {
        node.name =  "deepfilter_source"
        media.class = Audio/Source
        audio.rate = 48000
      }
    }
  }
]
      '';
    };

    # for consistency in file pickers
    portal = {
      enable = true;
      xdgOpenUsePortal = true; # Ensures 'xdg-open' uses the portal
      extraPortals = [
        pkgs.xdg-desktop-portal-gtk     # The file picker we want
        pkgs.xdg-desktop-portal-hyprland # Needed for screen sharing
      ];

      # This is the critical part: tell the system WHICH portal to use for what.
      config = {
        common = {
          default = [ "gtk" ];
          # Force Hyprland for screen sharing/screenshots
          "org.freedesktop.impl.portal.ScreenCast" = [ "hyprland" ];
          "org.freedesktop.impl.portal.Screenshot" = [ "hyprland" ];
        };
      };
    };
  };

  # theming
  gtk = {
    enable = true;
    theme = {
      name = "Tokyonight-Dark-B";
      package = pkgs.tokyonight-gtk-theme;
    };
    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme;
    };
    font = {
      name = "Inter";
      size = 11;
    };

    # Ensure gtk-4.0 uses the theme (for "modern" libadwaita apps)
    gtk3.extraConfig = {
      gtk-application-prefer-dark-theme = 1;
    };
    gtk4.extraConfig = {
      gtk-application-prefer-dark-theme = 1;
    };
  };

  # Also set Qt to use the GTK style so Qt apps match
  qt = {
    enable = true;
    platformTheme.name = "gtk";
    style.name = "gtk3";
  };

  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
      gtk-theme = "Tokyonight-Dark-B";    # Must match your gtk.theme.name
      icon-theme = "Papirus-Dark";        # Papirus looks much more modern than hicolor
    };
    # Forcing standard file picker settings (optional but good for consistency)
    "org/gtk/settings/file-chooser" = {
      sort-directories-first = true;
    };
  };


  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.fzf = {
    enable = true;
    enableZshIntegration = true; # Replaces: source <(fzf --zsh)
  };

  # 4. Configure Direnv (cleaner than the OMZ plugin)
  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
    nix-direnv.enable = true;
  };

  # Optional: Configure Git
  programs.git = {
    enable = true;
    settings.user = {
      name = "Aleh Tachyla";
      email = "tochilo.oleg@yandex.by";
    };
  };


  programs.zsh = {
    enable = true;
    enableCompletion = true; # Auto-compiles completion dumps (performance boost)

    history = {
      size = 10000;
      save = 10000;
      path = "${config.home.homeDirectory}/.zsh_history";
      append = true;      # setopt appendhistory
      share = false;      # Equivalent to disabling share_history if you want strictly "append" behavior
    };

    oh-my-zsh = {
      enable = true;

      plugins = [
        "colorize"       # syntax highlighting for file contents when using cat: `ccat file.py`
        "copybuffer"     # press Ctrl+O to copy current command
        "copyfile"       # provides `copyfile` binary to copy file contents to clipboard
        "dotenv"         # auto-loads .env files when cd'ing into directories
        "dirhistory"     # navigate directory history with Alt+Left/Right(back/forth)/Up/Down(to parent/to child)
        "docker"         # auto-completion for docker commands
        "docker-compose" # auto-completion for docker-compose commands
        "git"            # git aliases (gst, gco, etc.) and completion
        "pip"            # auto-completion for pip commands
        "ssh"            # auto-completion for ssh hosts
        "ssh-agent"      # automatically manages ssh-agent and loads keys
        "sudo"           # press Esc twice to prefix current command with sudo
        "ufw"            # auto-completion for ufw firewall commands
        "vi-mode"        # vim-style keybindings in zsh (one Esc to enter, i to exit)
      ];
    };

    # 1. High-level options for the most common plugins
    # Home Manager handles the installation and sourcing automatically.
    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    shellAliases = {
      l = "eza -la -h";
      v = "nvim";
      update = "sudo nixos-rebuild switch --flake /home/aleh/.dotfiles#${hostname}";
      update-flake = "nix flake update";
      lg = "lazygit";
      ld = "lazydocker";
    };

    # Instead of 'source /path/to/plugin' in .zshrc, you define them here.
    plugins = [
    ];

    initContent = ''
      export EDITOR=nvim
      export PATH="$PATH:$HOME/.local/bin"
    '';
  };

  programs.tmux = {
    enable = true;

    keyMode = "vi";
    mouse = true;
    escapeTime = 0;
    baseIndex = 1;
    historyLimit = 2000;

    # Using 'pkgs.tmuxPlugins' allows Nix to handle versioning and installation
    plugins = with pkgs.tmuxPlugins; [
      {
        plugin = tokyo-night-tmux;
        extraConfig = ''
          set -g @theme_variation 'moon'
        '';
      }
      {
        plugin = resurrect;
        extraConfig = ''
          # Resurrect Settings
          set -g @resurrect-strategy-vim 'session'
          set -g @resurrect-strategy-nvim 'session'
          set -g @resurrect-capture-pane-contents 'on'

          # Explicitly define the save directory
          set -g @resurrect-dir '~/.tmux/resurrect'

          # Hook to ensure the directory exists when tmux starts
          # This fixes the issue where saving fails on a fresh install
          run-shell 'mkdir -p ~/.tmux/resurrect'
        '';
      }
      {
        plugin = continuum;
        extraConfig = ''
          set -g @continuum-restore 'on'
          set -g @continuum-save-interval '15'
          set -g @continuum_save_dir '~/.tmux/resurrect' # This is usually handled by resurrect
          run-shell 'mkdir -p ~/.tmux/resurrect'
        '';
      }
    ];

    # This reads your local file and appends it to the generated config
    extraConfig = builtins.readFile ./configs/tmux.conf;
  };

  programs.home-manager.enable = true;

  programs.caelestia = {
    enable = true;
    cli.enable = true;
    systemd.enable = true;
    systemd.target = "default.target";
  };

  services.udiskie.enable = true;

  programs.opencode = {
    enable = true;
    package = pkgs-unstable.opencode;
    settings = {
      "$schema" = "https://opencode.ai/config.json";
      mcp.kanban = {
        type = "local";
        command = [ "${cwim-kanban}/bin/kanban" "mcp" ];
        enabled = true;
      };
    };
  };

  # Optional: keep the Kanban web UI running in the background at http://localhost:8080
  systemd.user.services.cwim-kanban = {
    Unit.Description = "CWIM Kanban Web Dashboard";
    Install.WantedBy = [ "default.target" ];
    Service = {
      ExecStart = "${cwim-kanban}/bin/kanban --no-open --port 12345";
      Restart = "on-failure";
    };
  };

  home.stateVersion = "26.05";
}
