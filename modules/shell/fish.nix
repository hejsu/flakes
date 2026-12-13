{ self, lib, config, pkgs, ... }:

let cfg = config.modules.shell.fish; in {
  options.modules.shell.fish = with lib; with types; {
    enable = mkEnableOption "Fish shell";

    shellInit = mkOption {
      type = lines;
      default = "";
      description = "Fish script to run in all sessions (environment & paths).";
    };

    loginInit = mkOption {
      type = lines;
      default = "";
      description = "Fish script to run only when (status is-login).";
    };

    interactiveInit = mkOption {
      type = lines;
      default = "";
      description = "Fish script to run only when (status is-interactive).";
    };

    interactiveFiles = mkOption {
      type = listOf (either str path);
      default = [ ];
      description = "External fish files to source only when (status is-interactive).";
    };
  };

  config = lib.mkIf cfg.enable {
    environment.shells = [ pkgs.fish ];
    users.defaultUserShell = pkgs.fish;

    programs.fish.enable = true;

    home.configFile = {
      "fish/config.fish".text = ''
        # 1. Base Environment & Paths (Always loaded)
        source "${config.hjem.users.${config.user.name}.environment.loadEnv}"
        ${lib.concatMapStringsSep "\n" (p: "fish_add_path -m '${p}'") config.home.sessionPath}

        # modules.shell.fish.shellInit
        ${cfg.shellInit}

        # 2. Login Session Hooks (status is-login)
        if status is-login
          ${cfg.loginInit}
        end

        # 3. Interactive Session Setup (status is-interactive)
        if status is-interactive
          set -g async_prompt_functions fish_right_prompt

          # modules.shell.fish.interactiveInit
          ${cfg.interactiveInit}

          # modules.shell.fish.interactiveFiles
          ${lib.concatMapStringsSep "\n" (f: "test -r '${toString f}'; and source '${toString f}'") cfg.interactiveFiles}
        end
      '';

      "fish/conf.d".source = "${self.configDir}/fish/conf.d";
      "fish/functions".source = "${self.configDir}/fish/functions";
      "fish/completions".source = "${self.configDir}/fish/completions";
      "fish/themes".source = "${self.configDir}/fish/themes";

      "yazi".source = "${self.configDir}/yazi";
    };

    environment.shellAliases.yz = "yazi";

    programs.zoxide = {
      enable = true;
      excludeDirs = [
        config.home.dir
        "/tmp"
        "/tmp/*"
        "/private/tmp"
        "/private/tmp/*"
        "/var"
        "/var/*"
        "/private/var"
        "/private/var/*"
        "/proc"
        "/proc/*"
        "/sys"
        "/sys/*"
        "/run"
        "/run/*"
        "/nix/store"
        "/nix/store/*"
        "*/.Trash"
        "*/.Trash/*"
        "*/node_modules"
        "*/node_modules/*"
        "*/dist"
        "*/dist/*"
        "*/build"
        "*/build/*"
      ];
    };

    # System-wide so NixOS links it into /etc/terminfo for sudo/sudoedit and root shells.
    environment.systemPackages = [ pkgs.kitty.terminfo ];

    user.packages = with pkgs; [
      # CLI core & tools
      fishPlugins.async-prompt
      coreutils
      fzf
      yazi
      ripgrep
      wget
      jq
    ];
  };
}
