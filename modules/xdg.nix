{ lib, config, ... }:

let cfg = config.modules.xdg; in {
  options.modules.xdg = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enforce XDG base directories for common programs.";
    };
  };

  config = lib.mkIf cfg.enable {
    environment.variables = {
      # Shells
      ZDOTDIR = "${config.home.configDir}/zsh";
      INPUTRC = "${config.home.configDir}/readline/inputrc";
      LESSHISTFILE = "${config.home.stateDir}/lesshst";

      # Node / NPM
      NPM_CONFIG_USERCONFIG = "${config.home.configDir}/npm/npmrc";
      NPM_CONFIG_CACHE = "${config.home.cacheDir}/npm";
      NODE_REPL_HISTORY = "${config.home.stateDir}/node_repl_history";

      # Toolchains / Dev
      DOCKER_CONFIG = "${config.home.configDir}/docker";
      GNUPGHOME = "${config.home.dataDir}/gnupg";

      # AI Agents
      PI_CODING_AGENT_DIR = "${config.home.configDir}/pi";
      PI_CODING_AGENT_SESSION_DIR = "${config.home.dataDir}/pi/sessions";

      # Databases & CLI Tools
      SQLITE_HISTORY = "${config.home.stateDir}/sqlite_history";
      WGETRC = "${config.home.configDir}/wgetrc";
    };

    programs.bash.interactiveShellInit = ''
      HISTFILE="${config.home.stateDir}/bash_history"
    '';

    programs.zsh = {
      histFile = "${config.home.stateDir}/zsh/history";
      interactiveShellInit = ''mkdir -p "${config.home.stateDir}/zsh"'';
    };

    home.configFile = {
      "zsh/.zshrc".text = ''
        # Managed by dotfiles; prevents zsh-newuser-install when ZDOTDIR is set.
      '';
      "wgetrc".text = ''
        hsts-file = ${config.home.cacheDir}/wget-hsts
      '';
    };
  };
}
