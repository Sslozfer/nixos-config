# Configuración del SISTEMA. Lo personal (programas de usuario, dotfiles) está en home.nix

{ config, pkgs, nixpkgs-stable, lib, ... }:

let
  # Tu versión de llama-cpp para la GPU AMD (ROCm)
  llama-cpp-rocm = pkgs.llama-cpp.override { rocmSupport = true; };
in

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];

  # Activa flakes y el comando `nix` nuevo
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 5; # limite de versiones en el menu de arranque
  boot.loader.efi.canTouchEfiVariables = true;

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  networking.hostName = "nixos"; # Define your hostname.

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "America/Argentina/Buenos_Aires";

  # Select internationalisation properties.
  i18n.defaultLocale = "es_AR.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "es_AR.UTF-8";
    LC_IDENTIFICATION = "es_AR.UTF-8";
    LC_MEASUREMENT = "es_AR.UTF-8";
    LC_MONETARY = "es_AR.UTF-8";
    LC_NAME = "es_AR.UTF-8";
    LC_NUMERIC = "es_AR.UTF-8";
    LC_PAPER = "es_AR.UTF-8";
    LC_TELEPHONE = "es_AR.UTF-8";
    LC_TIME = "es_AR.UTF-8";
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."sslozfer" = {
    isNormalUser = true;
    description = "sslozfer";
    extraGroups = [ "networkmanager" "wheel" "video" "render" ]; # video/render: acceso a la GPU (ROCm)
  };

  security.sudo.wheelNeedsPassword = false;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # Solo lo básico a nivel sistema. El resto está en home.nix
  environment.systemPackages = [
    pkgs.git
    pkgs.micro
    pkgs.python3
    pkgs.uv
    pkgs.tmux
    llama-cpp-rocm    # Herramientas nativas de llama-cpp (llama-server, llama-cli) con ROCm
  ];

  environment.variables = {
    EDITOR = "micro";
    VISUAL = "micro";

    HSA_OVERRIDE_GFX_VERSION = "10.3.0"; # necesario para la RX 6600 XT
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };

  nix.settings.auto-optimise-store = true;

  programs.hyprland.enable = true;
  programs.nix-ld.enable = true;
  programs.steam.enable = true; # Steam necesita cosas a nivel sistema (drivers 32 bits, firewall, udev),

  stylix = {
    enable = true;
    image = ./wallpapers/actual.jpg;
    polarity = "dark";
    opacity.terminal = 0.95;
    fonts.sizes.terminal = 11;
    fonts.monospace = {
      package = pkgs.nerd-fonts.space-mono;
      name = "SpaceMono Nerd Font";
    };
  };

   
  zramSwap.enable = true; # zram comprime en RAM antes de ir al disco.
  swapDevices = [ {
    device = "/var/lib/swapfile";
    size = 32 * 1024; 
  } ];

  hardware.graphics = {
    enable = true;
    enable32Bit = true; # Steam necesita los drivers de 32 bits
  };

  hardware.amdgpu.initrd.enable = true;

  system.stateVersion = "26.05"; # NO CAMBIAR: versión con la que se instaló esta máquina.







  # Mantiene los permisos de paso en /home/sslozfer tras cada rebuild para que llama-cpp lea ModelosIA
  systemd.tmpfiles.rules = [
    "d /home/sslozfer 0755 sslozfer users -"
  ];


  # Permite que tus sesiones de tmux/opencode sigan vivas aunque Hyprland se cierre o crashee
  users.users."sslozfer".linger = true;

  # --- SERVIDOR DE IA LOCAL BAJO DEMANDA (NO ARRANCA AL PRENDER LA PC) ---
  services.llama-cpp = {
    enable = true;
    package = llama-cpp-rocm;
    settings = {
      model = "/home/sslozfer/ModelosIA/Qwen3-Coder-30B-A3B-Instruct-Q4_K_M.gguf";
      port = 8080;
      ctx-size = 32768;
      jinja = true;
      n-gpu-layers = 12;
      batch-size = 512;
      ubatch-size = 512;
      parallel = 1;
      flash-attn = "off";
    };
  };

  systemd.services.llama-cpp = {
    restartIfChanged = false;
    stopIfChanged = true;
    wantedBy = lib.mkForce [ ];
    environment = {
      HSA_OVERRIDE_GFX_VERSION = "10.3.0";
    };
    serviceConfig = {
      ProtectHome = lib.mkForce "read-only";
      Nice = 19;
      IOSchedulingClass = "best-effort";
      IOSchedulingPriority = 7;
      OOMScoreAdjust = 1000;
    };
  };






}
