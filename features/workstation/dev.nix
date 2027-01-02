{
  pkgs,
  dotfiles,
  ...
}: let
  claudeManifest = {
    version = "2.1.355";
    platforms = {
      linux-x64 = {
        binary = "claude.zst";
        checksum = "e0e4c62c5d9c9ae6b8c66104ab3dedca89d8b702fddd21a219a44e4a57a18426";
      };
      linux-arm64 = {
        binary = "claude.zst";
        checksum = "95a32606169178802aeb6196df14ba3b79dab9ce77c7d10e7ca36f8dbe2ee869";
      };
    };
  };
in {
  programs.direnv.enable = true;
  environment.sessionVariables.DIRENV_CONFIG = "/etc/direnv";
  programs.nushell.enable = true;

  hjem.users.m = {
    packages = with pkgs; [
      (
        if lib.versionOlder claude-code.version claudeManifest.version
        then claude-code.override {manifest = claudeManifest;}
        else claude-code
      )
      codex
      gh
      terraform
      ansible-lint
      nodejs
      bun
      cf
      uv
      lazydocker
      k9s
      kubectl
      typescript-language-server
      typescript
      pyright
      typst
    ];

    xdg.config.files."uv/uv.toml".text = ''
      python-preference = "only-managed"
    '';

    files = let
      devflow = n: "/home/m/projects/claude-devflow/${n}";
      own = n: dotfiles.source "config/claude/${n}";
      link = source: names:
        builtins.listToAttrs (map (n: {
            name = ".claude/${n}";
            value = {
              source = source n;
              clobber = true;
            };
          })
          names);
    in
      link devflow (["CLAUDE.md"]
        ++ map (n: "agents/${n}") ["branch-reviewer.md" "plan-red-team.md"]
        ++ map (n: "hooks/${n}") ["context-check" "flow-context" "flow-guard" "flow-guard-test" "flow-state" "statusline"]
        ++ map (n: "skills/${n}") [
          "development-workflow"
          "executing-plans"
          "finishing-a-development-branch"
          "prompt-master"
          "requesting-code-review"
          "systematic-debugging"
          "using-git-worktrees"
          "writing-plans"
          "writing-prose"
          "writing-skills"
          "writing-specs"
        ])
      // link own [
        "settings.json"
        "rules/personal.md"
        "agents/kt-cold-reader.md"
        "hooks/prompt-context"
        "hooks/prompt-context-test"
        "hooks/herdr-agent-state.sh"
        "skills/ernest"
      ]
      // {".claude/skills/knowledge-transfer".source = "/home/m/work/claude/knowledge-transfer";};
  };
}
