# Configuración del USUARIO sslozfer (Home Manager)

{ config, pkgs, ytm-player, ... }:

{
  # NO CAMBIAR: versión con la que empezaste a usar Home Manager.
  home.stateVersion = "26.05";

  home.username = "sslozfer";
  home.homeDirectory = "/home/sslozfer";
  
  # Paquetes que solo instalás "para vos", sin configuración especial
  home.packages = with pkgs; [
    rofi
    btop
    fastfetch
    pulsemixer
    tty-clock
    wl-clipboard
    awww
    discord
	goose-cli
    stremio-linux-shell
    	
	ytm-player.packages.${pkgs.stdenv.hostPlatform.system}.default
	
    (writeShellApplication {
      name = "wallpaper-selector";
      runtimeInputs = [ rofi awww kitty git imagemagick findutils coreutils procps ];
      text = builtins.readFile ./dotfiles/scripts/wallpaper-selector.sh;
    })
    
  ];

  programs.git = {
    enable = true;
    settings.user = {
      name = "sslozfer";
      email = "sslozfer@gmail.com";
    };
  };

  programs.kitty = {
    enable = true;
    settings = {
      shell = "${pkgs.fish}/bin/fish";
      background_blur = 1;
      window_padding_width = 1;
      cursor_shape = "beam";
      cursor_blink_interval = 0.5;
      hide_window_decorations = true;
      remember_window_size = true;
      enable_audio_bell = false;
    };
  };

  programs.firefox.enable = true;
  
  programs.micro = {
      enable = true;
  };

  programs.yazi = {
      enable = true;
    };
    
  programs.fish = {
        enable = true;
        interactiveShellInit = ''
            set fish_greeting
          '';
      };

  programs.starship = {
    enable = true;
    presets = [
      "nerd-font-symbols"
    ];
  };
  
                  
  # Hyprland: enlace a tu carpeta del repo, se edita sin rebuild
  xdg.configFile."hypr/hyprland.lua".source =
    config.lib.file.mkOutOfStoreSymlink "/home/sslozfer/nixos-config/dotfiles/hypr/hyprland.lua";

  xdg.configFile."hypr/stylix.lua".text = with config.lib.stylix.colors; ''
  	  return {
  	    active_border = "rgba(${base0D}ee)",
  	    inactive_border = "rgba(${base03}aa)",
  	  }
  	'';
  
  # Rofi: copia de solo lectura en el store
  xdg.configFile."rofi" = {
    source = ./dotfiles/rofi;
    recursive = true;   # necesario para poder sumar el archivo de abajo
  };
  
  xdg.configFile."rofi/stylix.rasi".text = with config.lib.stylix.colors; ''
    * {
        font:           "${config.stylix.fonts.monospace.name} ${toString config.stylix.fonts.sizes.popups}";
        background:     #${base00};
        background-alt: #${base01}80;
        foreground:     #${base05};
        selected:       #${base0D};
        active:         #${base0E};
        urgent:         #${base08};
    }
  '';
  
programs.firefox = {
  configPath = ".config/mozilla/firefox";

  profiles = {
    sslofer = {
      id = 0;
      isDefault = true;
      path = "r9crSl4r.Profile 3";
      extensions.force = true; # <--- Agregá esta línea
    };

    music = {
      id = 1;
      path = "5nh7jN9J.Profile 2";
      extensions.force = true; # <--- Y esta línea
    };
  };
};

stylix.targets.firefox.profileNames = [
  "sslofer"
  "music"
];

  stylix.targets.firefox.colorTheme.enable = true;
  
  
  stylix.targets.rofi.enable = false;

	



  # Configuración permanente de Goose apuntando a tu llama-server local
  home.sessionVariables = {
    GOOSE_PROVIDER = "openai";
    GOOSE_MODEL = "Qwen3-Coder-30B-A3B-Instruct-Q4_K_M.gguf";
    GOOSE_MODE = "auto";
    OPENAI_HOST = "http://localhost:8080";
    OPENAI_TIMEOUT = "3600";
    OPENAI_API_KEY = "sk-local";
  };

 

}
