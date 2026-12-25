# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, ... }:

let
  unstable = import <nixos-unstable> { config = { allowUnfree = true; }; };
in {
  imports =
    [ # Include the results of the hardware scan.
      /etc/nixos/hardware-configuration.nix
    ];

  # Bootloader.
  boot.loader.systemd-boot.enable = false;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.grub = {
    enable = true;
    default = "0";
    device = "nodev";
    efiSupport = true;
    useOSProber = true;
  };

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # Enable graphics driver support
  hardware.graphics.enable = true;
  services.xserver.videoDrivers = ["nvidia"];
  hardware.nvidia = {
    # Modesetting is required for Wayland and compositors
    modesetting.enable = true;

    # Use the NVidia open source kernel module (not to be confused with nouveau)
    # Set to true for Turing (GTX 16xx, RTX 20xx) or newer GPUs.
    # Set to false for older Pascal/legacy GPUs.
    open = true;

    # Enable the Nvidia settings menu (accessible via `nvidia-settings`)
    nvidiaSettings = true;

    # Select the appropriate driver version for your specific GPU.
    # NixOS 26.05 introduces `hardware.nvidia.branch` as a choice helper.
    branch = "stable";
  };

  networking.hostName = "Zokor"; # Define your hostname.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;
  networking.networkmanager.plugins = with pkgs; [
    networkmanager-openvpn
  ];
  networking.nftables.enable = false;

  virtualisation.incus = {
    enable = false;
    preseed = {
      networks = [
        {
          config = {
            "ipv4.address" = "auto";
            "ipv6.address" = "none";
            "ipv4.nat" = "true";
          };
          name = "incusbr0";
          type = "bridge";
        }
      ];
      profiles = [
        {
          devices = {
            eth0 = {
              name = "eth0";
              network = "incusbr0";
              type = "nic";
            };
            root = {
              path = "/";
              pool = "default";
              type = "disk";
            };
          };
          name = "default";
        }
      ];
      storage_pools = [
        {
          config = {
            size = "30GiB";
            source = "/var/lib/incus/storage-pools/default";
          };
          driver = "btrfs";
          name = "default";
        }
      ];
    };
  };

  virtualisation.docker = {
    enable = true;
    daemon.settings = {
      data-root = "/work/docker/";
    };
  };


  # Set your time zone.
  time.timeZone = "Asia/Shanghai";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "zh_CN.UTF-8";
    LC_IDENTIFICATION = "zh_CN.UTF-8";
    LC_MEASUREMENT = "zh_CN.UTF-8";
    LC_MONETARY = "zh_CN.UTF-8";
    LC_NAME = "zh_CN.UTF-8";
    LC_NUMERIC = "zh_CN.UTF-8";
    LC_PAPER = "zh_CN.UTF-8";
    LC_TELEPHONE = "zh_CN.UTF-8";
    LC_TIME = "zh_CN.UTF-8";
  };

  i18n.inputMethod = {
    type = "fcitx5";
    enable = true;
    fcitx5.addons = with pkgs; [
       fcitx5-gtk             # alternatively, kdePackages.fcitx5-qt
       qt6Packages.fcitx5-chinese-addons  # table input method support
    ];
  };

  # Enable the X11 windowing system.
  services.xserver.enable = true;

  # Enable the GNOME Desktop Environment.
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable Avahi to find local machines
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
    settings.publish.disable-publishing = false;
  };

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."binli" = {
    isNormalUser = true;
    description = "Li Bin";
    extraGroups = [ "networkmanager" "wheel" "docker" "incus-admin"];
    packages = with pkgs; [
      # thunderbird
      gnomeExtensions.burn-my-windows
      gnomeExtensions.compiz-windows-effect
      gnomeExtensions.coverflow-alt-tab
      gnomeExtensions.desktop-cube
      gnomeExtensions.kimpanel
      gnomeExtensions.moveclock
      gnomeExtensions.status-icons
      go
      tree
    ];
  };

  # Install firefox.
  programs.firefox.enable = true;

  programs.git.enable = true;
  programs.git.prompt.enable = true;
  programs.neovim = {
    enable = true;
    defaultEditor = true;
  };
  programs.vim.enable = true;

  environment.gnome.excludePackages = with pkgs; [
    epiphany
    gnome-calendar
    gnome-maps
    gnome-tour
    yelp
  ];

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  hardware.bluetooth.enable = true;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
  #  vim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
  #  wget
    acpica-tools
    debian-devscripts
    dpkg
    edid-decode
    file
    gcc
    gimp
    git-buildpackage
    google-chrome
    gnumake
    home-manager
    #jq
    libreoffice
    mpv
    #quilt
    shellcheck
    smplayer
    wl-clipboard

    #unstable.github-copilot-cli
    #unstable.opencode
    #unstable.black
    (unstable.python3.withPackages (ps: with ps; [
      flake8
      jinja2
      launchpadlib
      llm-openrouter
      pyyaml
      requests
    ]))
  ];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
    pinentryPackage = pkgs.pinentry-gnome3;
    #pinentryPackage = pkgs.pinentry-curses;
    settings = {
      default-cache-ttl = 14400;
    };
  };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  services.openssh.enable = true;
  services.fwupd.enable = true;
  services.ollama = {
    enable = true;
    package = unstable.ollama-cuda;
    home = "/work/ollama";
  };

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;
  networking.firewall.trustedInterfaces = [ "incusbr0" ];

  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nix.settings.substituters = [
    "https://mirrors.tuna.tsinghua.edu.cn/nix-channels/store"
    "https://cache.nixos.org"
  ];

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "26.11"; # Did you read the comment?

}
