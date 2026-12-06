{
  pkgs,
  dotfiles,
  ...
}: {
  programs.direnv.enable = true;
  environment.sessionVariables.DIRENV_CONFIG = "/etc/direnv";
  programs.nushell.enable = true;

  hjem.users.m = {
    packages = with pkgs; [
      claude-code
      codex
      nodejs
      bun
      cf
      uv
      lazydocker
      typescript-language-server
      typescript
      pyright
      typst
    ];

    xdg.config.files."uv/uv.toml".text = ''
      python-preference = "only-managed"
    '';

    files =
      builtins.listToAttrs (map (n: {
        name = ".claude/${n}";
        value = {
          source = dotfiles.source "config/claude/${n}";
          clobber = true;
        };
      }) ["settings.json" "CLAUDE.md" "agents" "hooks"])
      // builtins.listToAttrs (map (n: {
        name = ".claude/skills/${n}";
        value.source = dotfiles.source "config/claude/skills/${n}";
      }) (dotfiles.subdirs "config/claude/skills"))
      // {".claude/skills/knowledge-transfer".source = "/home/m/work/claude/knowledge-transfer";};
  };
}
