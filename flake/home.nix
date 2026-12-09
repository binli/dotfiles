{ config, pkgs, lib, ... }:

{
  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  home.username = "binli";
  home.homeDirectory = "/home/binli";

  # This value determines the Home Manager release that your configuration is
  # compatible with. This helps avoid breakage when a new Home Manager release
  # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "26.05"; # Please read the comment before changing.

  # The home.packages option allows you to install Nix packages into your
  # environment.
  home.packages = with pkgs; [
    # # Adds the 'hello' command to your environment. It prints a friendly
    # # "Hello, world!" when run.
    # pkgs.hello
    cloudflared
    foliate
    gh
    oath-toolkit
    rclone
    ripgrep
    tmux

    # # It is sometimes useful to fine-tune packages, for example, by applying
    # # overrides. You can do that directly here, just don't forget the
    # # parentheses. Maybe you want to install Nerd Fonts with a limited number of
    # # fonts?
    # (pkgs.nerdfonts.override { fonts = [ "FantasqueSansMono" ]; })

    # # You can also create simple shell scripts directly inside your
    # # configuration. For example, this adds a command 'my-hello' to your
    # # environment:
    # (pkgs.writeShellScriptBin "my-hello" ''
    #   echo "Hello, ${config.home.username}!"
    # '')
  ];

  # Home Manager is pretty good at managing dotfiles. The primary way to manage
  # plain files is through 'home.file'.
  home.file = let
    dotfiles = ../homerc;
    dotfiles_c = /work/init/dotfiles_c;
  in {
    # # Building this configuration will create a copy of 'dotfiles/screenrc' in
    # # the Nix store. Activating the configuration will then make '~/.screenrc' a
    # # symlink to the Nix store copy.
    # ".screenrc".source = dotfiles/screenrc;
    ".config/github-copilot/apps.json".source = "${dotfiles_c}/config/github-copilot/apps.json";
    ".config/rclone/rclone.conf".source = "${dotfiles_c}/config/rclone/rclone.conf";
    ".gitconfig_ubuntu".source = "${dotfiles}/gitconfig_ubuntu";
    ".gitconfig_canonical".source = "${dotfiles_c}/gitconfig_canonical";
    ".sesame".source = "${dotfiles_c}/sesame";
    ".ssh/authorized_keys".source = "${dotfiles_c}/ssh/authorized_keys";
    ".ssh/id_ed25519".source = "${dotfiles_c}/ssh/id_ed25519";
    ".ssh/id_ed25519.pub".source = "${dotfiles_c}/ssh/id_ed25519.pub";
    ".tmux.conf".source = "${dotfiles}/tmux.conf";
    "launchpad.credentials".source = "${dotfiles_c}/launchpad.credentials.binli";

    # # You can also set the file content immediately.
    # ".gradle/gradle.properties".text = ''
    #   org.gradle.console=verbose
    #   org.gradle.daemon.idletimeout=3600000
    # '';
  };

  # Home Manager can also manage your environment variables through
  # 'home.sessionVariables'. These will be explicitly sourced when using a
  # shell provided by Home Manager. If you don't want to manage your shell
  # through Home Manager then you have to manually source 'hm-session-vars.sh'
  # located at either
  #
  #  ~/.nix-profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  ~/.local/state/nix/profiles/profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  /etc/profiles/per-user/binli/etc/profile.d/hm-session-vars.sh
  #
  home.sessionPath = [
    "$HOME/.nix-profile/bin"
    "$HOME/bin"
  ];

  home.sessionVariables = {
    EDITOR = "vim";
    NIXPKGS_ALLOW_UNFREE = 1;
  };

  dconf.settings = {
    "org/gnome/Console" = {
      custom-font = "Monospace 10";
      font-scale = 1.5;
      use-system-font = false;
    };
    "org/gnome/desktop/calendar" = {
      show-weekdate = true;
    };
    "org/gnome/desktop/interface" = {
      accent-color = "green";
      color-scheme = "prefer-dark";
      clock-show-weekday = true;
      gtk-enable-primary-paste = true;
      show-battery-percentage = true;
    };
    "org/gnome/desktop/privacy" = {
      remember-recent-files = false;
    };
    "org/gnome/desktop/session" = {
      idle-delay = lib.hm.gvariant.mkUint32 0;
    };
    "org/gnome/desktop/wm/keybindings" = {
      switch-to-workspace-1 = ["<Super>1"];
      switch-to-workspace-2 = ["<Super>2"];
      switch-to-workspace-3 = ["<Super>3"];
      switch-to-workspace-4 = ["<Super>4"];
      switch-applications = [];
      switch-applications-backward = [];
      switch-windows = ["<Alt>Tab"];
      switch-windows-backward = ["<Shift><Alt>Tab"];
    };
    "org/gnome/settings-daemon/plugins/power" = {
      sleep-inactive-ac-type = "nothing";
      sleep-inactive-battery-timeout = 7200;
    };
    "org/gnome/settings-daemon/plugins/media-keys" = {
      custom-keybindings = [
        "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/console/"
      ];
    };
    "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/console" = {
      binding = "<Super>Return";
      command = "ptyxis";
      name = "Console";
    };
    "org/gnome/shell/keybindings" = {
      switch-to-application-1 = [];
      switch-to-application-2 = [];
      switch-to-application-3 = [];
      switch-to-application-4 = [];
    };
    "org/gnome/shell" = {
      disable-user-extensions = false;
      enabled-extensions = with pkgs.gnomeExtensions; [
        burn-my-windows.extensionUuid
        compiz-windows-effect.extensionUuid
        coverflow-alt-tab.extensionUuid
        desktop-cube.extensionUuid
        kimpanel.extensionUuid
        moveclock.extensionUuid
        status-icons.extensionUuid
      ];
    };
    "org/gnome/shell/extensions/moveclock" = {
      clock-before-statusmenu = true;
    };
  };

  programs.git = {
    enable = true;
    settings = {
      user.name = "Bin Li";
      user.email = "libin3479@gmail.com";
      alias.st = "status";
      alias.ca = "commit --trailer \"Assisted-by\:\ GPT-6.2 Sol\"";
      alias.csa = "commit --signoff --trailer \"Assisted-by\:\ GPT-6.2 Sol\"";
      init.defaultBranch = "main";
      url = {
        "git+ssh://binli@git.launchpad.net/ubuntu/+source/" = {
          insteadOf = "u:";
        };
        "git+ssh://binli@git.launchpad.net/" = {
          insteadof = "lp:";
        };
      };
    };
    signing = {
      key = "F6FD6C84E7A3C2E8";
      signByDefault = true;
    };
    includes = [
      {
        condition = "gitdir:/source/ubuntu/";
        path = "~/.gitconfig_ubuntu";
      }
      {
        condition = "gitdir:/source/gits/canonical/";
        path = "~/.gitconfig_ubuntu";
      }
      {
        condition = "gitdir:/source/oem/";
        path = "~/.gitconfig_ubuntu";
      }
      {
        condition = "gitdir:/source/sutton/";
        path = "~/.gitconfig_ubuntu";
      }
      {
        condition = "gitdir:/source/kernel/";
        path = "~/.gitconfig_canonical";
      }
    ];
  };

  programs.vim = {
    enable = true;
    defaultEditor = true;
    plugins = with pkgs.vimPlugins; [
      auto-pairs
      copilot-vim
      vim-dirdiff
      vim-surround
    ];
    settings = {
      backupdir = [ "/tmp/vimbk/" ];
      undodir = [ "/tmp/vimbk/" ];
      expandtab = true;
      shiftwidth = 4;
      tabstop = 4;
      undofile = true;
      mouse = "r";
    };
    extraConfig = ''
      set encoding=utf-8
      set list listchars=tab:→\ ,trail:·
      let g:DirDiffExcludes = ".bzr,.git,.*.swp,*.in,cscope.*,*~,*.lo"
      if has("autocmd")
        au BufReadPost * if line("'\"") > 1 && line("'\"") <= line("$") | exe "normal! g'\"" | endif
      endif
    '';
  };

  programs.bash = {
    enable = true;
    historyControl = ["ignoreboth"];
    shellAliases = {
      e = "exit";
      ".." = "cd ..";
      sso = "oathtool -b --totp $OATH_KEY";
      tmux = "tmux attach";
    };
    sessionVariables = {
      DEBEMAIL="binli@ubuntu.com";
      DEBFULLNAME="Bin Li";
    };
    historyIgnore = [
      "ls"
      "cd"
      "exit"
    ];
    historySize = 20000;
    bashrcExtra =
    ''
        PS1='\[\e[32;1m\]\u\[\e[0m\]@\[\e[34;1m\]\[\e[33;1m\]Ca\[\e[0m\]n\[\e[0m\]\[\e[31;1m\]o\[\e[0m\]\[\e[33;1m\]n\[\e[0m\]\[\e[32;1m\]i\[\e[0m\]\[\e[34;1m\]c\[\e[0m\]\[\e[32;1m\]a\[\e[0m\]\[\e[31;1m\]l\[\e[0m\]:\[\e[34;1m\]\w\[\e[0m\]\[\e[35;1m\]$(__git_ps1)\[\e[0m\]$ '
        if [ ! -d "/tmp/vimbk" ] ; then
          mkdir -p /tmp/vimbk /tmp/nvimbk
        fi
        source /work/init/env
    '';
  };
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings."*" = {
      UserKnownHostsFile = "/dev/null";
      controlMaster = "auto";
      controlPersist = "5m";
      StrictHostKeyChecking = "no";
      LogLevel = "ERROR";
    };
    settings."*.local 10.106.*.*" = {
      User = "ubuntu";
    };
    settings."bjp" = {
      User = "binli";
      ForwardAgent = true;
      HostName = "bjp-vpn1.canonical.is";
      ProxyCommand = "/nix/store/*-cloudflared-*/bin/cloudflared access ssh --hostname %h";
    };
  };
  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
